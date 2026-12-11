import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path_provider/path_provider.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

/// Device-only data that never syncs: restore points and the activity log.
///
/// Kept as a few JSON documents ("parts"), each sealed (AES-256-GCM) under
/// a key derived from the app key, so they are unreadable while the vault is
/// locked and belong to one account.
///
/// The main part is small (the activity log and the list of restore
/// points) because it is read and written on every save. Anything big, such
/// as the contacts of one restore point, goes in a part of its own, which
/// is only touched when that one thing is needed.
abstract class LocalVaultFile {
  /// The part read and written when none is named.
  static const String mainPart = '';

  Future<Map<String, Object?>> read([String part = mainPart]);
  Future<void> write(Map<String, Object?> data, [String part = mainPart]);

  /// Removes [part]; nothing happens when it isn't there.
  Future<void> delete(String part);

  Future<void> _queue = Future<void>.value();

  /// Reads, changes and writes a part as one step. Updates run one after
  /// another, so two at once (a save while old photos move over, say) can't
  /// drop each other's entries or collide on the file.
  Future<void> update(
    void Function(Map<String, Object?> data) change, {
    String part = mainPart,
  }) => exclusive(() async {
    final Map<String, Object?> data = await read(part);
    change(data);
    await write(data, part);
  });

  /// Runs [action] after every update queued so far, and before any queued
  /// later.
  Future<T> exclusive<T>(Future<T> Function() action) {
    final Future<T> next = _queue.then((_) => action());
    _queue = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }
}

class SealedLocalVaultFile extends LocalVaultFile {
  SealedLocalVaultFile._(this._dir, this._userId, this._key);

  final Directory _dir;
  final String _userId;
  final Uint8List _key;

  static const _aad = 'zt/contacts/local-file/v1';

  /// Past this size, unsealing and sealing run on a background isolate:
  /// on the main one they would hold up the screen (tens of megabytes take
  /// many seconds).
  static const int _backgroundFrom = 64 * 1024;

  static Future<SealedLocalVaultFile> open({
    required Uint8List appKey,
    required String userId,
  }) async {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    return openIn(dir, appKey: appKey, userId: userId);
  }

  @visibleForTesting
  static Future<SealedLocalVaultFile> openIn(
    Directory dir, {
    required Uint8List appKey,
    required String userId,
  }) async => SealedLocalVaultFile._(dir, userId, await Kdf.hkdf(appKey, _aad));

  /// The main part keeps the name the single file had before parts, so
  /// what an older version wrote is still found.
  File _fileOf(String part) => File(
    part.isEmpty
        ? '${_dir.path}/zt_contacts_local_$_userId.bin'
        : '${_dir.path}/zt_contacts_local_$_userId.${_safe(part)}.bin',
  );

  static String _safe(String part) =>
      part.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');

  /// A part can't be swapped for another: each is sealed to its own name.
  static String _aadOf(String part) => part.isEmpty ? _aad : '$_aad/$part';

  @override
  Future<Map<String, Object?>> read([
    String part = LocalVaultFile.mainPart,
  ]) async {
    final File file = _fileOf(part);
    if (!await file.exists()) return {};
    try {
      final Uint8List sealed = await file.readAsBytes();
      final Uint8List key = Uint8List.fromList(_key);
      final String aad = _aadOf(part);
      return sealed.length < _backgroundFrom
          ? await _open(sealed, key, aad)
          : await Isolate.run(() => _open(sealed, key, aad));
    } on Object {
      // Damaged, or written under another key: restore points are a
      // convenience, so start over rather than block the app.
      return {};
    }
  }

  @override
  Future<void> write(
    Map<String, Object?> data, [
    String part = LocalVaultFile.mainPart,
  ]) async {
    final String text = jsonEncode(data);
    final Uint8List key = Uint8List.fromList(_key);
    final String aad = _aadOf(part);
    final Uint8List sealed = text.length < _backgroundFrom
        ? await _seal(text, key, aad)
        : await Isolate.run(() => _seal(text, key, aad));
    final File file = _fileOf(part);
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsBytes(sealed, flush: true);
    await tmp.rename(file.path);
  }

  @override
  Future<void> delete(String part) async {
    final File file = _fileOf(part);
    if (await file.exists()) await file.delete();
  }

  static Future<Map<String, Object?>> _open(
    Uint8List sealed,
    Uint8List key,
    String aad,
  ) async {
    final Object? decoded = jsonDecode(
      await SealedBox.openString(sealed, key, aad: utf8.encode(aad)),
    );
    return decoded is Map ? Map<String, Object?>.from(decoded) : {};
  }

  static Future<Uint8List> _seal(String text, Uint8List key, String aad) =>
      SealedBox.sealString(text, key, aad: utf8.encode(aad));

  void close() => _key.fillRange(0, _key.length, 0);
}

class InMemoryLocalVaultFile extends LocalVaultFile {
  /// Part name -> document.
  final Map<String, Map<String, Object?>> parts =
      <String, Map<String, Object?>>{};

  /// The main part.
  Map<String, Object?> get data =>
      parts[LocalVaultFile.mainPart] ?? <String, Object?>{};
  set data(Map<String, Object?> value) =>
      parts[LocalVaultFile.mainPart] = value;

  /// How often each part was read and written, for tests of what a save
  /// touches.
  final List<String> reads = <String>[];
  final List<String> writes = <String>[];

  @override
  Future<Map<String, Object?>> read([
    String part = LocalVaultFile.mainPart,
  ]) async {
    reads.add(part);
    return jsonDecode(jsonEncode(parts[part] ?? <String, Object?>{}))
        as Map<String, Object?>;
  }

  @override
  Future<void> write(
    Map<String, Object?> value, [
    String part = LocalVaultFile.mainPart,
  ]) async {
    writes.add(part);
    parts[part] = jsonDecode(jsonEncode(value)) as Map<String, Object?>;
  }

  @override
  Future<void> delete(String part) async => parts.remove(part);
}

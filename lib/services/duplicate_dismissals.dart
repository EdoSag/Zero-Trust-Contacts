import 'dart:convert';

import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_contacts/models/vault_contact.dart';

/// The duplicate suggestions the user marked as "Not a duplicate".
///
/// A suggestion is remembered by the ids of its contacts only (no names,
/// numbers or emails), in the app's preferences on this device. The same
/// set of people is then hidden whatever the reason they were matched for.
/// If another contact joins the group later, it is suggested again.
class DuplicateDismissals {
  DuplicateDismissals(this._prefs);

  static const String prefsKey = 'contacts_not_duplicates';

  /// Enough for years of clean-up; the oldest are dropped past this.
  static const int maxKept = 2000;

  final PreferencesStore _prefs;

  /// The key of a group: its contact ids, sorted.
  static String keyOf(ContactDuplicateGroup group) => keyOfIds(
      group.contacts.map((VaultContact contact) => contact.id));

  static String keyOfIds(Iterable<String> ids) =>
      (ids.toSet().toList()..sort()).join(',');

  Future<List<String>> _read() async {
    try {
      final String? raw = await _prefs.read(prefsKey);
      if (raw == null || raw.isEmpty) return <String>[];
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return <String>[];
      return decoded.whereType<String>().toList();
    } catch (_) {
      return <String>[];
    }
  }

  Future<Set<String>> load() async => (await _read()).toSet();

  /// Hides [group] from now on. [existingIds] are the ids of the contacts
  /// the vault holds now: entries about contacts that are gone are dropped.
  Future<void> dismiss(
    ContactDuplicateGroup group, {
    Set<String>? existingIds,
  }) async {
    final String key = keyOf(group);
    List<String> keys = await _read();
    if (existingIds != null) {
      keys = keys
          .where((String k) => k.split(',').every(existingIds.contains))
          .toList();
    }
    keys
      ..remove(key)
      ..add(key);
    if (keys.length > maxKept) {
      keys = keys.sublist(keys.length - maxKept);
    }
    await _prefs.write(prefsKey, jsonEncode(keys));
  }

  /// Shows [group] in the list again.
  Future<void> restore(ContactDuplicateGroup group) async {
    final List<String> keys = await _read();
    if (keys.remove(keyOf(group))) {
      await _prefs.write(prefsKey, jsonEncode(keys));
    }
  }

  /// [groups] without the dismissed ones.
  static List<ContactDuplicateGroup> visible(
    List<ContactDuplicateGroup> groups,
    Set<String> dismissed,
  ) =>
      dismissed.isEmpty
          ? groups
          : groups
              .where((ContactDuplicateGroup g) => !dismissed.contains(keyOf(g)))
              .toList();
}

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zt_suite_items/zt_suite_items.dart';

/// The sibling apps of the same account whose items Contacts reads for a
/// person's timeline (C-1) and "keep in touch" (C-3). Read only: Contacts
/// never writes another app's data.
enum LinkedApp {
  /// Backed-up calls (`call_history`) and private calls (`private_call`).
  phone('phone'),

  /// Events with the contact as a guest (`contactIds`, `guestEmails`).
  calendar('calendar'),

  /// Tasks linked to the contact (`contactIds`).
  tasks('tasks');

  const LinkedApp(this.appId);

  /// The app's HKDF label and `vault_items.app` value.
  final String appId;
}

/// The other apps' keys for the unlocked account, by app id, derived from
/// the account key at unlock (see AppGate) and zeroed when the vault locks.
final linkedKeysProvider =
    NotifierProvider<ZtSiblingKeys, Map<String, Uint8List>>(
      () => ZtSiblingKeys({
        for (final LinkedApp app in LinkedApp.values) app.appId,
      }),
    );

/// Contacts' own encrypted copy of a sibling app's items (`contacts_phone`,
/// `contacts_calendar`, `contacts_tasks`), opened with that app's key and
/// kept up to date from the account, read only. Separate from the other
/// app's own file; deleting it loses nothing.
final linkedMirrorProvider = FutureProvider.family<ZtSiblingMirror, LinkedApp>(
  (Ref ref, LinkedApp app) => openSiblingMirror(
    ref,
    reader: 'contacts',
    appId: app.appId,
    key: ref.watch(
      linkedKeysProvider.select((Map<String, Uint8List> m) => m[app.appId]),
    ),
  ),
);

/// The live items of a sibling app, as JSON (tombstones left out). Empty
/// while that app has nothing for this account.
final linkedItemsProvider =
    StreamProvider.family<List<Map<String, Object?>>, LinkedApp>((
      Ref ref,
      LinkedApp app,
    ) async* {
      final ZtSiblingMirror mirror = await ref.watch(
        linkedMirrorProvider(app).future,
      );
      await for (final List<LocalItem> items in mirror.watch()) {
        yield <Map<String, Object?>>[
          for (final LocalItem i in items)
            if (i.json case final Map<String, Object?> json)
              <String, Object?>{...json, '_id': i.itemId},
        ];
      }
    });

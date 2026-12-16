import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/testing.dart' show FakeSyncBackend;
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_contacts/models/vault_contact.dart';
import 'package:zerotrust_contacts/services/local_vault_file.dart';
import 'package:zerotrust_contacts/services/vault_repository.dart';

import 'support/contacts_overrides.dart';

VaultContact person(String id, String name) =>
    VaultContact.fromJson(<String, dynamic>{
      'id': id,
      'displayName': name,
      'phones': <String>['+44 7700 900$id'],
      'createdAt': '2026-01-01T00:00:00Z',
      'updatedAt': '2026-01-01T00:00:00Z',
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('restore points on a big address book', () {
    late ProviderContainer container;
    late LocalItemStore store;
    late InMemoryLocalVaultFile file;

    VaultRepository open() => VaultRepository(
      store: store,
      sync: container.read(ztSyncControllerProvider.notifier),
      localFile: file,
    );

    setUp(() async {
      container = ProviderContainer(
        retry: (int _, Object __) => null,
        overrides: contactsTestOverrides(
          server: FakeSyncBackend(),
          deviceId: 'phone',
        ),
      );
      container.listen(vaultControllerProvider, (_, __) {});
      container.listen(ztSyncControllerProvider, (_, __) {});
      await container
          .read(vaultControllerProvider.notifier)
          .unlock(Uint8List.fromList(List<int>.filled(32, 3)));
      store = await container.read(ztLocalStoreProvider.future);
      await container.read(ztSyncEngineProvider.future);
      await Future<void>.delayed(Duration.zero);
      file = InMemoryLocalVaultFile();
    });

    tearDown(() => container.dispose());

    test(
      'saving a contact never reads or rewrites the restore points',
      () async {
        final VaultRepository repo = open();
        // The first save of the day takes the daily and weekly restore points.
        await repo.upsertSavedContact(person('1', 'Ada'));
        await repo.createSnapshot(reason: 'test');
        expect(await repo.readSnapshots(), hasLength(3));

        file.reads.clear();
        file.writes.clear();
        await repo.upsertSavedContact(person('2', 'Grace'));

        expect(file.reads.toSet(), <String>{LocalVaultFile.mainPart});
        expect(file.writes.toSet(), <String>{LocalVaultFile.mainPart});
        // What is rewritten on each save holds no contacts at all.
        expect('${file.data}', isNot(contains('7700')));
        expect(
          (await repo.readActivityEntries()).first.details,
          'Created Grace',
        );
      },
    );

    test('a restore point keeps its contacts and restores them', () async {
      final VaultRepository repo = open();
      await repo.upsertSavedContact(person('1', 'Ada'));
      await repo.upsertSavedContact(person('2', 'Grace'));
      final VaultSnapshot taken = await repo.createSnapshot(reason: 'test');

      final VaultSnapshot listed = (await repo.readSnapshots()).firstWhere(
        (VaultSnapshot s) => s.id == taken.id,
      );
      expect(listed.contactCount, 2);
      expect(listed.contacts, isEmpty, reason: 'the list is kept light');
      expect(
        (await repo.readSnapshot(
          taken.id,
        ))!.contacts.map((VaultContact c) => c.displayName),
        unorderedEquals(<String>['Ada', 'Grace']),
      );

      await repo.deleteSavedContact('2');
      expect(await repo.loadSavedContacts(), hasLength(1));
      expect(await repo.restoreSnapshot(taken.id), 2);
      expect(await repo.loadSavedContacts(), hasLength(2));
    });

    test(
      'restore points past the limit take their contacts with them',
      () async {
        final VaultRepository repo = open();
        await repo.upsertSavedContact(person('1', 'Ada'));
        for (int i = 0; i < 25; i++) {
          await repo.createSnapshot(reason: 'test $i');
        }
        final List<VaultSnapshot> kept = await repo.readSnapshots();
        expect(kept, hasLength(20));
        expect(
          file.parts.keys
              .where((String p) => p.startsWith('snapshot_'))
              .toSet(),
          kept.map((VaultSnapshot s) => 'snapshot_${s.id}').toSet(),
        );
      },
    );

    test(
      'restore points saved by an older version are moved, not lost',
      () async {
        // The old layout: whole restore points inside the main document.
        file.data = <String, Object?>{
          'activity': <Object?>[
            <String, Object?>{
              'id': 'a1',
              'action': 'contact_upsert',
              'createdAt': '2026-12-01T10:00:00Z',
              'details': 'Created Ada',
              'isError': false,
            },
          ],
          'snapshots': <Object?>[
            <String, Object?>{
              'id': 'old1',
              'createdAt': '2026-12-01T10:00:00Z',
              'reason': 'Automatic daily restore point',
              'cadence': 'daily',
              'contacts': <Object?>[
                person('1', 'Ada').toJson(),
                person('2', 'Grace').toJson(),
              ],
            },
            <String, Object?>{
              'id': 'old2',
              'createdAt': '2026-12-02T10:00:00Z',
              'reason': 'Manual restore point',
              'cadence': 'manual',
              'contacts': <Object?>[person('1', 'Ada Lovelace').toJson()],
            },
          ],
        };
        final VaultRepository repo = open();

        final List<VaultSnapshot> listed = await repo.readSnapshots();
        expect(listed.map((VaultSnapshot s) => s.id), <String>['old2', 'old1']);
        expect(listed.map((VaultSnapshot s) => s.contactCount), <int>[1, 2]);
        expect(listed.last.cadence, 'daily');
        expect(file.data.containsKey('snapshots'), isFalse);
        expect('${file.data}', isNot(contains('7700')));
        expect(
          (await repo.readActivityEntries()).single.details,
          'Created Ada',
        );

        await repo.upsertSavedContact(person('1', 'Ada'));
        expect(
          (await repo.contactHistory(
            '1',
          )).map((ContactVersion v) => v.contact.displayName),
          <String>['Ada Lovelace'],
        );
        expect(await repo.restoreSnapshot('old1'), 2);
        expect(
          (await repo.loadSavedContacts()).map(
            (VaultContact c) => c.displayName,
          ),
          unorderedEquals(<String>['Ada', 'Grace']),
        );
      },
    );
  });

  group('sealed local file', () {
    late Directory dir;
    final Uint8List appKey = Uint8List.fromList(List<int>.filled(32, 9));

    setUp(() => dir = Directory.systemTemp.createTempSync('zt_local_file'));
    tearDown(() => dir.deleteSync(recursive: true));

    Future<SealedLocalVaultFile> open({Uint8List? key}) =>
        SealedLocalVaultFile.openIn(dir, appKey: key ?? appKey, userId: 'u1');

    test('parts are kept apart and survive reopening', () async {
      final SealedLocalVaultFile file = await open();
      await file.write(<String, Object?>{'n': 1});
      await file.write(<String, Object?>{'n': 2}, 'snapshot_a');
      await file.update((Map<String, Object?> d) => d['m'] = 3);

      final SealedLocalVaultFile again = await open();
      expect(await again.read(), <String, Object?>{'n': 1, 'm': 3});
      expect(await again.read('snapshot_a'), <String, Object?>{'n': 2});
      expect(await again.read('snapshot_b'), isEmpty);

      await again.delete('snapshot_a');
      expect(await again.read('snapshot_a'), isEmpty);
      // The main part is where the single file of older versions was.
      expect(File('${dir.path}/zt_contacts_local_u1.bin').existsSync(), isTrue);
    });

    test(
      'a big part goes through the background and comes back whole',
      () async {
        final SealedLocalVaultFile file = await open();
        final Map<String, Object?> big = <String, Object?>{
          'contacts': <Object?>[
            for (int i = 0; i < 3000; i++)
              <String, Object?>{'id': 'c$i', 'displayName': 'Person $i אבג'},
          ],
        };
        await file.write(big, 'snapshot_big');
        expect(
          File(
            '${dir.path}/zt_contacts_local_u1.snapshot_big.bin',
          ).lengthSync(),
          greaterThan(64 * 1024),
        );
        expect(await file.read('snapshot_big'), big);
      },
    );

    test('unreadable under another key or as another part', () async {
      final SealedLocalVaultFile file = await open();
      await file.write(<String, Object?>{'n': 1}, 'snapshot_a');
      File(
        '${dir.path}/zt_contacts_local_u1.snapshot_a.bin',
      ).copySync('${dir.path}/zt_contacts_local_u1.snapshot_b.bin');

      expect(await file.read('snapshot_b'), isEmpty);
      final SealedLocalVaultFile other = await open(
        key: Uint8List.fromList(List<int>.filled(32, 8)),
      );
      expect(await other.read('snapshot_a'), isEmpty);
    });
  });
}

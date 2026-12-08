import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_contacts/app/providers.dart';
import 'package:zerotrust_contacts/birthdays/birthday_reminders.dart';
import 'package:zerotrust_contacts/legacy/legacy_contacts_source.dart';
import 'package:zerotrust_contacts/legacy/legacy_import_controller.dart';
import 'package:zerotrust_contacts/main.dart';
import 'package:zerotrust_contacts/services/local_vault_file.dart';

import 'fake_birthday_notifier.dart';

/// Fast KDF for tests (the real one is 600k rounds).
const KdfParams testKdf = KdfParams(iterations: 1000);

/// Everything Contacts needs to run without Supabase, a keychain or a disk.
List<Override> contactsTestOverrides({
  required SyncBackend server,
  required String deviceId,
  LegacyContactsSource Function(String userId)? legacySource,
  AttachmentBackend? attachmentServer,
  BirthdayNotifier? birthdayNotifier,
  bool hadAccount = true,
}) =>
    <Override>[
      ztAppConfigProvider.overrideWithValue(contactsAppConfig),
      ztSyncBackendProvider.overrideWithValue(server),
      ztDeviceIdStoreProvider
          .overrideWithValue(InMemoryDeviceIdStore()..id = deviceId),
      // A phone that had an account before shows the sign-in form first;
      // a new one first offers to use Contacts without an account.
      ztPreferencesStoreProvider.overrideWithValue(InMemoryPreferencesStore()
        ..values.addAll({if (hadAccount) 'had_account': 'true'})),
      // The key store of a phone with no screen lock: "Use without an
      // account" works, and its key lasts as long as these overrides do.
      ztLocalVaultProvider.overrideWithValue(
          LocalVault(keyStore: InMemoryLocalVaultKeyStore(), params: testKdf)),
      ztLocalStoreProvider.overrideWith((ref) async {
        final appKey = ref.watch(vaultControllerProvider
            .select((v) => v is VaultUnlocked ? v.appKey : null));
        if (appKey == null) throw const VaultIsLocked();
        final store = await ZtLocalStore.open(appKey: appKey);
        ref.onDispose(store.close);
        return store;
      }),
      localVaultFileProvider.overrideWith((ref) {
        final unlocked = ref.watch(vaultControllerProvider
            .select((v) => v is VaultUnlocked ? v.appKey : null));
        if (unlocked == null) throw const VaultIsLocked();
        return InMemoryLocalVaultFile();
      }),
      ztAttachmentBackendProvider
          .overrideWithValue(attachmentServer ?? InMemoryAttachmentBackend()),
      ztAttachmentCacheProvider.overrideWith((ref) {
        final unlocked = ref.watch(vaultControllerProvider
            .select((v) => v is VaultUnlocked ? v.appKey : null));
        if (unlocked == null) throw const VaultIsLocked();
        return InMemoryAttachmentCache();
      }),
      birthdayNotifierProvider
          .overrideWithValue(birthdayNotifier ?? FakeBirthdayNotifier()),
      ztBreachedPasswordCheckerProvider.overrideWithValue(const NoBreachCheck()),
      legacyContactsKdfProvider.overrideWithValue(testKdf),
      legacyContactsSourceProvider.overrideWithValue(
          legacySource ?? (String _) => throw StateError('no legacy source')),
    ];

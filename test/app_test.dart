import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/testing.dart' show FakeSyncBackend;
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_contacts/app/providers.dart';
import 'package:zerotrust_contacts/legacy/legacy_contacts_crypto.dart';
import 'package:zerotrust_contacts/linked/linked_apps.dart';
import 'package:zerotrust_contacts/main.dart';
import 'package:zerotrust_contacts/models/vault_contact.dart';
import 'package:zerotrust_contacts/pages/contact_detail_page.dart';
import 'package:zerotrust_contacts/pages/create_contact_page.dart';

import 'legacy_import_test.dart' show contact, oldBlob;
import 'support/contacts_overrides.dart';
import 'support/fake_account_backend.dart';
import 'support/fake_legacy_source.dart';

const String email = 'edo@example.com';
const String password = 'Vivid-Otter-Lamp-93!';
const String legacySalt = 'AAECAwQFBgcICQoLDA0ODw';

/// A valid 1x1 PNG, standing in for an old contact photo.
final Uint8List onePixelPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

void main() {
  late ProviderContainer container;
  late FakeAccountBackend backend;
  late FakeLegacySource legacy;
  late InMemoryAttachmentBackend files;
  late FakeSyncBackend server;

  setUp(() {
    legacy = FakeLegacySource();
    files = InMemoryAttachmentBackend();
    server = FakeSyncBackend();
    container = ProviderContainer(
      // A locked vault is an error by design; don't retry it on a timer.
      retry: (int _, Object __) => null,
      overrides: [
        ...contactsTestOverrides(
          server: server,
          deviceId: 'test-device',
          legacySource: (_) => legacy,
          attachmentServer: files,
        ),
        accountServiceProvider.overrideWith(
          (ref) => AccountService(backend,
              params: testKdf, legacyParams: testKdf),
        ),
      ],
    );
    backend = FakeAccountBackend();
  });

  tearDown(() => container.dispose());

  /// Crypto and the database run on real timers; let them finish, and let
  /// page transitions finish too.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const ZeroTrustContactsApp()));
    await tester.pump(); // translations load
    // The gate looks up whether this phone had an account.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
  }

  Future<void> confirmRecoveryKey(WidgetTester tester) async {
    expect(find.text('Save your recovery key'), findsOneWidget);
    expect(container.read(vaultControllerProvider), isA<VaultLocked>());
    await tester.tap(find.text('I saved my recovery key somewhere safe'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await settle(tester);
  }

  testWidgets('new account: recovery key first, then contacts; lock and unlock',
      (WidgetTester tester) async {
    await pumpApp(tester);
    expect(find.text('Zero-Trust Contacts'), findsOneWidget);

    await tester.tap(find.text('Create a Zero-Trust account'));
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), password);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'), password);
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await settle(tester);
    await confirmRecoveryKey(tester);

    expect(find.text('Bring your Google contacts'), findsOneWidget);
    // Nothing to bring over for an account made on the core.
    expect(find.text('Bring over your contacts from before the update'),
        findsNothing);

    final repo = await container.read(vaultRepositoryProvider.future);
    final Future<void> saving = repo.upsertSavedContact(contact('c1', 'Ada'));
    await settle(tester);
    await saving;
    await settle(tester);
    expect(find.text('Ada'), findsWidgets);
    // Up to the server, so the next unlock (with a fresh in-memory store)
    // gets it back.
    final Future<void> syncing =
        container.read(ztSyncControllerProvider.notifier).syncNow();
    await settle(tester);
    await syncing;

    container.read(vaultControllerProvider.notifier).lock();
    await settle(tester);
    expect(find.text('Zero-Trust Contacts is locked'), findsOneWidget);

    await tester.enterText(find.byType(TextField), password);
    await tester.tap(find.widgetWithText(FilledButton, 'Unlock'));
    await settle(tester);
    expect(find.text('Ada'), findsWidgets);

    // Auto-lock while the editor is open: back to the lock screen, cleanly.
    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    expect(find.byType(CreateContactPage), findsOneWidget);
    container.read(vaultControllerProvider.notifier).lock();
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Zero-Trust Contacts is locked'), findsOneWidget);
    await tester.enterText(find.byType(TextField), password);
    await tester.tap(find.widgetWithText(FilledButton, 'Unlock'));
    await settle(tester);
    expect(find.text('Ada'), findsWidgets);

    // The editor: a typed number, and a warning before a duplicate.
    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    await tester.enterText(
        find.widgetWithText(TextField, 'First name'), 'Grace');
    await tester.enterText(find.widgetWithText(TextField, 'Phone'), '+15550100');
    await tester.tap(find.text('Mobile'));
    await settle(tester);
    await tester.tap(find.text('Work').last);
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await settle(tester);
    expect(find.byType(CreateContactPage), findsNothing);
    expect(find.text('Grace'), findsWidgets);
    final List<VaultContact> afterCreate = await tester.runAsync(
        () async => (await container.read(vaultRepositoryProvider.future))
            .loadSavedContacts()) as List<VaultContact>;
    final VaultContact grace =
        afterCreate.singleWhere((VaultContact c) => c.firstName == 'Grace');
    expect(grace.typeOf('phone', '+15550100'), 'work');

    // In the list, the name sits above the number, both inside their row.
    final Rect row = tester.getRect(find.ancestor(
        of: find.text('+15550100'), matching: find.byType(ListTile)));
    final Rect nameRect = tester.getRect(find.descendant(
        of: find.ancestor(
            of: find.text('+15550100'), matching: find.byType(ListTile)),
        matching: find.text('Grace')));
    final Rect numberRect = tester.getRect(find.text('+15550100'));
    expect(nameRect.bottom, lessThanOrEqualTo(numberRect.top));
    expect(nameRect.top, greaterThanOrEqualTo(row.top));
    expect(numberRect.bottom, lessThanOrEqualTo(row.bottom));

    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    await tester.enterText(find.widgetWithText(TextField, 'First name'), 'G');
    await tester.enterText(find.widgetWithText(TextField, 'Phone'), '+15550100');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await settle(tester);
    expect(find.text('You may already have this contact'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    await tester.tap(find.byTooltip('Close'));
    await settle(tester);

    // Open it, then edit it in the same editor.
    await tester.tap(find.text('Grace').first);
    await settle(tester);
    expect(find.text('Work'), findsOneWidget);
    // On the contact page too, the number sits above its kind.
    expect(tester.getRect(find.text('+15550100')).bottom,
        lessThanOrEqualTo(tester.getRect(find.text('Work')).top));
    await tester.tap(find.byTooltip('Edit'));
    await settle(tester);
    expect(find.text('Edit contact'), findsOneWidget);
    await tester.enterText(
        find.widgetWithText(TextField, 'Last name'), 'Hopper');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await settle(tester);
    expect(find.text('Grace Hopper'), findsWidgets);
    await tester.pageBack();
    await settle(tester);

    // Long-press starts a selection; the bar acts on the ticked contacts.
    await tester.longPress(find.text('Grace Hopper').first);
    await settle(tester);
    expect(find.text('1 selected'), findsOneWidget);
    await tester.tap(find.text('Ada').first);
    await settle(tester);
    expect(find.text('2 selected'), findsOneWidget);
    await tester.tap(find.byTooltip('Move to trash'));
    await settle(tester);
    expect(find.text('2 contacts moved to the trash'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Ada'), findsWidgets);
    expect(find.text('Grace Hopper'), findsWidgets);

    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Restore points'), 200);
    expect(find.text('Import contacts'), findsOneWidget);

    container.read(vaultControllerProvider.notifier).lock();
    await settle(tester);
    expect(find.text('Zero-Trust Contacts is locked'), findsOneWidget);
  });

  /// A pre-core account as it is live today: upgraded to the core's keys
  /// (its old key is the data key, `legacy_dek`), signing in with the
  /// derived secret, never the raw password (Z21).
  Future<void> seedUpgradedPreCoreAccount() async {
    final NewAccountKeys keys = await KeyHierarchy.migrateLegacyAccount(
      password: password,
      legacySalt: legacySalt,
      salt: await Kdf.saltForEmail(email),
      legacyParams: testKdf,
      params: testKdf,
    );
    backend.authPasswords[email] = keys.authSecret;
    backend.profiles[email] = ProfileRecord(
      legacySalt: legacySalt,
      authUpgraded: true,
      keys: StoredKeys(
        kdfSalt: Uint8List.fromList(keys.stored.kdfSalt),
        kdfParams: keys.stored.kdfParams.toJson(),
        wrappedDek: keys.stored.wrappedDek,
        recoveryWrappedDek: keys.stored.recoveryWrappedDek,
        legacyDek: true,
      ),
    );
  }

  testWidgets(
      'use without an account: contacts stay on the phone, nothing reaches '
      'the server', (WidgetTester tester) async {
    // A phone that never had an account.
    (container.read(ztPreferencesStoreProvider) as InMemoryPreferencesStore)
        .values
        .remove('had_account');
    await pumpApp(tester);
    await tester
        .tap(find.widgetWithText(FilledButton, 'Use without an account'));
    await settle(tester);

    expect(find.text('Bring your Google contacts'), findsOneWidget);
    expect(
        (container.read(vaultControllerProvider) as VaultUnlocked).local, isTrue);
    expect(backend.currentUserId, isNull);
    expect(backend.authPasswords, isEmpty);
    expect(container.read(linkedKeysProvider), isEmpty,
        reason: 'no other apps to show');

    final repo = await container.read(vaultRepositoryProvider.future);
    final Future<void> saving = repo.upsertSavedContact(contact('c1', 'Ada'));
    await settle(tester);
    await saving;
    expect(find.text('Ada'), findsWidgets);
    expect(server.rows, isEmpty, reason: 'nothing leaves the phone');

    // Nothing locks this vault by itself (no screen lock, no passcode), so
    // stop the idle timer instead of locking before the app closes.
    await tester.runAsync(
        () => container.read(ztAutoLockProvider.notifier).set(null));
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });

  testWidgets(
      'never-upgraded pre-core account is refused without sending the raw '
      'password (Z21)', (WidgetTester tester) async {
    backend.authPasswords[email] = password;
    backend.profiles[email] = const ProfileRecord(legacySalt: legacySalt);

    await pumpApp(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), password);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await settle(tester);

    expect(backend.currentUserId, isNull);
    expect(backend.authPasswords[email], password,
        reason: 'nothing was changed on the server');
  });

  testWidgets(
      'upgraded pre-core account: signs in with its old key and brings over '
      'its contacts and photo', (WidgetTester tester) async {
    // An account from before the core, with contacts in encrypted_contacts,
    // upgraded to the core's keys in an earlier sign-in.
    await seedUpgradedPreCoreAccount();
    final Uint8List oldKey = await LegacyContactsCrypto.deriveKey(
        password: password, legacySalt: legacySalt, kdf: testKdf);
    final VaultContact ada =
        contact('c1', 'Ada').copyWith(photoPath: 'c1');
    legacy
      ..legacySalt = legacySalt
      ..cloudBlob = await oldBlob(<VaultContact>[ada, contact('c2', 'Grace')],
          oldKey)
      ..photos['c1'] = onePixelPng;

    await pumpApp(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), password);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await settle(tester);
    // Already upgraded: no new recovery key, straight into the app.
    expect(find.text('Save your recovery key'), findsNothing);
    expect(backend.currentEmail, email);

    // This phone never had Contacts, so the old key needs the password.
    expect(find.text('Bring over your contacts from before the update'),
        findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Bring over'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, password);
    await tester.tap(find.widgetWithText(FilledButton, 'Bring over').last);
    await settle(tester);
    await settle(tester);

    expect(find.text('Brought over 2 contacts.'), findsOneWidget);
    expect(find.text('Ada'), findsWidgets);
    expect(find.text('Grace'), findsWidgets);
    expect(find.text('Bring over your contacts from before the update'),
        findsNothing);

    // The old plain photo is now an encrypted attachment.
    final repo = await container.read(vaultRepositoryProvider.future);
    final Future<VaultContact?> finding = repo.findSavedContactById('c1');
    await settle(tester);
    final VaultContact? moved = await finding;
    expect(moved!.photoPath, isNull);
    expect(moved.photo, isNotNull);
    expect(container.read(vaultControllerProvider),
        isA<VaultUnlocked>().having((v) => v.legacyKey, 'legacyKey', isNull));

    container.read(vaultControllerProvider.notifier).lock();
    await settle(tester);
  });

  testWidgets('Hebrew: the whole app turns right-to-left',
      (WidgetTester tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Create a Zero-Trust account'));
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), password);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'), password);
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await settle(tester);
    await confirmRecoveryKey(tester);
    final repo = await container.read(vaultRepositoryProvider.future);
    final Future<void> saving = repo.upsertSavedContact(contact('c1', 'Ada'));
    await settle(tester);
    await saving;

    // Settings → Language → עברית, as the core's picker does.
    await container
        .read(ztLanguageProvider.notifier)
        .set(ZtLanguages.hebrew);
    await settle(tester);

    expect(find.text('אנשי קשר'), findsWidgets); // "Contacts" tab
    expect(find.text('Contacts'), findsNothing);
    final BuildContext context = tester.element(find.text('Ada').first);
    expect(Directionality.of(context), TextDirection.rtl);

    // The contact's avatar is on the right, its name to the left of it.
    final Finder row = find
        .ancestor(of: find.text('Ada').first, matching: find.byType(ListTile))
        .first;
    final Rect avatar = tester.getRect(
        find.descendant(of: row, matching: find.byType(CircleAvatar)).first);
    final Rect name = tester.getRect(find.text('Ada').first);
    expect(avatar.center.dx, greaterThan(name.center.dx));
    // The add button sits at the bottom left.
    final Rect fab = tester.getRect(find.byType(FloatingActionButton));
    expect(fab.center.dx, lessThan(tester.view.physicalSize.width /
        tester.view.devicePixelRatio / 2));

    // The editor's fields and phone types are in Hebrew too.
    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    expect(find.text('איש קשר חדש'), findsOneWidget); // "New contact"
    expect(find.widgetWithText(TextField, 'שם פרטי'), findsOneWidget);
    expect(find.text('נייד'), findsOneWidget); // "Mobile"
    expect(tester.takeException(), isNull);
    container.read(vaultControllerProvider.notifier).lock();
    await settle(tester);
  });

  testWidgets('tablet: tabs on a rail, the contact opens beside the list',
      (WidgetTester tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Create a Zero-Trust account'));
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), password);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'), password);
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await settle(tester);
    await confirmRecoveryKey(tester);
    final repo = await container.read(vaultRepositoryProvider.future);
    final Future<void> saving = repo.upsertSavedContact(contact('c1', 'Ada'));
    await settle(tester);
    await saving;

    // A landscape tablet: 1280 x 800.
    tester.view.physicalSize = const Size(2560, 1600);
    tester.view.devicePixelRatio = 2;
    await settle(tester);
    expect(find.byKey(const Key('home_rail')), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Pick a contact to see it here'), findsOneWidget);

    await tester.tap(find.text('Ada').first);
    await settle(tester);
    // The list stays, and the contact's page fills the right side.
    final Rect row = tester.getRect(find
        .ancestor(of: find.text('Ada').first, matching: find.byType(ListTile))
        .first);
    final Rect page = tester.getRect(find.byType(ContactDetailPage));
    expect(row.right, lessThanOrEqualTo(page.left + 1));
    expect(page.width, greaterThan(500));
    expect(find.text('Pick a contact to see it here'), findsNothing);
    expect(tester.takeException(), isNull);

    // A phone: back to the bottom bar.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    await settle(tester);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(const Key('home_rail')), findsNothing);
    container.read(vaultControllerProvider.notifier).lock();
    await settle(tester);
  });
}

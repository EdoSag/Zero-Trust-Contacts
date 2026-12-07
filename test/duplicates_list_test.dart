import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthState;
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_contacts/app/auth_providers.dart';
import 'package:zerotrust_contacts/app/providers.dart';
import 'package:zerotrust_contacts/main.dart';
import 'package:zerotrust_contacts/models/vault_contact.dart';
import 'package:zerotrust_contacts/pages/contact_detail_page.dart';
import 'package:zerotrust_contacts/pages/duplicate_review_page.dart';
import 'package:zerotrust_contacts/services/duplicate_dismissals.dart';

import 'app_test.dart' show email, fakeUserProvider, password;
import 'support/contacts_overrides.dart';
import 'support/fake_account_backend.dart';
import 'support/fake_sync_backend.dart';

VaultContact person(String id, String name, String phone) =>
    VaultContact.fromJson(<String, dynamic>{
      'id': id,
      'displayName': name,
      'phones': <String>[phone],
      'createdAt': '2026-01-01T00:00:00Z',
      'updatedAt': '2026-01-01T00:00:00Z',
    });

ContactDuplicateGroup groupOf(List<String> ids) => ContactDuplicateGroup(
      reason: 'Same phone number',
      contacts: <VaultContact>[
        for (final String id in ids) person(id, 'Name $id', '+1555$id'),
      ],
    );

void main() {
  group('DuplicateDismissals', () {
    test('a dismissed group is hidden whatever the order or the reason',
        () async {
      final DuplicateDismissals store =
          DuplicateDismissals(InMemoryPreferencesStore());
      final ContactDuplicateGroup ab = groupOf(<String>['a', 'b']);
      final ContactDuplicateGroup ba = ContactDuplicateGroup(
          reason: 'Same display name',
          contacts: ab.contacts.reversed.toList());
      final ContactDuplicateGroup cd = groupOf(<String>['c', 'd']);
      final ContactDuplicateGroup abc = groupOf(<String>['a', 'b', 'c']);

      await store.dismiss(ab);
      final List<ContactDuplicateGroup> shown = DuplicateDismissals.visible(
          <ContactDuplicateGroup>[ab, ba, cd, abc], await store.load());
      // A third contact joining the pair is a new suggestion.
      expect(shown, <ContactDuplicateGroup>[cd, abc]);

      await store.restore(ab);
      expect(await store.load(), isEmpty);
    });

    test('entries about contacts that are gone are dropped', () async {
      final InMemoryPreferencesStore prefs = InMemoryPreferencesStore();
      final DuplicateDismissals store = DuplicateDismissals(prefs);
      await store.dismiss(groupOf(<String>['a', 'b']));
      await store.dismiss(groupOf(<String>['c', 'd']),
          existingIds: <String>{'a', 'c', 'd'});
      expect(await store.load(), <String>{'c,d'});
      // Only ids are kept, never names or numbers.
      expect(await prefs.read(DuplicateDismissals.prefsKey), '["c,d"]');
    });

    test('a damaged value reads as nothing dismissed', () async {
      final InMemoryPreferencesStore prefs = InMemoryPreferencesStore();
      await prefs.write(DuplicateDismissals.prefsKey, 'not json');
      expect(await DuplicateDismissals(prefs).load(), isEmpty);
    });
  });

  group('duplicates list', () {
    late ProviderContainer container;
    late FakeAccountBackend backend;

    setUp(() {
      container = ProviderContainer(
        retry: (int _, Object __) => null,
        overrides: [
          ...contactsTestOverrides(
              server: FakeSyncBackend(), deviceId: 'test-device'),
          authStateChangesProvider
              .overrideWith((ref) => const Stream<AuthState>.empty()),
          currentUserProvider
              .overrideWith((ref) => ref.watch(fakeUserProvider)),
          accountServiceProvider.overrideWith(
            (ref) => AccountService(backend,
                params: testKdf, legacyParams: testKdf),
          ),
        ],
      );
      backend = FakeAccountBackend(
        onUserChanged: (String? email) =>
            container.read(fakeUserProvider.notifier).set(email),
      );
    });

    tearDown(() => container.dispose());

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 40; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 20));
      }
    }

    /// A signed-in app on the Organize tab, with [pairs] pairs of contacts
    /// that share a phone number.
    Future<void> openOrganize(WidgetTester tester, {required int pairs}) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container, child: const ZeroTrustContactsApp()));
      await tester.pump();
      await tester.tap(find.text('Create a Zero-Trust account'));
      await tester.pump();
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Email'), email);
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'), password);
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Confirm password'), password);
      await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
      await settle(tester);
      await tester.tap(find.text('I saved my recovery key somewhere safe'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
      await settle(tester);

      final repo = await container.read(vaultRepositoryProvider.future);
      for (int i = 0; i < pairs; i++) {
        final String n = i.toString().padLeft(2, '0');
        final Future<void> saving = Future.wait(<Future<void>>[
          repo.upsertSavedContact(person('a$n', 'Home $n', '+15550001$n')),
          repo.upsertSavedContact(person('b$n', 'Work $n', '+15550001$n')),
        ]);
        await settle(tester);
        await saving;
      }
      await settle(tester);
      await tester.tap(find.text('Organize'));
      await settle(tester);
    }

    /// Lets the snackbar and the sync timers end, as a closing app does.
    Future<void> finish(WidgetTester tester) async {
      container.read(vaultControllerProvider.notifier).lock();
      await settle(tester);
      await tester.pump(const Duration(seconds: 10));
      await settle(tester);
    }

    Finder organizeList() => find
        .ancestor(
            of: find.text('Duplicate cleanup', skipOffstage: false),
            matching: find.byType(Scrollable))
        .first;

    double offset(WidgetTester tester) =>
        tester.state<ScrollableState>(organizeList()).position.pixels;

    testWidgets('merging keeps the place in a long list',
        (WidgetTester tester) async {
      await openOrganize(tester, pairs: 30);
      final Finder row = find.text('Home 25, Work 25');
      await tester.scrollUntilVisible(row, 200,
          scrollable: find
              .ancestor(
                  of: find.text('Trash', skipOffstage: false),
                  matching: find.byType(Scrollable))
              .first);
      await tester.pump();
      final double before = offset(tester);
      expect(before, greaterThan(300));

      await tester.tap(find.descendant(
          of: find.ancestor(of: row, matching: find.byType(ListTile)),
          matching: find.text('Merge')));
      await tester.pump();
      // The row goes at once, and no spinner replaces the list.
      expect(row, findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await settle(tester);

      expect(row, findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Home 24, Work 24'), findsOneWidget);
      // Still where it was (one row shorter at most), not back at the top.
      expect(offset(tester), greaterThan(before - 100));
      expect(tester.takeException(), isNull);
      await finish(tester);
    });

    testWidgets('"Not a duplicate" removes the row, stays away, and undoes',
        (WidgetTester tester) async {
      await openOrganize(tester, pairs: 2);
      final Finder row = find.text('Home 00, Work 00');
      await tester.ensureVisible(row);
      await tester.pump();
      final Finder close = find.descendant(
          of: find.ancestor(of: row, matching: find.byType(ListTile)),
          matching: find.byTooltip('Not a duplicate'));
      // Merge and the remove button sit side by side at the row's end,
      // inside the screen.
      final Rect mergeRect = tester.getRect(find.descendant(
          of: find.ancestor(of: row, matching: find.byType(ListTile)),
          matching: find.widgetWithText(TextButton, 'Merge')));
      final Rect closeRect = tester.getRect(close);
      expect(mergeRect.right, lessThanOrEqualTo(closeRect.left));
      expect(closeRect.right, lessThanOrEqualTo(432));
      expect(mergeRect.width, lessThan(200));

      await tester.tap(close);
      await settle(tester);
      expect(row, findsNothing);
      expect(find.text('Home 01, Work 01'), findsOneWidget);
      expect(find.text('Removed from the duplicates list'), findsOneWidget);

      // A reload does not bring it back, and both contacts are kept.
      final repo = await container.read(vaultRepositoryProvider.future);
      expect((await repo.loadSavedContacts()).length, 4);
      final Future<void> saving =
          repo.upsertSavedContact(person('z', 'Zed', '+15559999'));
      await settle(tester);
      await saving;
      await settle(tester);
      expect(row, findsNothing);

      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(row, findsOneWidget);
      await finish(tester);
    });

    testWidgets('tapping the row opens both cards; merge from there',
        (WidgetTester tester) async {
      await openOrganize(tester, pairs: 2);
      final Finder row = find.text('Home 01, Work 01');
      await tester.ensureVisible(row);
      await tester.pump();
      await tester.tap(row);
      await settle(tester);

      expect(find.byType(DuplicateReviewPage), findsOneWidget);
      expect(find.text('Compare contacts'), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('review-card-a01')),
          findsOneWidget);
      expect(find.byKey(const ValueKey<String>('review-card-b01')),
          findsOneWidget);
      expect(find.text('+1555000101'), findsNWidgets(2));

      // The two buttons share the bottom row, each about half the screen.
      final Rect no = tester
          .getRect(find.byKey(const ValueKey<String>('review-not-duplicate')));
      final Rect yes =
          tester.getRect(find.byKey(const ValueKey<String>('review-merge')));
      expect(no.left, greaterThanOrEqualTo(0));
      expect(no.right, lessThan(yes.left));
      expect(yes.right, lessThanOrEqualTo(432));
      expect(no.width, greaterThan(150));
      expect((no.width - yes.width).abs(), lessThan(1));
      expect((no.top - yes.top).abs(), lessThan(1));

      // A card opens the contact itself.
      await tester.tap(find.text('Work 01'));
      await settle(tester);
      expect(find.byType(ContactDetailPage), findsOneWidget);
      await tester.pageBack();
      await settle(tester);
      expect(find.byType(DuplicateReviewPage), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('review-merge')));
      await settle(tester);
      expect(find.byType(DuplicateReviewPage), findsNothing);
      expect(find.text('Home 01, Work 01'), findsNothing);
      final repo = await container.read(vaultRepositoryProvider.future);
      expect((await repo.loadSavedContacts()).length, 3);
      await finish(tester);
    });

    testWidgets(
        '"Not a duplicate" on the compare page hides the row after a reload',
        (WidgetTester tester) async {
      await openOrganize(tester, pairs: 2);
      final Finder row = find.text('Home 00, Work 00');
      await tester.ensureVisible(row);
      await tester.pump();
      await tester.tap(row);
      await settle(tester);
      expect(find.byType(DuplicateReviewPage), findsOneWidget);

      // A change in the vault (an edit from a card does the same) reloads
      // the list behind the compare page.
      final repo = await container.read(vaultRepositoryProvider.future);
      final Future<void> saving =
          repo.upsertSavedContact(person('z', 'Zed', '+15559999'));
      await settle(tester);
      await saving;
      await settle(tester);

      await tester
          .tap(find.byKey(const ValueKey<String>('review-not-duplicate')));
      // The row goes at once, before any further reload of the list.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(row, findsNothing);
      await settle(tester);
      expect(find.byType(DuplicateReviewPage), findsNothing);
      expect(row, findsNothing);
      expect(find.text('Home 01, Work 01'), findsOneWidget);
      await finish(tester);
    });

    testWidgets('two shared numbers make one row; a merge uses the saved copy',
        (WidgetTester tester) async {
      await openOrganize(tester, pairs: 1);
      final repo = await container.read(vaultRepositoryProvider.future);
      VaultContact twoPhones(String id, String name, {String company = ''}) =>
          VaultContact.fromJson(<String, dynamic>{
            'id': id,
            'displayName': name,
            'company': company,
            'phones': <String>['+15557770001', '+15557770002'],
            'createdAt': '2026-01-01T00:00:00Z',
            'updatedAt': DateTime.now().toUtc().toIso8601String(),
          });
      Future<void> saving = Future.wait(<Future<void>>[
        repo.upsertSavedContact(twoPhones('x', 'Twin one')),
        repo.upsertSavedContact(twoPhones('y', 'Twin two')),
      ]);
      await settle(tester);
      await saving;
      await settle(tester);
      expect(tester.takeException(), isNull);
      final Finder row = find.textContaining('Twin one');
      expect(row, findsOneWidget);

      // Open the cards, then the contact changes behind the page (as an
      // edit from its card does) and the other one is deleted elsewhere.
      await tester.ensureVisible(row);
      await tester.pump();
      await tester.tap(row);
      await settle(tester);
      expect(find.byType(DuplicateReviewPage), findsOneWidget);
      saving = repo.upsertSavedContact(
          twoPhones('x', 'Twin one', company: 'Acme'));
      await settle(tester);
      await saving;
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey<String>('review-merge')));
      await settle(tester);

      final List<VaultContact> saved = await repo.loadSavedContacts();
      final VaultContact merged = saved.singleWhere(
          (VaultContact c) => c.phones.contains('+15557770001'));
      expect(merged.company, 'Acme', reason: 'the edit is not overwritten');
      expect(saved.length, 3);

      // A stale group whose contact is gone merges nothing.
      expect(
        await tester.runAsync(() => repo.mergeDuplicateContacts(
            <VaultContact>[merged, twoPhones('gone', 'Deleted')])),
        isNull,
      );
      expect((await repo.loadSavedContacts()).length, 3);
      await finish(tester);
    });
  });
}

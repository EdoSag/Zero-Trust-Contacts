
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/testing.dart' show FakeSyncBackend;
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_contacts/app/providers.dart';
import 'package:zerotrust_contacts/integrations/phone_call_settings.dart';
import 'package:zerotrust_contacts/l10n/l10n.dart';
import 'package:zerotrust_contacts/models/vault_contact.dart';
import 'package:zerotrust_contacts/pages/contact_detail_page.dart';
import 'package:zerotrust_contacts/services/vault_repository.dart';

import 'support/contacts_overrides.dart';

class FakeLink implements PhoneCallSettingsLink {
  FakeLink({required this.installed, this.opens = true});

  final bool installed;
  final bool opens;
  final List<String> opened = <String>[];

  @override
  Future<bool> available() async => installed;

  @override
  Future<bool> open(String contactId) async {
    opened.add(contactId);
    return opens;
  }
}

/// A contact's ringtone and vibration live in ZT Phone; the contact page
/// has a row that opens them there, when ZT Phone can show them.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the link to ZT Phone', () {
    const MethodChannel channel = MethodChannel('zt_contacts/link_test');
    late List<MethodCall> calls;

    void answer(WidgetTester tester, Object? Function(MethodCall) reply) {
      calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        MethodCall call,
      ) async {
        calls.add(call);
        return reply(call);
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null));
    }

    testWidgets('asks Android, and sends only the contact id', (
      WidgetTester tester,
    ) async {
      answer(tester, (_) => true);
      const PhoneCallSettingsLink link = PhoneCallSettingsLink(channel);
      expect(await link.available(), isTrue);
      expect(await link.open('c-1'), isTrue);
      expect(calls.map((MethodCall c) => c.method), <String>[
        'phoneCallSettings.available',
        'phoneCallSettings.open',
      ]);
      expect(calls.last.arguments, <String, dynamic>{'contactId': 'c-1'});
    });

    testWidgets('no ZT Phone, an error, or not Android: not available', (
      WidgetTester tester,
    ) async {
      const PhoneCallSettingsLink link = PhoneCallSettingsLink(channel);
      answer(tester, (_) => false);
      expect(await link.available(), isFalse);
      answer(tester, (_) => throw PlatformException(code: 'x'));
      expect(await link.available(), isFalse);
      expect(await link.open('c-1'), isFalse);

      answer(tester, (_) => true);
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        expect(await link.available(), isFalse);
        expect(calls, isEmpty);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });

  group('the contact page', () {
    late ProviderContainer container;
    late VaultContact ada;

    Future<void> pump(
      WidgetTester tester,
      FakeLink link, {
      Locale locale = ZtLanguages.english,
    }) async {
      container = ProviderContainer(
        retry: (int _, Object __) => null,
        overrides: [
          ...contactsTestOverrides(server: FakeSyncBackend(), deviceId: 'phone'),
          phoneCallSettingsLinkProvider.overrideWithValue(link),
        ],
      );
      addTearDown(container.dispose);
      container.listen(vaultControllerProvider, (_, __) {});
      container.listen(ztSyncControllerProvider, (_, __) {});
      container.listen(vaultRepositoryProvider, (_, __) {});
      await tester.runAsync(() async {
        await container
            .read(vaultControllerProvider.notifier)
            .unlock(Uint8List.fromList(List<int>.filled(32, 3)));
        await container.read(ztLocalStoreProvider.future);
        await container.read(ztSyncEngineProvider.future);
        await Future<void>.delayed(Duration.zero);
        final VaultRepository repo =
            await container.read(vaultRepositoryProvider.future);
        ada = VaultContact.fromJson(<String, dynamic>{
          'id': 'ada-1',
          'displayName': 'Ada Lovelace',
          'phones': <String>['+44 7700 900123'],
          'createdAt': '2026-01-01T00:00:00Z',
          'updatedAt': '2026-01-01T00:00:00Z',
        });
        await repo.upsertSavedContact(ada);
      });
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: ZtThemeBuilder(
            builder: (_, ThemeData theme, ThemeData darkTheme, ThemeMode mode) =>
                MaterialApp(
              theme: theme,
              darkTheme: darkTheme,
              themeMode: mode,
              locale: locale,
              supportedLocales: ZtLanguages.supported,
              localizationsDelegates: const <LocalizationsDelegate<Object>>[
                AppL10n.delegate,
                ...ZtLanguages.delegates,
              ],
              home: ContactDetailPage(contact: ada),
            ),
          ),
        ),
      );
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
    }

    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
    }

    testWidgets('with ZT Phone: the row opens that contact there', (
      WidgetTester tester,
    ) async {
      final FakeLink link = FakeLink(installed: true);
      await pump(tester, link);
      await openMenu(tester);
      final Finder row = find.text('Ringtone and vibration');
      expect(row, findsOneWidget);
      // First in the menu, above "Undo changes", fully on screen.
      final Rect rect = tester.getRect(row);
      expect(rect.top, lessThan(tester.getRect(find.text('Undo changes')).top));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(400));

      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(link.opened, <String>['ada-1']);
      expect(find.text('Couldn\'t open ZT Phone.'), findsNothing);
    });

    testWidgets('without ZT Phone there is no row', (WidgetTester tester) async {
      await pump(tester, FakeLink(installed: false));
      await openMenu(tester);
      expect(find.text('Ringtone and vibration'), findsNothing);
      expect(find.text('Undo changes'), findsOneWidget);
      expect(find.text('Move to trash'), findsOneWidget);
    });

    testWidgets('says so when ZT Phone could not be opened', (
      WidgetTester tester,
    ) async {
      await pump(tester, FakeLink(installed: true, opens: false));
      await openMenu(tester);
      await tester.tap(find.text('Ringtone and vibration'));
      await tester.pumpAndSettle();
      expect(find.text('Couldn\'t open ZT Phone.'), findsOneWidget);
    });

    testWidgets('Hebrew', (WidgetTester tester) async {
      await pump(tester, FakeLink(installed: true), locale: ZtLanguages.hebrew);
      await openMenu(tester);
      expect(find.text('רינגטון ורטט'), findsOneWidget);
    });
  });
}

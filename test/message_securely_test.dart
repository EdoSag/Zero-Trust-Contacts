import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/testing.dart' show FakeSyncBackend;
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_contacts/app/providers.dart';
import 'package:zerotrust_contacts/integrations/phone_call_settings.dart';
import 'package:zerotrust_contacts/integrations/zt_messages_link.dart';
import 'package:zerotrust_contacts/l10n/l10n.dart';
import 'package:zerotrust_contacts/models/vault_contact.dart';
import 'package:zerotrust_contacts/pages/contact_detail_page.dart';
import 'package:zerotrust_contacts/services/vault_repository.dart';

import 'support/contacts_overrides.dart';

class NoPhone implements PhoneCallSettingsLink {
  const NoPhone();

  @override
  Future<bool> available() async => false;

  @override
  Future<bool> open(String contactId) async => false;
}

class FakeMessages implements ZtMessagesLink {
  FakeMessages({required this.installed, this.opens = true});

  final bool installed;
  final bool opens;
  final List<String> chats = <String>[];

  @override
  Future<bool> available() async => installed;

  @override
  Future<bool> chat(String number) async {
    chats.add(number);
    return opens;
  }
}

/// "Message securely" hands a contact's number to ZT Messages, which
/// opens a private chat with it, when ZT Messages can.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the link to ZT Messages', () {
    const MethodChannel channel = MethodChannel('zt_contacts/messages_test');
    late List<MethodCall> calls;

    void answer(WidgetTester tester, Object? Function(MethodCall) reply) {
      calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        MethodCall call,
      ) async {
        calls.add(call);
        return reply(call);
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
    }

    testWidgets('asks Android, and sends only the number', (
      WidgetTester tester,
    ) async {
      answer(tester, (_) => true);
      const ZtMessagesLink link = ZtMessagesLink(channel);
      expect(await link.available(), isTrue);
      expect(await link.chat('+44 7700 900123'), isTrue);
      expect(calls.map((MethodCall c) => c.method), <String>[
        'ztMessages.available',
        'ztMessages.chat',
      ]);
      expect(calls.last.arguments, <String, dynamic>{
        'number': '+44 7700 900123',
      });
    });

    testWidgets('no ZT Messages, an error, or not Android: not available', (
      WidgetTester tester,
    ) async {
      const ZtMessagesLink link = ZtMessagesLink(channel);
      answer(tester, (_) => false);
      expect(await link.available(), isFalse);
      answer(tester, (_) => throw PlatformException(code: 'x'));
      expect(await link.available(), isFalse);
      expect(await link.chat('1'), isFalse);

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
      FakeMessages messages, {
      Locale locale = ZtLanguages.english,
    }) async {
      container = ProviderContainer(
        retry: (int _, Object __) => null,
        overrides: [
          ...contactsTestOverrides(
            server: FakeSyncBackend(),
            deviceId: 'phone',
          ),
          phoneCallSettingsLinkProvider.overrideWithValue(const NoPhone()),
          ztMessagesLinkProvider.overrideWithValue(messages),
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
        final VaultRepository repo = await container.read(
          vaultRepositoryProvider.future,
        );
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
            builder:
                (_, ThemeData theme, ThemeData darkTheme, ThemeMode mode) =>
                    MaterialApp(
                      theme: theme,
                      darkTheme: darkTheme,
                      themeMode: mode,
                      locale: locale,
                      supportedLocales: ZtLanguages.supported,
                      localizationsDelegates:
                          const <LocalizationsDelegate<Object>>[
                            AppL10n.delegate,
                            ...ZtLanguages.delegates,
                          ],
                      home: ContactDetailPage(contact: ada),
                    ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('with ZT Messages: the button and the number row open a '
        'private chat there', (WidgetTester tester) async {
      final FakeMessages messages = FakeMessages(installed: true);
      await pump(tester, messages);
      final Finder button = find.byKey(
        const ValueKey<String>('message-securely'),
      );
      expect(button, findsOneWidget);
      expect(find.text('Message securely'), findsOneWidget);
      final Rect rect = tester.getRect(button);
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(400));
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(messages.chats, <String>['+44 7700 900123']);

      final Finder row = find.byKey(
        const ValueKey<String>('message-securely-+44 7700 900123'),
      );
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(messages.chats, hasLength(2));
      expect(find.text('Couldn\'t open ZT Messages.'), findsNothing);
    });

    testWidgets('without ZT Messages there is no button', (
      WidgetTester tester,
    ) async {
      await pump(tester, FakeMessages(installed: false));
      expect(
        find.byKey(const ValueKey<String>('message-securely')),
        findsNothing,
      );
      expect(find.byIcon(Icons.lock_outline), findsNothing);
    });

    testWidgets('says so when ZT Messages could not be opened', (
      WidgetTester tester,
    ) async {
      await pump(tester, FakeMessages(installed: true, opens: false));
      await tester.tap(find.byKey(const ValueKey<String>('message-securely')));
      await tester.pumpAndSettle();
      expect(find.text('Couldn\'t open ZT Messages.'), findsOneWidget);
    });

    testWidgets('Hebrew', (WidgetTester tester) async {
      await pump(
        tester,
        FakeMessages(installed: true),
        locale: ZtLanguages.hebrew,
      );
      expect(find.text('הודעה מאובטחת'), findsOneWidget);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_contacts/app/app_gate.dart';
import 'package:zerotrust_contacts/l10n/l10n.dart';
import 'package:zerotrust_contacts/sharing/shared_books.dart';

const ZtAppConfig contactsAppConfig = ZtAppConfig(
  appId: 'contacts',
  displayName: 'Zero-Trust Contacts',
);

Future<void> main() => ztRunApp(
  config: contactsAppConfig,
  beforeStart: () => dotenv.load(fileName: '.env'),
  server: () => ZtServer.fromEnv(dotenv.env),
  overrides: [
    // Shared address books: only owners rename one (the server checks
    // it too).
    ztSpacePolicyProvider.overrideWithValue(contactsSpacePolicy),
  ],
  app: const ZeroTrustContactsApp(),
);

class ZeroTrustContactsApp extends StatelessWidget {
  const ZeroTrustContactsApp({super.key});

  @override
  Widget build(BuildContext context) {
    // English (default) or Hebrew, from Settings → Appearance → Language.
    // Any touch on any screen, including ones pushed over the list (editor,
    // settings, imports), counts as activity for auto-lock.
    return const ZtAppFrame(
      // On-device task switcher label; the store name is Zero-Trust Contacts.
      title: 'ZT Contacts',
      localizationsDelegates: [AppL10n.delegate],
      home: AppGate(),
    );
  }
}

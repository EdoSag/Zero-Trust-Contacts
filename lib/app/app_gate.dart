import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_contacts/linked/linked_apps.dart';
import 'package:zerotrust_contacts/app/providers.dart';
import 'package:zerotrust_contacts/carddav/carddav_bridge.dart';
import 'package:zerotrust_contacts/legacy/legacy_import_controller.dart';
import 'package:zerotrust_contacts/pages/home_page.dart';
import 'package:zerotrust_contacts/phone_sync/phone_sync_controller.dart';
import 'package:zerotrust_contacts/services/vault_repository.dart';
import 'package:zerotrust_contacts/l10n/l10n.dart';
import 'email_links.dart';

/// The shared account gate ([ZtAccountGate]) around the address book.
///
/// With an account: sign in, unlock with the password or biometrics,
/// recovery key first. Without one ("Use without an account"): the contacts
/// stay on this device under a key made on the device, and unlock with the
/// phone's screen lock or the app passcode. Signing in later offers to move
/// them into the account.
class AppGate extends ConsumerWidget {
  const AppGate({super.key});

  /// Derives the keys of the sibling apps whose items a contact's timeline
  /// shows (ZT Phone, Calendar, Tasks; read only) while the account key is
  /// at hand. Contacts kept on this device only have no other apps to show.
  static Future<void> _beforeOpen(WidgetRef ref, UnlockResult result) async {
    final LinkedKeys linked = ref.read(linkedKeysProvider.notifier);
    if (result.local) {
      linked.clear();
      return;
    }
    await linked.deriveFrom(result.dek).catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Touches count as activity for auto-lock: see ZeroTrustContactsApp.
    return ZtAccountGate(
      emailRedirectTo: EmailLinks.confirmed,
      passwordResetRedirectTo: EmailLinks.passwordReset,
      beforeOpen: (UnlockResult result) => _beforeOpen(ref, result),
      // The copy in the phone's contacts goes with the account.
      onSignedOut: () => ref.read(phoneSyncProvider.notifier).signedOut().ignore(),
      home: (_) => const _ContactsHome(),
    );
  }
}

/// The address book once the encrypted store is open, which is also when
/// sync starts and earlier contacts are brought over.
class _ContactsHome extends ConsumerStatefulWidget {
  const _ContactsHome();

  @override
  ConsumerState<_ContactsHome> createState() => _ContactsHomeState();
}

class _ContactsHomeState extends ConsumerState<_ContactsHome> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(vaultRepositoryProvider, (_, next) {
      if (next case AsyncData(:final VaultRepository value)) {
        ref.read(legacyImportProvider.notifier).runQuietly();
        // Contacts in the trash for 30 days are deleted for good.
        value.purgeExpiredTrash().ignore();
      }
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    // Keeps sync running while the app is open, and the phone's copy of
    // contacts (if turned on) up to date.
    ref.watch(ztSyncControllerProvider);
    ref.watch(phoneSyncProvider);
    // And every shared address book (on unlock, live, every 5 minutes).
    ref.watch(ztSpacesProvider);
    // And the desktop contacts bridge, if this account turned it on.
    ref.watch(desktopBridgeProvider);

    return switch (ref.watch(vaultRepositoryProvider)) {
      AsyncData() => const HomePage(),
      AsyncError(:final Object error) when error is! VaultIsLocked => Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.cantOpenContacts(ztErrorMessage(error)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => ref.invalidate(vaultRepositoryProvider),
                    child: Text(context.l10n.tryAgain),
                  ),
                ],
              ),
            ),
          ),
        ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

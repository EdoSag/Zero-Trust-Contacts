import 'package:flutter/material.dart';
import 'package:zerotrust_contacts/import/android_account_contacts.dart';
import 'package:zerotrust_contacts/l10n/l10n.dart';
import 'package:zerotrust_contacts/models/vault_contact.dart';
import 'package:zt_keyboard_pick/zt_keyboard_pick.dart';

/// One thing of a contact that ZT Keyboard can type.
class PickValue {
  const PickValue(this.field, this.text);

  /// `name`, `phone`, `email` or `address`.
  final String field;
  final String text;
}

/// What can be typed for [contact]: the name, then every phone number, email
/// and address, without blanks or repeats.
List<PickValue> pickValuesOf(VaultContact contact) {
  final List<PickValue> values = <PickValue>[];
  final Set<String> seen = <String>{};
  void add(String field, String raw) {
    final String text = raw.trim();
    if (text.isNotEmpty && seen.add(text)) {
      values.add(PickValue(field, text));
    }
  }

  add('name', contact.displayName);
  for (final String phone in contact.phones) {
    add('phone', phone);
  }
  for (final String email in contact.emails) {
    add('email', email);
  }
  for (final String address in contact.addresses) {
    add('address', address);
  }
  return values;
}

/// The contacts among [contacts] whose name, number, email or company holds
/// [query], A to Z. Numbers match whatever their spacing.
List<VaultContact> pickMatches(List<VaultContact> contacts, String query) {
  final String needle = query.trim().toLowerCase();
  final String digits = needle.replaceAll(RegExp(r'[^0-9]'), '');
  bool matches(VaultContact contact) {
    if (needle.isEmpty) {
      return true;
    }
    if (contact.displayName.toLowerCase().contains(needle) ||
        contact.company.toLowerCase().contains(needle) ||
        contact.emails.any((String e) => e.toLowerCase().contains(needle))) {
      return true;
    }
    return digits.isNotEmpty &&
        contact.phones.any(
          (String p) => p.replaceAll(RegExp(r'[^0-9]'), '').contains(digits),
        );
  }

  return contacts
      .where((VaultContact c) => pickValuesOf(c).isNotEmpty && matches(c))
      .toList()
    ..sort(
      (VaultContact a, VaultContact b) =>
          a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
    );
}

/// A contact of the phone's address book (not in the vault) with every
/// field read from the phone: the list only carries its name and first
/// number (C-8). [fields] is what the Android side returns for it; the
/// list's own name and id are kept.
VaultContact withPhoneDetails(
  VaultContact listed,
  Map<String, dynamic>? fields,
) {
  if (fields == null) return listed;
  final VaultContact full = accountImportFromFields(<Map<String, dynamic>>[
    fields,
  ]).contacts.single;
  List<String> union(List<String> a, List<String> b) =>
      <String>{...a, ...b}.toList();
  return listed.copyWith(
    phones: union(listed.phones, full.phones),
    emails: full.emails,
    addresses: full.addresses,
    company: listed.company.isEmpty ? full.company : listed.company,
    valueTypes: full.valueTypes,
  );
}

/// Contacts in the picker that come from the phone, not the vault.
bool isPhoneOnly(VaultContact contact) => contact.id.startsWith('device_');

/// ZT Keyboard's "Insert from ZT apps" key opened Contacts. Called once
/// the vault is unlocked: when this screen was opened for a pick (the
/// Android side, `ZtKeyboardPick.onCreate` in MainActivity, already checked
/// that the asking app is signed with this app's own key), opens
/// [ContactsPickPage] for [contacts] and hands back the one text the user
/// tapped, or nothing when they go back. Returns whether there was a pick.
Future<bool> takeContactsKeyboardPick(
  BuildContext context, {
  required List<VaultContact> contacts,
  Future<Map<String, dynamic>?> Function(String deviceId)? loadPhoneDetails,
}) => ztTakeKeyboardPick(
  context,
  (_) =>
      ContactsPickPage(contacts: contacts, loadPhoneDetails: loadPhoneDetails),
);

/// What [value] of [contact] is, under it in the sheet: "Name", or the
/// number's, email's or address's own label ("Mobile", "Work").
String pickFieldLabel(AppL10n l10n, VaultContact contact, PickValue value) =>
    switch (value.field) {
      'name' => l10n.name,
      'phone' => contact.typeLabel(
        'phone',
        value.text,
        fallback: l10n.phoneLabel,
      ),
      'email' => contact.typeLabel('email', value.text, fallback: l10n.email),
      _ => contact.typeLabel('address', value.text, fallback: l10n.address),
    };

IconData _icon(String field) => switch (field) {
  'name' => Icons.person_outline,
  'phone' => Icons.phone_outlined,
  'email' => Icons.email_outlined,
  _ => Icons.place_outlined,
};

/// The sheet rows for [contact]: everything that can be typed of it
/// ([pickValuesOf]), numbers, emails and addresses kept left to right.
List<ZtPickEntry> pickChoicesOf(AppL10n l10n, VaultContact contact) =>
    <ZtPickEntry>[
      for (final PickValue value in pickValuesOf(contact))
        ZtPickEntry(
          leading: Icon(_icon(value.field)),
          title: value.field == 'name' ? value.text : ltr(value.text),
          subtitle: pickFieldLabel(l10n, contact, value),
          text: value.text,
        ),
    ];

/// Opened by ZT Keyboard's "Insert from ZT apps" key, after the vault was
/// unlocked: the user taps a contact and then the one thing to type. The
/// shared pick page (`ZtPickPage`) with Contacts' own contacts and words;
/// pops with that text, or with nothing when the user goes back.
class ContactsPickPage extends StatelessWidget {
  const ContactsPickPage({
    super.key,
    required this.contacts,
    this.loadPhoneDetails,
  });

  final List<VaultContact> contacts;

  /// Reads every field of a phone-only contact (by its Android id, the
  /// part after `device_`). Null: only what the list holds.
  final Future<Map<String, dynamic>?> Function(String deviceId)?
  loadPhoneDetails;

  ZtPickEntry _entry(AppL10n l10n, VaultContact contact) {
    final String detail = contact.phones.isNotEmpty
        ? ltr(contact.phones.first)
        : contact.emails.isNotEmpty
        ? ltr(contact.emails.first)
        : contact.company;
    final Future<Map<String, dynamic>?> Function(String)? load =
        loadPhoneDetails;
    return ZtPickEntry(
      leading: const CircleAvatar(child: Icon(Icons.person_outline)),
      title: contact.displayName.trim().isEmpty ? detail : contact.displayName,
      subtitle: detail.isEmpty ? null : detail,
      // What the list holds; also what is offered when the phone can't be
      // read now.
      choices: pickChoicesOf(l10n, contact),
      loadChoices: load != null && isPhoneOnly(contact)
          ? () async => pickChoicesOf(
              l10n,
              withPhoneDetails(
                contact,
                await load(contact.id.substring('device_'.length)),
              ),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppL10n l10n = context.l10n;
    return ZtPickPage(
      title: l10n.insertIntoKeyboard,
      searchHint: l10n.searchContacts,
      hint: l10n.insertPickHint,
      // A contact with only a name still opens its sheet, as before.
      oneChoiceAtOnce: false,
      emptyText: (_) => l10n.insertNothingToInsert,
      sections: (String query) => <ZtPickSection>[
        ZtPickSection(
          entries: <ZtPickEntry>[
            for (final VaultContact contact in pickMatches(contacts, query))
              _entry(l10n, contact),
          ],
        ),
      ],
    );
  }
}

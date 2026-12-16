import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_contacts/app/contacts_collection.dart';
import 'package:zerotrust_contacts/models/vault_contact.dart';
import 'package:zt_suite_items/zt_suite_items.dart' show SuiteContact;

/// The other apps (ZT Tasks, Phone, Calendar, Messages) read ZT Contacts'
/// items through the core's shared reader (zt_suite_items). These pin
/// Contacts' own item format to it, so a change on either side shows up
/// here.
void main() {
  VaultContact contact(Map<String, dynamic> json) =>
      VaultContact.fromJson(<String, dynamic>{
        'id': 'c1',
        'createdAt': '2026-01-01T00:00:00Z',
        'updatedAt': '2026-01-01T00:00:00Z',
        ...json,
      });

  test('a contact as Contacts stores it reads through the shared reader', () {
    final VaultContact ada = contact(<String, dynamic>{
      'displayName': 'Ada Lovelace',
      'firstName': 'Ada',
      'lastName': 'Lovelace',
      'company': 'Analytical Engines',
      'notes': 'Met at the conference',
      'phones': <String>['+44 7700 900123'],
      'emails': <String>['ada@example.com'],
      'addresses': <String>['12 St James Square, London'],
      'labels': <String>['Work'],
      'birthdays': <String>['1815-12-10', '--06-12'],
      'isFavorite': true,
    });
    final Map<String, Object?> json = contactsCollection.encode(ada);
    expect(json['kind'], 'contact');

    final SuiteContact read = SuiteContact.fromItem(ada.id, json)!;
    expect(read.id, 'c1');
    expect(read.name, 'Ada Lovelace');
    expect(read.company, 'Analytical Engines');
    expect(read.notes, 'Met at the conference');
    expect(read.phones, <String>[
      '+44 7700 900123',
    ], reason: 'phones are stored as plain strings');
    expect(read.emails, <String>['ada@example.com']);
    expect(read.addresses, <String>['12 St James Square, London']);
    expect(read.labels, <String>['Work']);
    expect(read.birthdays, <(int, int, int?)>[(12, 10, 1815), (6, 12, null)]);
    expect(read.isFavorite, isTrue);
    expect(read.isBlocked, isFalse);
  });

  test('a contact without a display name is named as Contacts names it', () {
    final VaultContact named = contact(<String, dynamic>{
      'firstName': 'Grace',
      'lastName': 'Hopper',
    });
    expect(
      SuiteContact.fromItem(named.id, contactsCollection.encode(named))!.name,
      named.displayName,
    );

    final VaultContact blocked = contact(<String, dynamic>{
      'displayName': 'Spam caller',
      'phones': <String>['+1 555 0100'],
      'isBlocked': true,
    });
    expect(
      SuiteContact.fromItem(
        blocked.id,
        contactsCollection.encode(blocked),
      )!.isBlocked,
      isTrue,
    );
  });

  test('a contact in the trash is not read as a contact', () {
    final VaultContact gone = contact(<String, dynamic>{'displayName': 'Old'});
    final Map<String, Object?> json = trashCollection.encode(
      TrashedContact(contact: gone, deletedAt: DateTime.utc(2026, 12, 1)),
    );
    expect(json['kind'], 'contact_trash');
    expect(SuiteContact.fromItem(gone.id, json), isNull);
  });
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get tryAgain => 'Try again';

  @override
  String get bringOverYourContactsFrom =>
      'Bring over your contacts from before the update';

  @override
  String get contactsNowUsesYourZero =>
      'Contacts now uses your Zero-Trust account. Enter your password once to move your earlier contacts across.';

  @override
  String get later => 'Later';

  @override
  String get bringOver => 'Bring over';

  @override
  String get thatPasswordDoesntOpenYour =>
      'That password doesn\'t open your earlier contacts. If you changed it since, use the one from before.';

  @override
  String get couldntBringThemOverCheck =>
      'Couldn\'t bring them over. Check your connection and try again.';

  @override
  String get earlierContacts => 'Earlier contacts';

  @override
  String get enterThePasswordYouUsed =>
      'Enter the password you used in Contacts before this update. It\'s only needed once; nothing is sent to the server.';

  @override
  String get passwordFromBefore => 'Password from before';

  @override
  String get cancel => 'Cancel';

  @override
  String get undo => 'Undo';

  @override
  String get changesUndoneOnEveryDevice => 'Changes undone on every device.';

  @override
  String get blockContact => 'Block contact';

  @override
  String get thisContactWillBeMarked =>
      'This contact will be marked as blocked.';

  @override
  String get reasonOptional => 'Reason (optional)';

  @override
  String get eGSpamUnwantedContact => 'e.g. Spam, unwanted contact…';

  @override
  String get block => 'Block';

  @override
  String get unblockContact => 'Unblock contact';

  @override
  String get thisContactWillBeUnblocked => 'This contact will be unblocked.';

  @override
  String get unblock => 'Unblock';

  @override
  String get whatsappIsntInstalledOrDoesnt =>
      'WhatsApp isn\'t installed, or doesn\'t know this number.';

  @override
  String get signalIsntInstalled => 'Signal isn\'t installed.';

  @override
  String get noAppOnThisPhone => 'No app on this phone can open that.';

  @override
  String get scanWithAnotherPhonesCamera =>
      'Scan with another phone\'s camera to add this contact. Anyone who can see the code can read it.';

  @override
  String get done => 'Done';

  @override
  String get secureSharePackage => 'Secure share package';

  @override
  String get copyBothPackageAndPassphrase =>
      'Copy both package and passphrase to share securely.';

  @override
  String get passphraseCopied => 'Passphrase copied';

  @override
  String get copyPassphrase => 'Copy passphrase';

  @override
  String get packageCopied => 'Package copied';

  @override
  String get copyPackage => 'Copy package';

  @override
  String get email => 'Email';

  @override
  String get address => 'Address';

  @override
  String get company => 'Company';

  @override
  String get birthday => 'Birthday';

  @override
  String get notes => 'Notes';

  @override
  String get copied => 'Copied';

  @override
  String get call => 'Call';

  @override
  String get text => 'Text';

  @override
  String get directions => 'Directions';

  @override
  String get share => 'Share';

  @override
  String get shareAsVcard => 'Share as vCard';

  @override
  String get showQrCode => 'Show QR code';

  @override
  String get encryptedShare => 'Encrypted share';

  @override
  String get edit => 'Edit';

  @override
  String get saveToTheVault => 'Save to the vault';

  @override
  String get undoChanges => 'Undo changes';

  @override
  String get moveToTrash => 'Move to trash';

  @override
  String get ringtoneAndVibration => 'Ringtone and vibration';

  @override
  String get couldNotOpenZtPhone => 'Couldn\'t open ZT Phone.';

  @override
  String get messageSecurely => 'Message securely';

  @override
  String messageSecurelyNumber(String number) {
    return 'Message $number securely in ZT Messages';
  }

  @override
  String get couldNotOpenZtMessages => 'Couldn\'t open ZT Messages.';

  @override
  String get blocked => 'Blocked';

  @override
  String get favorite => 'Favorite';

  @override
  String get pin => 'Pin';

  @override
  String get noPhone => 'no phone';

  @override
  String get noEmail => 'no email';

  @override
  String get noCompany => 'no company';

  @override
  String get otherAddress => 'other address';

  @override
  String get otherLabels => 'other labels';

  @override
  String get otherNotes => 'other notes';

  @override
  String get otherBirthday => 'other birthday';

  @override
  String get notAFavourite => 'not a favourite';

  @override
  String get notBlocked => 'not blocked';

  @override
  String get smallDifferences => 'Small differences';

  @override
  String get goBackToThisVersion => 'Go back to this version?';

  @override
  String get goBack => 'Go back';

  @override
  String get noEarlierVersionsOfThis =>
      'No earlier versions of this contact on this phone yet.\nVersions come from the daily, weekly and before-import restore points.';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get takeAPhoto => 'Take a photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get addAtLeastOneContact => 'Add at least one contact detail to save.';

  @override
  String get youMayAlreadyHaveThis => 'You may already have this contact';

  @override
  String get youMayAlreadyHaveThese => 'You may already have these contacts';

  @override
  String get addTheNewDetailsTo => 'Add the new details to this contact';

  @override
  String get openThisContactInstead => 'Open this contact instead';

  @override
  String get tapAContactToAdd =>
      'Tap a contact to add the new details to it, or save a separate contact anyway.';

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String get selectBirthday => 'Select birthday';

  @override
  String get noLabel => 'No label';

  @override
  String get remove => 'Remove';

  @override
  String get close => 'Close';

  @override
  String get editContact => 'Edit contact';

  @override
  String get newContact => 'New contact';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get save => 'Save';

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get addPhone => 'Add phone';

  @override
  String get withCountryCodeLike972 =>
      'With country code, like +972 50 123 4567';

  @override
  String get addEmail => 'Add email';

  @override
  String get addAddress => 'Add address';

  @override
  String get streetCityCountry => 'Street, city, country';

  @override
  String get addBirthday => 'Add birthday';

  @override
  String get label => 'Label';

  @override
  String get addLabel => 'Add label';

  @override
  String get familyWorkGym => 'Family, Work, Gym…';

  @override
  String get websiteOrOther => 'Website or other';

  @override
  String get addWebsiteOrOtherDetail => 'Add website or other detail';

  @override
  String get readingThisIphonesContacts => 'Reading this iPhone\'s contacts…';

  @override
  String get iphoneContacts => 'iPhone contacts';

  @override
  String get reading => 'Reading…';

  @override
  String get thatFileIsNotA =>
      'That file has no contacts ZT Contacts can read. Use a vCard (.vcf) or CSV export.';

  @override
  String get encryptingAndSaving => 'Encrypting and saving…';

  @override
  String get everythingWasAlreadyInYour =>
      'Everything was already in your vault.';

  @override
  String get importContacts => 'Import contacts';

  @override
  String get allowAccessToContacts => 'Allow access to contacts';

  @override
  String get allow => 'Allow';

  @override
  String get contactsOnThisIphone => 'Contacts on this iPhone';

  @override
  String get ztContactsIsNotAllowed =>
      'ZT Contacts is not allowed to read your contacts. Turn it on in the iPhone Settings app under Privacy & Security, Contacts, then try again.';

  @override
  String get copiesEverythingTheIphoneContacts =>
      'Copies everything the iPhone Contacts app shows (iCloud and other accounts) into your vault. You see what will change before anything is saved, and people you already have are merged, not doubled.';

  @override
  String get importFromThisIphone => 'Import from this iPhone';

  @override
  String get readyToImport => 'Ready to import';

  @override
  String get newLabel => 'New';

  @override
  String get updated => 'Updated';

  @override
  String get alreadyHere => 'Already here';

  @override
  String get everythingInThisSourceIs =>
      'Everything in this source is already in your vault.';

  @override
  String get thisExportLinksToPhotos =>
      'This export links to photos instead of including them. Downloading connects to Google\'s photo server, which sees this phone\'s address. Photos are then encrypted like everything else.';

  @override
  String get update => 'Update';

  @override
  String get back => 'Back';

  @override
  String get nothingToImport => 'Nothing to import';

  @override
  String get importPhotos => 'Import photos';

  @override
  String get noGoogleSignInNeeded =>
      'No sign-in to Google, Apple or Microsoft needed. Your contacts are read on this device and encrypted before they are saved or synced.';

  @override
  String get createANewContact => 'Create a new contact';

  @override
  String get addToAContactI => 'Add to a contact I already have';

  @override
  String get searchYourContacts => 'Search your contacts';

  @override
  String get searchNamePhoneEmailNotes => 'Search name, phone, email, notes';

  @override
  String get settings => 'Settings';

  @override
  String get all => 'All';

  @override
  String get sort => 'Sort';

  @override
  String get firstNameAToZ => 'First name, A to Z';

  @override
  String get lastNameAToZ => 'Last name, A to Z';

  @override
  String get recentlyChanged => 'Recently changed';

  @override
  String get bySource => 'By source';

  @override
  String get recent => 'Recent';

  @override
  String get source => 'Source';

  @override
  String get addALabel => 'Add a label';

  @override
  String get add => 'Add';

  @override
  String get merge => 'Merge';

  @override
  String get cancelSelection => 'Cancel selection';

  @override
  String get selectNone => 'Select none';

  @override
  String get selectAll => 'Select all';

  @override
  String get bringYourIphoneContacts => 'Bring your iPhone contacts';

  @override
  String get bringYourGoogleContacts => 'Bring your Google contacts';

  @override
  String get importThemIntoYourEncrypted =>
      'Import them into your encrypted vault in a few taps.';

  @override
  String get importLabel => 'Import';

  @override
  String get contactsPermissionDeniedShowingVault =>
      'Contacts permission denied. Showing vault-only contacts.';

  @override
  String get noContactsMatchTheCurrent =>
      'No contacts match the current filters.';

  @override
  String get pinned => 'Pinned';

  @override
  String get favorites => 'Favorites';

  @override
  String get frequent => 'Frequent';

  @override
  String get noHighlightsYetStarPin =>
      'No highlights yet. Star/pin contacts to see them here.';

  @override
  String get trash => 'Trash';

  @override
  String get deletedContactsKeptFor30 => 'Deleted contacts, kept for 30 days';

  @override
  String get scanAContactQrCode => 'Scan a contact QR code';

  @override
  String get addAContactSomeoneShows => 'Add a contact someone shows you';

  @override
  String get scanABusinessCard => 'Scan a business card';

  @override
  String get readOnThisPhoneThe =>
      'Read on this phone, the picture is never uploaded';

  @override
  String get labels => 'Labels';

  @override
  String get manageLabels => 'Manage labels';

  @override
  String get noLabelsYet => 'No labels yet';

  @override
  String get smartGroups => 'Smart groups';

  @override
  String get duplicateCleanup => 'Duplicate cleanup';

  @override
  String get noDuplicatesDetected => 'No duplicates detected';

  @override
  String get contacts => 'Contacts';

  @override
  String get highlights => 'Highlights';

  @override
  String get organize => 'Organize';

  @override
  String get labelName => 'Label name';

  @override
  String get addAContactFirstThen =>
      'Add a contact first, then you can put it in a label.';

  @override
  String get newLabelX => 'New label';

  @override
  String get next => 'Next';

  @override
  String get noLabelsYetMakeOne =>
      'No labels yet. Make one for family, a team or a class, then email or text everyone in it at once.';

  @override
  String get renameLabel => 'Rename label';

  @override
  String get rename => 'Rename';

  @override
  String get theContactsStayOnlyThe =>
      'The contacts stay. Only the label is taken off them.';

  @override
  String get deleteLabel => 'Delete label';

  @override
  String get everyContactAlreadyHasThis =>
      'Every contact already has this label.';

  @override
  String get nobodyHereHasAnEmail => 'Nobody here has an email address.';

  @override
  String get noMailAppCouldBe => 'No mail app could be opened.';

  @override
  String get nobodyHereHasAPhone => 'Nobody here has a phone number.';

  @override
  String get noMessagesAppCouldBe => 'No messages app could be opened.';

  @override
  String get clearSelection => 'Clear selection';

  @override
  String get removeFromLabel => 'Remove from label';

  @override
  String get addContacts => 'Add contacts';

  @override
  String get emailAll => 'Email all';

  @override
  String get textAll => 'Text all';

  @override
  String get nobodyHasThisLabelAny => 'Nobody has this label any more.';

  @override
  String get searchContacts => 'Search contacts';

  @override
  String get syncConflicts => 'Sync conflicts';

  @override
  String get noConflictsWhenTheSame =>
      'No conflicts. When the same contact is edited on two devices, the newer edit is kept and yours shows up here.';

  @override
  String get deletedOnAnotherDeviceAfter =>
      'Deleted on another device after you edited it.';

  @override
  String get editedOnAnotherDeviceAfter =>
      'Edited on another device after your edit.';

  @override
  String get keepDeleted => 'Keep deleted';

  @override
  String get keepTheNewerOne => 'Keep the newer one';

  @override
  String get useMine => 'Use mine';

  @override
  String get combine => 'Combine';

  @override
  String get qrCode => 'QR code';

  @override
  String get thatCodeIsNotA => 'That code is not a contact.';

  @override
  String get allowTheCameraForZt =>
      'Allow the camera for ZT Contacts in the phone\'s settings to scan a code.';

  @override
  String get pointTheCameraAtA =>
      'Point the camera at a contact QR code. It is read on this phone only.';

  @override
  String get bringOverContactsFromBefore =>
      'Bring over contacts from before the update';

  @override
  String get needsYourPasswordFromBefore =>
      'Needs your password from before, once';

  @override
  String get showInPhoneAndMessages => 'Show in Phone and Messages';

  @override
  String get onCallerIdAndThe =>
      'On: caller ID and the dialer show your contacts';

  @override
  String get offCallsFromContactsShow =>
      'Off: calls from contacts show only the number';

  @override
  String get fromThisIphoneOrA => 'From this iPhone, or an export file';

  @override
  String get accountsOnThisPhoneOr =>
      'Phone accounts, SIM card, or an export file';

  @override
  String get restorePoints => 'Restore points';

  @override
  String get undoAnImportMergeOr => 'Undo an import, merge or restore';

  @override
  String get none => 'None';

  @override
  String get activityOnThisDevice => 'Activity on this device';

  @override
  String get saveAnEncryptedBackup => 'Save an encrypted backup';

  @override
  String get aFileSealedWithA => 'A file sealed with a passphrase you choose';

  @override
  String get copyToTheClipboardInstead => 'Copy to the clipboard instead';

  @override
  String get restoreAnEncryptedBackup => 'Restore an encrypted backup';

  @override
  String get fromABackupFile => 'From a backup file';

  @override
  String get pasteTheBackupTextInstead => 'Paste the backup text instead';

  @override
  String get exportContactsAsAVcard => 'Export contacts as a vCard file';

  @override
  String get notEncryptedWorksWithGoogle =>
      'Not encrypted. Works with Google, Apple and other apps';

  @override
  String get pasteVcardTextInstead => 'Paste vCard text instead';

  @override
  String get exportEncryptedBackup => 'Export encrypted backup';

  @override
  String get passphrase8Characters => 'Passphrase (8+ characters)';

  @override
  String get thePassphraseNeedsAtLeast =>
      'The passphrase needs at least 8 characters.';

  @override
  String get encryptedBackupCopiedToThe =>
      'Encrypted backup copied to the clipboard.';

  @override
  String get encryptedBackupSaved => 'Encrypted backup saved.';

  @override
  String get nothingWasSaved => 'Nothing was saved.';

  @override
  String get restoreEncryptedBackup => 'Restore encrypted backup';

  @override
  String get backupText => 'Backup text';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get theBackupAndItsPassphrase =>
      'The backup and its passphrase are both needed.';

  @override
  String get thereAreNoContactsTo => 'There are no contacts to export yet.';

  @override
  String get vcardCopiedToTheClipboard => 'vCard copied to the clipboard.';

  @override
  String get importVcard => 'Import vCard';

  @override
  String get pasteVcardText => 'Paste vCard text';

  @override
  String get deleteForGood => 'Delete for good?';

  @override
  String get delete => 'Delete';

  @override
  String get deletedForGood => 'Deleted for good.';

  @override
  String get emptyTheTrash => 'Empty the trash?';

  @override
  String get emptyTrash => 'Empty trash';

  @override
  String get theTrashIsEmptyDeleted =>
      'The trash is empty.\nDeleted contacts stay here for 30 days.';

  @override
  String get contactsInTheTrashAre =>
      'Contacts in the trash are deleted for good after 30 days.';

  @override
  String get restore => 'Restore';

  @override
  String get deleteForGoodX => 'Delete for good';

  @override
  String get deletedForGoodToday => 'Deleted for good today';

  @override
  String get restoreThisPoint => 'Restore this point?';

  @override
  String get restorePointSaved => 'Restore point saved.';

  @override
  String get saveNow => 'Save now';

  @override
  String get noRestorePointsYet => 'No restore points yet.';

  @override
  String get noActivityYet => 'No activity yet.';

  @override
  String get contactsPermissionIsNeededTo =>
      'Contacts permission is needed to show contacts in the Phone and Messages apps.';

  @override
  String get removeFromThePhone => 'Remove from the phone?';

  @override
  String get theCopiesInThePhones =>
      'The copies in the phone\'s contacts are removed. Your contacts stay in the vault. Calls will show numbers instead of names.';

  @override
  String get phoneAndMessages => 'Phone and Messages';

  @override
  String get showContactsInPhoneAnd => 'Show contacts in Phone and Messages';

  @override
  String get callerIdTheDialerAnd =>
      'Caller ID, the dialer and messaging apps see names';

  @override
  String get thisPutsAnUnencryptedCopy =>
      'This puts an unencrypted copy of the details you pick below in the phone\'s own contacts, under a \"ZT Contacts\" account. Any app you allow to read contacts can see that copy. Your vault stays encrypted and is still where you edit contacts; the copy updates while the app is unlocked and is removed when you turn this off or sign out.';

  @override
  String get whatLeavesTheVault => 'What leaves the vault';

  @override
  String get name => 'Name';

  @override
  String get alwaysSoCallsShowWho => 'Always, so calls show who it is';

  @override
  String get phoneNumbers => 'Phone numbers';

  @override
  String get neededForCallerId => 'Needed for caller ID';

  @override
  String get photos => 'Photos';

  @override
  String get emailAddresses => 'Email addresses';

  @override
  String get addresses => 'Addresses';

  @override
  String get birthdays => 'Birthdays';

  @override
  String get favourites => 'Favourites';

  @override
  String get starredInThePhoneToo => 'Starred in the phone too';

  @override
  String get sendBlockedContactsToVoicemail =>
      'Send blocked contacts to voicemail';

  @override
  String get updatingThePhonesContacts => 'Updating the phone\'s contacts…';

  @override
  String get waitingToUpdate => 'Waiting to update';

  @override
  String get updateNow => 'Update now';

  @override
  String get theCardIsReadOn =>
      'The card is read on this phone. The picture is not uploaded and is deleted once it has been read.';

  @override
  String get takeAPhotoOfThe => 'Take a photo of the card';

  @override
  String get chooseAPhoto => 'Choose a photo';

  @override
  String get readingTheCard => 'Reading the card…';

  @override
  String get noDetailsCouldBeRead =>
      'No details could be read from that picture. Try again in good light with the card filling the frame.';

  @override
  String get jumpToALetter => 'Jump to a letter';

  @override
  String nContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts',
      one: '1 contact',
    );
    return '$_temp0';
  }

  @override
  String get typeMobile => 'Mobile';

  @override
  String get typeHome => 'Home';

  @override
  String get typeWork => 'Work';

  @override
  String get typeMain => 'Main';

  @override
  String get typeOther => 'Other';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get unnamedContact => 'Unnamed Contact';

  @override
  String get srcSaved => 'Saved';

  @override
  String get srcAccount => 'Account';

  @override
  String get srcSim => 'SIM';

  @override
  String get rpBeforeMerging => 'Before merging duplicates';

  @override
  String get rpDaily => 'Automatic daily restore point';

  @override
  String get rpWeekly => 'Automatic weekly restore point';

  @override
  String get rpBeforeRestoring => 'Before restoring a restore point';

  @override
  String get rpBeforeReplacing => 'Before replacing local contacts';

  @override
  String get rpManual => 'Manual restore point';

  @override
  String get dupSimilar => 'Similar contacts';

  @override
  String get dupPhone => 'Same phone number';

  @override
  String get dupEmail => 'Same email';

  @override
  String get dupName => 'Same display name';

  @override
  String rpBeforeImport(String source) {
    return 'Before import from $source';
  }

  @override
  String cantOpenContacts(String error) {
    return 'Couldn\'t open your contacts on this device. $error';
  }

  @override
  String broughtOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Brought over $count contacts.',
      one: 'Brought over 1 contact.',
    );
    return '$_temp0';
  }

  @override
  String movedToTrash(String name) {
    return '$name moved to the trash';
  }

  @override
  String couldntShare(String error) {
    return 'Couldn\'t share: $error';
  }

  @override
  String qrCodeFor(String name) {
    return 'QR code for $name';
  }

  @override
  String passphraseValue(String value) {
    return 'Passphrase: $value';
  }

  @override
  String expiresAt(String date) {
    return 'Expires: $date';
  }

  @override
  String textNumber(String number) {
    return 'Text $number';
  }

  @override
  String interactionCount(int count) {
    return 'Interaction count: $count';
  }

  @override
  String histName(String value) {
    return 'name: $value';
  }

  @override
  String histPhone(String value) {
    return 'phone: $value';
  }

  @override
  String histEmail(String value) {
    return 'email: $value';
  }

  @override
  String histCompany(String value) {
    return 'company: $value';
  }

  @override
  String get histFavourite => 'favourite';

  @override
  String get histBlocked => 'blocked';

  @override
  String goesBackTo(String name, String date) {
    return '$name goes back to how it was on $date, on every device. The photo stays as it is now.';
  }

  @override
  String failedToSaveContact(String error) {
    return 'Failed to save contact: $error';
  }

  @override
  String whatToDoWith(String name) {
    return 'What to do with $name';
  }

  @override
  String readingName(String name) {
    return 'Reading $name…';
  }

  @override
  String encryptingPhotos(int done, int total) {
    return 'Encrypting photos… $done of $total';
  }

  @override
  String nAdded(int count) {
    return '$count added';
  }

  @override
  String nUpdated(int count) {
    return '$count updated';
  }

  @override
  String nPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String importedSummary(String details) {
    return 'Imported: $details.';
  }

  @override
  String importedFromIphoneSummary(String details) {
    return 'Imported from this iPhone: $details.';
  }

  @override
  String importedFromGoogleSummary(String details) {
    return 'Imported from Google: $details.';
  }

  @override
  String nothingToImportFrom(String name) {
    return 'Nothing to import from $name.';
  }

  @override
  String get nothingToImportFromFile => 'Nothing to import from this file.';

  @override
  String fromSource(String source) {
    return 'From $source';
  }

  @override
  String get matchingContactsGet =>
      'Matching contacts get the missing phones, emails and details added. Nothing you already have is changed or removed, and a restore point is saved first so you can undo the import from Account & Vault.';

  @override
  String photosAddedToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos added too, encrypted on this phone.',
      one: '1 photo added too, encrypted on this phone.',
    );
    return '$_temp0';
  }

  @override
  String downloadPhotosFromGoogle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Download $count photos from Google',
      one: 'Download 1 photo from Google',
    );
    return '$_temp0';
  }

  @override
  String andNMore(int count) {
    return 'and $count more';
  }

  @override
  String importNContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count contacts',
      one: 'Import 1 contact',
    );
    return '$_temp0';
  }

  @override
  String saveName(String name) {
    return 'Save $name';
  }

  @override
  String mergedDuplicatesInto(String name) {
    return 'Merged duplicates into $name';
  }

  @override
  String labelFilter(String label) {
    return 'Label: $label';
  }

  @override
  String thatDidntWork(String error) {
    return 'That didn\'t work: $error';
  }

  @override
  String nMovedToTrash(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts moved to the trash',
      one: '1 contact moved to the trash',
    );
    return '$_temp0';
  }

  @override
  String addedLabelTo(int count, String label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added \"$label\" to $count contacts',
      one: 'Added \"$label\" to 1 contact',
    );
    return '$_temp0';
  }

  @override
  String mergeNIntoOne(int count) {
    return 'Merge $count contacts into one?';
  }

  @override
  String mergeExplained(String names) {
    return '$names\n\nTheir phones, emails and other details are combined. A restore point is saved first, so you can undo this from Settings.';
  }

  @override
  String mergedInto(String name) {
    return 'Merged into $name';
  }

  @override
  String nSelected(int count) {
    return '$count selected';
  }

  @override
  String contactsCount(int count) {
    return 'Contacts ($count)';
  }

  @override
  String birthdaysSoon(int count) {
    return 'Birthdays soon ($count)';
  }

  @override
  String staleContacts(int count) {
    return 'Stale contacts ($count)';
  }

  @override
  String missingPhone(int count) {
    return 'Missing phone ($count)';
  }

  @override
  String addToLabel(String label) {
    return 'Add to $label';
  }

  @override
  String labelNowHas(String label, String contacts) {
    return '$label now has $contacts.';
  }

  @override
  String renamedTo(String name) {
    return 'Renamed to $name.';
  }

  @override
  String deleteTheLabel(String label) {
    return 'Delete the label $label?';
  }

  @override
  String addedContacts(String contacts) {
    return 'Added $contacts.';
  }

  @override
  String tookOutOf(String contacts, String label) {
    return 'Took $contacts out of $label.';
  }

  @override
  String emailN(int count) {
    return 'Email $count';
  }

  @override
  String textN(int count) {
    return 'Text $count';
  }

  @override
  String holdRowToSelect(String contacts) {
    return '$contacts. Hold a row to select several.';
  }

  @override
  String addN(int count) {
    return 'Add $count';
  }

  @override
  String editsReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count edits replaced by a newer one from another device',
      one: '1 edit replaced by a newer one from another device',
    );
    return '$_temp0';
  }

  @override
  String couldntReadThatFile(String error) {
    return 'Couldn\'t read that file: $error';
  }

  @override
  String importedNContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count contacts.',
      one: 'Imported 1 contact.',
    );
    return '$_temp0';
  }

  @override
  String savedAsVcard(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts saved as a vCard file.',
      one: '1 contact saved as a vCard file.',
    );
    return '$_temp0';
  }

  @override
  String importedFromVcard(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count contacts from the vCard.',
      one: 'Imported 1 contact from the vCard.',
    );
    return '$_temp0';
  }

  @override
  String isBackInContacts(String name) {
    return '$name is back in your contacts.';
  }

  @override
  String deletedEverywhereName(String name) {
    return '$name is deleted from every device and can\'t be restored.';
  }

  @override
  String deletedEverywhereN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count contacts are deleted from every device and can\'t be restored.',
      one: '1 contact is deleted from every device and can\'t be restored.',
    );
    return '$_temp0';
  }

  @override
  String deletedNForGood(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $count contacts for good.',
      one: 'Deleted 1 contact for good.',
    );
    return '$_temp0';
  }

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String restorePointExplained(String date, int count) {
    return 'Your contacts go back to how they were on $date ($count contacts), on every device. A restore point of the current state is taken first, so you can undo this.';
  }

  @override
  String restoredN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restored $count contacts.',
      one: 'Restored 1 contact.',
    );
    return '$_temp0';
  }

  @override
  String nOnThisPhone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts on this phone',
      one: '1 contact on this phone',
    );
    return '$_temp0';
  }

  @override
  String cardCouldNotBeRead(String error) {
    return 'The card could not be read: $error';
  }

  @override
  String get accountsOnThisPhone => 'Accounts on this phone';

  @override
  String get neededToReadPhoneAccounts =>
      'Needed to read the contacts already on this phone.';

  @override
  String get noOtherContactsOnThisPhone => 'No other contacts on this phone';

  @override
  String get addAccountOrUseFile =>
      'Add an account in Android Settings, or use an export file below.';

  @override
  String get accountKindGoogle => 'Google';

  @override
  String get accountKindExchange => 'Outlook / Exchange';

  @override
  String get accountKindSamsung => 'Samsung account';

  @override
  String get accountKindPhone => 'Saved on this phone';

  @override
  String get accountKindOther => 'Other account';

  @override
  String get simCard => 'SIM card';

  @override
  String get simCardHelp =>
      'Copies the names and numbers saved on the SIM card. The SIM itself is not changed.';

  @override
  String get importFromSimCard => 'Import from SIM card';

  @override
  String get readingSimCard => 'Reading the SIM card…';

  @override
  String get noContactsOnSim => 'No contacts found on the SIM card.';

  @override
  String get fromAnExportFile => 'From an export file';

  @override
  String get fromAnExportFileHelp =>
      'A vCard (.vcf) or spreadsheet (.csv) file from Google, iCloud, Outlook or any other app.';

  @override
  String get chooseFile => 'Choose file';

  @override
  String get exportHelpGoogleTitle => 'How to export from Google';

  @override
  String get exportHelpGoogle =>
      'On contacts.google.com tap Export, choose vCard or Google CSV, and save the file.';

  @override
  String get exportHelpIcloudTitle => 'How to export from iCloud';

  @override
  String get exportHelpIcloud =>
      'On icloud.com/contacts on a computer, select all contacts (Ctrl+A or ⌘A), click the share button and choose Export vCard.';

  @override
  String get exportHelpOutlookTitle => 'How to export from Outlook';

  @override
  String get exportHelpOutlook =>
      'On outlook.com open People, then Manage contacts, Export contacts, All contacts. In Outlook for Windows use File, Open & Export, Import/Export, Export to a file, Comma Separated Values.';

  @override
  String get exportHelpSpreadsheetTitle => 'From a spreadsheet';

  @override
  String get exportHelpSpreadsheet =>
      'Save it as CSV with a header row such as Name, Phone, Email. Company, Address, Birthday and Notes columns are read too, in English or Hebrew.';

  @override
  String noContactsFoundIn(String source) {
    return 'No contacts found in $source.';
  }

  @override
  String get importAContactsFile => 'Import a contacts file';

  @override
  String get aVcfOrCsvFile =>
      'A .vcf or .csv file from iCloud, Outlook, Google or a spreadsheet';

  @override
  String get insertIntoKeyboard => 'Insert into ZT Keyboard';

  @override
  String get insertPickHint => 'Tap a contact, then what to type.';

  @override
  String get insertNothingToInsert => 'No contacts match.';

  @override
  String get birthdayReminderBody => 'Tap to see their details and say hello.';

  @override
  String get birthdayReminderHiddenBody => 'Unlock ZT Contacts to see who.';

  @override
  String get reminderHiddenBirthdayToday => 'A birthday today';

  @override
  String get reminderHiddenAnniversaryToday => 'An anniversary today';

  @override
  String get reminderHiddenBirthdayTomorrow => 'A birthday tomorrow';

  @override
  String get reminderHiddenAnniversaryTomorrow => 'An anniversary tomorrow';

  @override
  String reminderHiddenBirthdayInDays(int days) {
    return 'A birthday in $days days';
  }

  @override
  String reminderHiddenAnniversaryInDays(int days) {
    return 'An anniversary in $days days';
  }

  @override
  String reminderBirthdayToday(String name) {
    return '$name\'s birthday is today';
  }

  @override
  String reminderBirthdayTodayTurns(String name, int years) {
    return '$name turns $years today';
  }

  @override
  String reminderBirthdayTomorrow(String name) {
    return '$name\'s birthday is tomorrow';
  }

  @override
  String reminderBirthdayTomorrowTurns(String name, int years) {
    return '$name turns $years tomorrow';
  }

  @override
  String reminderBirthdayInDays(String name, int days) {
    return '$name\'s birthday is in $days days';
  }

  @override
  String reminderAnniversaryToday(String name) {
    return '$name\'s anniversary is today';
  }

  @override
  String reminderAnniversaryTomorrow(String name) {
    return '$name\'s anniversary is tomorrow';
  }

  @override
  String reminderAnniversaryInDays(String name, int days) {
    return '$name\'s anniversary is in $days days';
  }

  @override
  String get birthdayRemindersChannel => 'Birthday reminders';

  @override
  String get birthdayRemindersChannelDescription =>
      'Birthdays and anniversaries of your contacts';

  @override
  String get notificationsAreOffForZt =>
      'Notifications are off for ZT Contacts. Turn them on in the phone\'s settings to get reminders.';

  @override
  String get birthdayReminders => 'Birthday reminders';

  @override
  String get birthdayRemindersSubtitle =>
      'A notification on this phone for each birthday';

  @override
  String get remindOnTheDay => 'On the day';

  @override
  String get remindTheDayBefore => 'The day before';

  @override
  String get remindAWeekBefore => 'A week before';

  @override
  String get reminderTime => 'Time';

  @override
  String get remindAnniversariesToo => 'Anniversaries too';

  @override
  String get showNamesInReminders => 'Show names in reminders';

  @override
  String get showNamesInRemindersSubtitle =>
      'Off: the reminder says only \"A birthday today\" until you unlock';

  @override
  String get showNamesOnHomeScreen => 'Show names in the birthdays widget';

  @override
  String get showNamesOnHomeScreenSubtitle =>
      'Off: the widget on the home screen shows only when, not who';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String inDays(int days) {
    return 'In $days days';
  }

  @override
  String get anniversary => 'Anniversary';

  @override
  String turnsYears(int years) {
    return 'Turns $years';
  }

  @override
  String anniversaryYears(int years) {
    return '$years years married';
  }

  @override
  String get birthdaysAndAnniversaries => 'Birthdays';

  @override
  String get noBirthdaysYet =>
      'No birthdays yet. Add one on a contact\'s page and it shows up here.';

  @override
  String get nextThirtyDays => 'Next 30 days';

  @override
  String get laterThisYear => 'Later';

  @override
  String get birthdaysAndReminders => 'Upcoming birthdays and reminders';

  @override
  String get pickAContactToSeeItHere => 'Pick a contact to see it here';

  @override
  String keepInTouchReminder(String name) {
    return 'Time to catch up with $name';
  }

  @override
  String get keepInTouchReminderHidden => 'Time to catch up with someone';

  @override
  String get keepInTouchReminderBody =>
      'You wanted to keep in touch. Call or send a message?';

  @override
  String get everyWeek => 'Every week';

  @override
  String get everyTwoWeeks => 'Every 2 weeks';

  @override
  String get everyMonth => 'Every month';

  @override
  String get everyThreeMonths => 'Every 3 months';

  @override
  String get everySixMonths => 'Every 6 months';

  @override
  String everyNDays(int days) {
    return 'Every $days days';
  }

  @override
  String callMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String callSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get incomingCall => 'Incoming call';

  @override
  String get outgoingCall => 'Outgoing call';

  @override
  String get missedCall => 'Missed call';

  @override
  String get event => 'Event';

  @override
  String get task => 'Task';

  @override
  String keepInTouchWith(String name) {
    return 'Keep in touch with $name';
  }

  @override
  String get keepInTouchOff => 'Off';

  @override
  String get keepInTouch => 'Keep in touch';

  @override
  String get keepInTouchHint => 'Get a nudge when it\'s been too long';

  @override
  String lastTalkedDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last talked $days days ago',
      one: 'Last talked yesterday',
      zero: 'Talked today',
    );
    return '$_temp0';
  }

  @override
  String get noTalksYet => 'No calls yet';

  @override
  String get dueNow => 'Due';

  @override
  String get activity => 'Activity';

  @override
  String activityEmpty(String name) {
    return 'Calls in ZT Phone, events in ZT Calendar and tasks in ZT Tasks with $name show up here. Calls need ZT Phone\'s call history backup.';
  }

  @override
  String seeAllActivity(int count) {
    return 'See all ($count)';
  }

  @override
  String get keepInTouchEmpty =>
      'No one yet. Open a contact and tap Keep in touch to get a nudge when it\'s been too long.';

  @override
  String keepInTouchDue(int count) {
    return 'Keep in touch ($count due)';
  }

  @override
  String get search => 'Search';

  @override
  String get addContact => 'Add contact';

  @override
  String get sharedBooks => 'Shared address books';

  @override
  String sharedBooksTile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shared address books',
      one: '1 shared address book',
      zero: 'Shared address books',
    );
    return '$_temp0';
  }

  @override
  String get sharedBooksHint =>
      'Keep contacts together with family or a team, end-to-end encrypted';

  @override
  String get sharedBooksEmpty =>
      'No shared address books yet. Make one to keep contacts together with family or a team (a babysitter, the plumber, the kids\' friends\' parents), or join one with an invite.';

  @override
  String get newSharedBook => 'New shared address book';

  @override
  String get joinSharedBook => 'Join with an invite';

  @override
  String get bookName => 'Address book name';

  @override
  String get renameBook => 'Rename address book';

  @override
  String get sharedBookE2e =>
      'Only the people here can read these contacts: they are end-to-end encrypted, and the server never sees names or numbers.';

  @override
  String get sharingNeedsInternet =>
      'Sharing needs an internet connection. Try again when you\'re online.';

  @override
  String get waitingToJoin => 'Waiting to join';

  @override
  String get waitingToJoinHint =>
      'An owner of the address book needs to let you in.';

  @override
  String waitingToJoinCode(String code) {
    return 'Tell the owner this code: $code';
  }

  @override
  String sharedBookSummary(int contacts, int people) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts contacts',
      one: '1 contact',
    );
    String _temp1 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$people people',
      one: '1 person',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get sharedBookPeople => 'People';

  @override
  String get copyMyContactsIn => 'Copy from my contacts';

  @override
  String copiedToBook(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts copied',
      one: '1 contact copied',
    );
    return '$_temp0';
  }

  @override
  String copyN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copy $count',
      zero: 'Copy',
    );
    return '$_temp0';
  }

  @override
  String get sharedBookGone => 'You\'re no longer in this address book.';

  @override
  String get sharedContactGone =>
      'This contact was removed from the address book.';

  @override
  String sharedWith(String names) {
    return 'Shared with $names';
  }

  @override
  String get searchThisBook => 'Search this address book';

  @override
  String get sharedBookEmpty =>
      'No contacts here yet. Add one, or copy some from your own contacts.';

  @override
  String get saveToMyContacts => 'Save to my contacts';

  @override
  String get savedToMyContacts => 'Saved to your contacts';

  @override
  String get removeFromBook => 'Remove from address book';

  @override
  String removeFromBookQ(String name) {
    return 'Remove $name?';
  }

  @override
  String removeFromBookBody(String book) {
    return 'This contact goes from \"$book\" for everyone in it.';
  }

  @override
  String inSharedBook(String book) {
    return 'In \"$book\"';
  }

  @override
  String get copy => 'Copy';

  @override
  String get desktopApps => 'Desktop contacts apps';

  @override
  String get desktopAppsSubtitleOff =>
      'Off. Let Thunderbird, Apple Contacts or Evolution read your contacts over Wi-Fi';

  @override
  String get desktopAppsSubtitleOn => 'On while ZT Contacts is unlocked';

  @override
  String get desktopAppsIntro =>
      'Your computer\'s contacts app can show your ZT Contacts, read-only, over your home or office Wi-Fi. The phone serves them itself: nothing goes through a server, and it stops when the app locks.';

  @override
  String get desktopAppsSwitch => 'Share with computers on this Wi-Fi';

  @override
  String get desktopAppsRunning =>
      'On. Computers with the password can read your contacts';

  @override
  String get desktopAppsStarting => 'Starts when ZT Contacts is unlocked';

  @override
  String get desktopAppsOff => 'Off';

  @override
  String get desktopAppsFailed => 'Couldn\'t start';

  @override
  String get desktopAppsServer => 'Server address (CardDAV)';

  @override
  String get desktopAppsNoWifi =>
      'Connect the phone to Wi-Fi to see its address';

  @override
  String get desktopAppsUser => 'User name';

  @override
  String get desktopAppsPassword => 'Password';

  @override
  String get desktopAppsFingerprint => 'Certificate fingerprint (SHA-256)';

  @override
  String get desktopAppsHowTo =>
      'In your contacts app, add a CardDAV account (Thunderbird: New Address Book, Add CardDAV Address Book; Apple Contacts: Add Account, Other Contacts Account, CardDAV, Manual) with this address, user name and password. The app warns that the certificate isn\'t trusted: check that its fingerprint matches the one above, then trust it. The computer and phone must be on the same Wi-Fi, and the computer refreshes while ZT Contacts is open and unlocked.';

  @override
  String get desktopAppsNewPassword => 'Make a new password';

  @override
  String get desktopAppsNewPasswordHint =>
      'Computers using the old one lose access';

  @override
  String get desktopAppsPrivacy =>
      'Only computers on a local network (home or office Wi-Fi) are answered, only with the password, and only to read. Traffic is encrypted with this phone\'s own certificate. A computer keeps the copy it last read, unencrypted, in its contacts app: turn this on only for computers you trust. Blocked contacts, the trash and shared address books are not shared.';

  @override
  String get notADuplicate => 'Not a duplicate';

  @override
  String get removedFromDuplicates => 'Removed from the duplicates list';

  @override
  String get compareContacts => 'Compare contacts';

  @override
  String get tapACardToOpen => 'Tap a card to open that contact.';
}

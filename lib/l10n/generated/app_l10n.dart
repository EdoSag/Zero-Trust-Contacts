import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_l10n_en.dart';
import 'app_l10n_he.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('he'),
  ];

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @bringOverYourContactsFrom.
  ///
  /// In en, this message translates to:
  /// **'Bring over your contacts from before the update'**
  String get bringOverYourContactsFrom;

  /// No description provided for @contactsNowUsesYourZero.
  ///
  /// In en, this message translates to:
  /// **'Contacts now uses your Zero-Trust account. Enter your password once to move your earlier contacts across.'**
  String get contactsNowUsesYourZero;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @bringOver.
  ///
  /// In en, this message translates to:
  /// **'Bring over'**
  String get bringOver;

  /// No description provided for @thatPasswordDoesntOpenYour.
  ///
  /// In en, this message translates to:
  /// **'That password doesn\'t open your earlier contacts. If you changed it since, use the one from before.'**
  String get thatPasswordDoesntOpenYour;

  /// No description provided for @couldntBringThemOverCheck.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t bring them over. Check your connection and try again.'**
  String get couldntBringThemOverCheck;

  /// No description provided for @earlierContacts.
  ///
  /// In en, this message translates to:
  /// **'Earlier contacts'**
  String get earlierContacts;

  /// No description provided for @enterThePasswordYouUsed.
  ///
  /// In en, this message translates to:
  /// **'Enter the password you used in Contacts before this update. It\'s only needed once; nothing is sent to the server.'**
  String get enterThePasswordYouUsed;

  /// No description provided for @passwordFromBefore.
  ///
  /// In en, this message translates to:
  /// **'Password from before'**
  String get passwordFromBefore;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @changesUndoneOnEveryDevice.
  ///
  /// In en, this message translates to:
  /// **'Changes undone on every device.'**
  String get changesUndoneOnEveryDevice;

  /// No description provided for @blockContact.
  ///
  /// In en, this message translates to:
  /// **'Block contact'**
  String get blockContact;

  /// No description provided for @thisContactWillBeMarked.
  ///
  /// In en, this message translates to:
  /// **'This contact will be marked as blocked.'**
  String get thisContactWillBeMarked;

  /// No description provided for @reasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get reasonOptional;

  /// No description provided for @eGSpamUnwantedContact.
  ///
  /// In en, this message translates to:
  /// **'e.g. Spam, unwanted contact…'**
  String get eGSpamUnwantedContact;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @unblockContact.
  ///
  /// In en, this message translates to:
  /// **'Unblock contact'**
  String get unblockContact;

  /// No description provided for @thisContactWillBeUnblocked.
  ///
  /// In en, this message translates to:
  /// **'This contact will be unblocked.'**
  String get thisContactWillBeUnblocked;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @whatsappIsntInstalledOrDoesnt.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp isn\'t installed, or doesn\'t know this number.'**
  String get whatsappIsntInstalledOrDoesnt;

  /// No description provided for @signalIsntInstalled.
  ///
  /// In en, this message translates to:
  /// **'Signal isn\'t installed.'**
  String get signalIsntInstalled;

  /// No description provided for @noAppOnThisPhone.
  ///
  /// In en, this message translates to:
  /// **'No app on this phone can open that.'**
  String get noAppOnThisPhone;

  /// No description provided for @scanWithAnotherPhonesCamera.
  ///
  /// In en, this message translates to:
  /// **'Scan with another phone\'s camera to add this contact. Anyone who can see the code can read it.'**
  String get scanWithAnotherPhonesCamera;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @secureSharePackage.
  ///
  /// In en, this message translates to:
  /// **'Secure share package'**
  String get secureSharePackage;

  /// No description provided for @copyBothPackageAndPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Copy both package and passphrase to share securely.'**
  String get copyBothPackageAndPassphrase;

  /// No description provided for @passphraseCopied.
  ///
  /// In en, this message translates to:
  /// **'Passphrase copied'**
  String get passphraseCopied;

  /// No description provided for @copyPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Copy passphrase'**
  String get copyPassphrase;

  /// No description provided for @packageCopied.
  ///
  /// In en, this message translates to:
  /// **'Package copied'**
  String get packageCopied;

  /// No description provided for @copyPackage.
  ///
  /// In en, this message translates to:
  /// **'Copy package'**
  String get copyPackage;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @birthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get birthday;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @text.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get text;

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareAsVcard.
  ///
  /// In en, this message translates to:
  /// **'Share as vCard'**
  String get shareAsVcard;

  /// No description provided for @showQrCode.
  ///
  /// In en, this message translates to:
  /// **'Show QR code'**
  String get showQrCode;

  /// No description provided for @encryptedShare.
  ///
  /// In en, this message translates to:
  /// **'Encrypted share'**
  String get encryptedShare;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @saveToTheVault.
  ///
  /// In en, this message translates to:
  /// **'Save to the vault'**
  String get saveToTheVault;

  /// No description provided for @undoChanges.
  ///
  /// In en, this message translates to:
  /// **'Undo changes'**
  String get undoChanges;

  /// No description provided for @moveToTrash.
  ///
  /// In en, this message translates to:
  /// **'Move to trash'**
  String get moveToTrash;

  /// No description provided for @ringtoneAndVibration.
  ///
  /// In en, this message translates to:
  /// **'Ringtone and vibration'**
  String get ringtoneAndVibration;

  /// No description provided for @couldNotOpenZtPhone.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open ZT Phone.'**
  String get couldNotOpenZtPhone;

  /// No description provided for @messageSecurely.
  ///
  /// In en, this message translates to:
  /// **'Message securely'**
  String get messageSecurely;

  /// No description provided for @messageSecurelyNumber.
  ///
  /// In en, this message translates to:
  /// **'Message {number} securely in ZT Messages'**
  String messageSecurelyNumber(String number);

  /// No description provided for @couldNotOpenZtMessages.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open ZT Messages.'**
  String get couldNotOpenZtMessages;

  /// No description provided for @blocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blocked;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @noPhone.
  ///
  /// In en, this message translates to:
  /// **'no phone'**
  String get noPhone;

  /// No description provided for @noEmail.
  ///
  /// In en, this message translates to:
  /// **'no email'**
  String get noEmail;

  /// No description provided for @noCompany.
  ///
  /// In en, this message translates to:
  /// **'no company'**
  String get noCompany;

  /// No description provided for @otherAddress.
  ///
  /// In en, this message translates to:
  /// **'other address'**
  String get otherAddress;

  /// No description provided for @otherLabels.
  ///
  /// In en, this message translates to:
  /// **'other labels'**
  String get otherLabels;

  /// No description provided for @otherNotes.
  ///
  /// In en, this message translates to:
  /// **'other notes'**
  String get otherNotes;

  /// No description provided for @otherBirthday.
  ///
  /// In en, this message translates to:
  /// **'other birthday'**
  String get otherBirthday;

  /// No description provided for @notAFavourite.
  ///
  /// In en, this message translates to:
  /// **'not a favourite'**
  String get notAFavourite;

  /// No description provided for @notBlocked.
  ///
  /// In en, this message translates to:
  /// **'not blocked'**
  String get notBlocked;

  /// No description provided for @smallDifferences.
  ///
  /// In en, this message translates to:
  /// **'Small differences'**
  String get smallDifferences;

  /// No description provided for @goBackToThisVersion.
  ///
  /// In en, this message translates to:
  /// **'Go back to this version?'**
  String get goBackToThisVersion;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @noEarlierVersionsOfThis.
  ///
  /// In en, this message translates to:
  /// **'No earlier versions of this contact on this phone yet.\nVersions come from the daily, weekly and before-import restore points.'**
  String get noEarlierVersionsOfThis;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @takeAPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takeAPhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @addAtLeastOneContact.
  ///
  /// In en, this message translates to:
  /// **'Add at least one contact detail to save.'**
  String get addAtLeastOneContact;

  /// No description provided for @youMayAlreadyHaveThis.
  ///
  /// In en, this message translates to:
  /// **'You may already have this contact'**
  String get youMayAlreadyHaveThis;

  /// No description provided for @youMayAlreadyHaveThese.
  ///
  /// In en, this message translates to:
  /// **'You may already have these contacts'**
  String get youMayAlreadyHaveThese;

  /// No description provided for @addTheNewDetailsTo.
  ///
  /// In en, this message translates to:
  /// **'Add the new details to this contact'**
  String get addTheNewDetailsTo;

  /// No description provided for @openThisContactInstead.
  ///
  /// In en, this message translates to:
  /// **'Open this contact instead'**
  String get openThisContactInstead;

  /// No description provided for @tapAContactToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap a contact to add the new details to it, or save a separate contact anyway.'**
  String get tapAContactToAdd;

  /// No description provided for @saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnyway;

  /// No description provided for @selectBirthday.
  ///
  /// In en, this message translates to:
  /// **'Select birthday'**
  String get selectBirthday;

  /// No description provided for @noLabel.
  ///
  /// In en, this message translates to:
  /// **'No label'**
  String get noLabel;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @editContact.
  ///
  /// In en, this message translates to:
  /// **'Edit contact'**
  String get editContact;

  /// No description provided for @newContact.
  ///
  /// In en, this message translates to:
  /// **'New contact'**
  String get newContact;

  /// No description provided for @removeFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFromFavorites;

  /// No description provided for @addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addToFavorites;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastName;

  /// No description provided for @addPhone.
  ///
  /// In en, this message translates to:
  /// **'Add phone'**
  String get addPhone;

  /// No description provided for @withCountryCodeLike972.
  ///
  /// In en, this message translates to:
  /// **'With country code, like +972 50 123 4567'**
  String get withCountryCodeLike972;

  /// No description provided for @addEmail.
  ///
  /// In en, this message translates to:
  /// **'Add email'**
  String get addEmail;

  /// No description provided for @addAddress.
  ///
  /// In en, this message translates to:
  /// **'Add address'**
  String get addAddress;

  /// No description provided for @streetCityCountry.
  ///
  /// In en, this message translates to:
  /// **'Street, city, country'**
  String get streetCityCountry;

  /// No description provided for @addBirthday.
  ///
  /// In en, this message translates to:
  /// **'Add birthday'**
  String get addBirthday;

  /// No description provided for @label.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get label;

  /// No description provided for @addLabel.
  ///
  /// In en, this message translates to:
  /// **'Add label'**
  String get addLabel;

  /// No description provided for @familyWorkGym.
  ///
  /// In en, this message translates to:
  /// **'Family, Work, Gym…'**
  String get familyWorkGym;

  /// No description provided for @websiteOrOther.
  ///
  /// In en, this message translates to:
  /// **'Website or other'**
  String get websiteOrOther;

  /// No description provided for @addWebsiteOrOtherDetail.
  ///
  /// In en, this message translates to:
  /// **'Add website or other detail'**
  String get addWebsiteOrOtherDetail;

  /// No description provided for @readingThisIphonesContacts.
  ///
  /// In en, this message translates to:
  /// **'Reading this iPhone\'s contacts…'**
  String get readingThisIphonesContacts;

  /// No description provided for @iphoneContacts.
  ///
  /// In en, this message translates to:
  /// **'iPhone contacts'**
  String get iphoneContacts;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get reading;

  /// No description provided for @thatFileIsNotA.
  ///
  /// In en, this message translates to:
  /// **'That file has no contacts ZT Contacts can read. Use a vCard (.vcf) or CSV export.'**
  String get thatFileIsNotA;

  /// No description provided for @encryptingAndSaving.
  ///
  /// In en, this message translates to:
  /// **'Encrypting and saving…'**
  String get encryptingAndSaving;

  /// No description provided for @everythingWasAlreadyInYour.
  ///
  /// In en, this message translates to:
  /// **'Everything was already in your vault.'**
  String get everythingWasAlreadyInYour;

  /// No description provided for @importContacts.
  ///
  /// In en, this message translates to:
  /// **'Import contacts'**
  String get importContacts;

  /// No description provided for @allowAccessToContacts.
  ///
  /// In en, this message translates to:
  /// **'Allow access to contacts'**
  String get allowAccessToContacts;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @contactsOnThisIphone.
  ///
  /// In en, this message translates to:
  /// **'Contacts on this iPhone'**
  String get contactsOnThisIphone;

  /// No description provided for @ztContactsIsNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'ZT Contacts is not allowed to read your contacts. Turn it on in the iPhone Settings app under Privacy & Security, Contacts, then try again.'**
  String get ztContactsIsNotAllowed;

  /// No description provided for @copiesEverythingTheIphoneContacts.
  ///
  /// In en, this message translates to:
  /// **'Copies everything the iPhone Contacts app shows (iCloud and other accounts) into your vault. You see what will change before anything is saved, and people you already have are merged, not doubled.'**
  String get copiesEverythingTheIphoneContacts;

  /// No description provided for @importFromThisIphone.
  ///
  /// In en, this message translates to:
  /// **'Import from this iPhone'**
  String get importFromThisIphone;

  /// No description provided for @readyToImport.
  ///
  /// In en, this message translates to:
  /// **'Ready to import'**
  String get readyToImport;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newLabel;

  /// No description provided for @updated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get updated;

  /// No description provided for @alreadyHere.
  ///
  /// In en, this message translates to:
  /// **'Already here'**
  String get alreadyHere;

  /// No description provided for @everythingInThisSourceIs.
  ///
  /// In en, this message translates to:
  /// **'Everything in this source is already in your vault.'**
  String get everythingInThisSourceIs;

  /// No description provided for @thisExportLinksToPhotos.
  ///
  /// In en, this message translates to:
  /// **'This export links to photos instead of including them. Downloading connects to Google\'s photo server, which sees this phone\'s address. Photos are then encrypted like everything else.'**
  String get thisExportLinksToPhotos;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @nothingToImport.
  ///
  /// In en, this message translates to:
  /// **'Nothing to import'**
  String get nothingToImport;

  /// No description provided for @importPhotos.
  ///
  /// In en, this message translates to:
  /// **'Import photos'**
  String get importPhotos;

  /// No description provided for @noGoogleSignInNeeded.
  ///
  /// In en, this message translates to:
  /// **'No sign-in to Google, Apple or Microsoft needed. Your contacts are read on this device and encrypted before they are saved or synced.'**
  String get noGoogleSignInNeeded;

  /// No description provided for @createANewContact.
  ///
  /// In en, this message translates to:
  /// **'Create a new contact'**
  String get createANewContact;

  /// No description provided for @addToAContactI.
  ///
  /// In en, this message translates to:
  /// **'Add to a contact I already have'**
  String get addToAContactI;

  /// No description provided for @searchYourContacts.
  ///
  /// In en, this message translates to:
  /// **'Search your contacts'**
  String get searchYourContacts;

  /// No description provided for @searchNamePhoneEmailNotes.
  ///
  /// In en, this message translates to:
  /// **'Search name, phone, email, notes'**
  String get searchNamePhoneEmailNotes;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @firstNameAToZ.
  ///
  /// In en, this message translates to:
  /// **'First name, A to Z'**
  String get firstNameAToZ;

  /// No description provided for @lastNameAToZ.
  ///
  /// In en, this message translates to:
  /// **'Last name, A to Z'**
  String get lastNameAToZ;

  /// No description provided for @recentlyChanged.
  ///
  /// In en, this message translates to:
  /// **'Recently changed'**
  String get recentlyChanged;

  /// No description provided for @bySource.
  ///
  /// In en, this message translates to:
  /// **'By source'**
  String get bySource;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @addALabel.
  ///
  /// In en, this message translates to:
  /// **'Add a label'**
  String get addALabel;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @cancelSelection.
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get cancelSelection;

  /// No description provided for @selectNone.
  ///
  /// In en, this message translates to:
  /// **'Select none'**
  String get selectNone;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @bringYourIphoneContacts.
  ///
  /// In en, this message translates to:
  /// **'Bring your iPhone contacts'**
  String get bringYourIphoneContacts;

  /// No description provided for @bringYourGoogleContacts.
  ///
  /// In en, this message translates to:
  /// **'Bring your Google contacts'**
  String get bringYourGoogleContacts;

  /// No description provided for @importThemIntoYourEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Import them into your encrypted vault in a few taps.'**
  String get importThemIntoYourEncrypted;

  /// No description provided for @importLabel.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importLabel;

  /// No description provided for @contactsPermissionDeniedShowingVault.
  ///
  /// In en, this message translates to:
  /// **'Contacts permission denied. Showing vault-only contacts.'**
  String get contactsPermissionDeniedShowingVault;

  /// No description provided for @noContactsMatchTheCurrent.
  ///
  /// In en, this message translates to:
  /// **'No contacts match the current filters.'**
  String get noContactsMatchTheCurrent;

  /// No description provided for @pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinned;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @frequent.
  ///
  /// In en, this message translates to:
  /// **'Frequent'**
  String get frequent;

  /// No description provided for @noHighlightsYetStarPin.
  ///
  /// In en, this message translates to:
  /// **'No highlights yet. Star/pin contacts to see them here.'**
  String get noHighlightsYetStarPin;

  /// No description provided for @trash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trash;

  /// No description provided for @deletedContactsKeptFor30.
  ///
  /// In en, this message translates to:
  /// **'Deleted contacts, kept for 30 days'**
  String get deletedContactsKeptFor30;

  /// No description provided for @scanAContactQrCode.
  ///
  /// In en, this message translates to:
  /// **'Scan a contact QR code'**
  String get scanAContactQrCode;

  /// No description provided for @addAContactSomeoneShows.
  ///
  /// In en, this message translates to:
  /// **'Add a contact someone shows you'**
  String get addAContactSomeoneShows;

  /// No description provided for @scanABusinessCard.
  ///
  /// In en, this message translates to:
  /// **'Scan a business card'**
  String get scanABusinessCard;

  /// No description provided for @readOnThisPhoneThe.
  ///
  /// In en, this message translates to:
  /// **'Read on this phone, the picture is never uploaded'**
  String get readOnThisPhoneThe;

  /// No description provided for @labels.
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get labels;

  /// No description provided for @manageLabels.
  ///
  /// In en, this message translates to:
  /// **'Manage labels'**
  String get manageLabels;

  /// No description provided for @noLabelsYet.
  ///
  /// In en, this message translates to:
  /// **'No labels yet'**
  String get noLabelsYet;

  /// No description provided for @smartGroups.
  ///
  /// In en, this message translates to:
  /// **'Smart groups'**
  String get smartGroups;

  /// No description provided for @duplicateCleanup.
  ///
  /// In en, this message translates to:
  /// **'Duplicate cleanup'**
  String get duplicateCleanup;

  /// No description provided for @noDuplicatesDetected.
  ///
  /// In en, this message translates to:
  /// **'No duplicates detected'**
  String get noDuplicatesDetected;

  /// No description provided for @contacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get contacts;

  /// No description provided for @highlights.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get highlights;

  /// No description provided for @organize.
  ///
  /// In en, this message translates to:
  /// **'Organize'**
  String get organize;

  /// No description provided for @labelName.
  ///
  /// In en, this message translates to:
  /// **'Label name'**
  String get labelName;

  /// No description provided for @addAContactFirstThen.
  ///
  /// In en, this message translates to:
  /// **'Add a contact first, then you can put it in a label.'**
  String get addAContactFirstThen;

  /// No description provided for @newLabelX.
  ///
  /// In en, this message translates to:
  /// **'New label'**
  String get newLabelX;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @noLabelsYetMakeOne.
  ///
  /// In en, this message translates to:
  /// **'No labels yet. Make one for family, a team or a class, then email or text everyone in it at once.'**
  String get noLabelsYetMakeOne;

  /// No description provided for @renameLabel.
  ///
  /// In en, this message translates to:
  /// **'Rename label'**
  String get renameLabel;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @theContactsStayOnlyThe.
  ///
  /// In en, this message translates to:
  /// **'The contacts stay. Only the label is taken off them.'**
  String get theContactsStayOnlyThe;

  /// No description provided for @deleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete label'**
  String get deleteLabel;

  /// No description provided for @everyContactAlreadyHasThis.
  ///
  /// In en, this message translates to:
  /// **'Every contact already has this label.'**
  String get everyContactAlreadyHasThis;

  /// No description provided for @nobodyHereHasAnEmail.
  ///
  /// In en, this message translates to:
  /// **'Nobody here has an email address.'**
  String get nobodyHereHasAnEmail;

  /// No description provided for @noMailAppCouldBe.
  ///
  /// In en, this message translates to:
  /// **'No mail app could be opened.'**
  String get noMailAppCouldBe;

  /// No description provided for @nobodyHereHasAPhone.
  ///
  /// In en, this message translates to:
  /// **'Nobody here has a phone number.'**
  String get nobodyHereHasAPhone;

  /// No description provided for @noMessagesAppCouldBe.
  ///
  /// In en, this message translates to:
  /// **'No messages app could be opened.'**
  String get noMessagesAppCouldBe;

  /// No description provided for @clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get clearSelection;

  /// No description provided for @removeFromLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove from label'**
  String get removeFromLabel;

  /// No description provided for @addContacts.
  ///
  /// In en, this message translates to:
  /// **'Add contacts'**
  String get addContacts;

  /// No description provided for @emailAll.
  ///
  /// In en, this message translates to:
  /// **'Email all'**
  String get emailAll;

  /// No description provided for @textAll.
  ///
  /// In en, this message translates to:
  /// **'Text all'**
  String get textAll;

  /// No description provided for @nobodyHasThisLabelAny.
  ///
  /// In en, this message translates to:
  /// **'Nobody has this label any more.'**
  String get nobodyHasThisLabelAny;

  /// No description provided for @searchContacts.
  ///
  /// In en, this message translates to:
  /// **'Search contacts'**
  String get searchContacts;

  /// No description provided for @syncConflicts.
  ///
  /// In en, this message translates to:
  /// **'Sync conflicts'**
  String get syncConflicts;

  /// No description provided for @noConflictsWhenTheSame.
  ///
  /// In en, this message translates to:
  /// **'No conflicts. When the same contact is edited on two devices, the newer edit is kept and yours shows up here.'**
  String get noConflictsWhenTheSame;

  /// No description provided for @deletedOnAnotherDeviceAfter.
  ///
  /// In en, this message translates to:
  /// **'Deleted on another device after you edited it.'**
  String get deletedOnAnotherDeviceAfter;

  /// No description provided for @editedOnAnotherDeviceAfter.
  ///
  /// In en, this message translates to:
  /// **'Edited on another device after your edit.'**
  String get editedOnAnotherDeviceAfter;

  /// No description provided for @keepDeleted.
  ///
  /// In en, this message translates to:
  /// **'Keep deleted'**
  String get keepDeleted;

  /// No description provided for @keepTheNewerOne.
  ///
  /// In en, this message translates to:
  /// **'Keep the newer one'**
  String get keepTheNewerOne;

  /// No description provided for @useMine.
  ///
  /// In en, this message translates to:
  /// **'Use mine'**
  String get useMine;

  /// No description provided for @combine.
  ///
  /// In en, this message translates to:
  /// **'Combine'**
  String get combine;

  /// No description provided for @qrCode.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get qrCode;

  /// No description provided for @thatCodeIsNotA.
  ///
  /// In en, this message translates to:
  /// **'That code is not a contact.'**
  String get thatCodeIsNotA;

  /// No description provided for @allowTheCameraForZt.
  ///
  /// In en, this message translates to:
  /// **'Allow the camera for ZT Contacts in the phone\'s settings to scan a code.'**
  String get allowTheCameraForZt;

  /// No description provided for @pointTheCameraAtA.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a contact QR code. It is read on this phone only.'**
  String get pointTheCameraAtA;

  /// No description provided for @bringOverContactsFromBefore.
  ///
  /// In en, this message translates to:
  /// **'Bring over contacts from before the update'**
  String get bringOverContactsFromBefore;

  /// No description provided for @needsYourPasswordFromBefore.
  ///
  /// In en, this message translates to:
  /// **'Needs your password from before, once'**
  String get needsYourPasswordFromBefore;

  /// No description provided for @showInPhoneAndMessages.
  ///
  /// In en, this message translates to:
  /// **'Show in Phone and Messages'**
  String get showInPhoneAndMessages;

  /// No description provided for @onCallerIdAndThe.
  ///
  /// In en, this message translates to:
  /// **'On: caller ID and the dialer show your contacts'**
  String get onCallerIdAndThe;

  /// No description provided for @offCallsFromContactsShow.
  ///
  /// In en, this message translates to:
  /// **'Off: calls from contacts show only the number'**
  String get offCallsFromContactsShow;

  /// No description provided for @fromThisIphoneOrA.
  ///
  /// In en, this message translates to:
  /// **'From this iPhone, or an export file'**
  String get fromThisIphoneOrA;

  /// No description provided for @accountsOnThisPhoneOr.
  ///
  /// In en, this message translates to:
  /// **'Phone accounts, SIM card, or an export file'**
  String get accountsOnThisPhoneOr;

  /// No description provided for @restorePoints.
  ///
  /// In en, this message translates to:
  /// **'Restore points'**
  String get restorePoints;

  /// No description provided for @undoAnImportMergeOr.
  ///
  /// In en, this message translates to:
  /// **'Undo an import, merge or restore'**
  String get undoAnImportMergeOr;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @activityOnThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Activity on this device'**
  String get activityOnThisDevice;

  /// No description provided for @saveAnEncryptedBackup.
  ///
  /// In en, this message translates to:
  /// **'Save an encrypted backup'**
  String get saveAnEncryptedBackup;

  /// No description provided for @aFileSealedWithA.
  ///
  /// In en, this message translates to:
  /// **'A file sealed with a passphrase you choose'**
  String get aFileSealedWithA;

  /// No description provided for @copyToTheClipboardInstead.
  ///
  /// In en, this message translates to:
  /// **'Copy to the clipboard instead'**
  String get copyToTheClipboardInstead;

  /// No description provided for @restoreAnEncryptedBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore an encrypted backup'**
  String get restoreAnEncryptedBackup;

  /// No description provided for @fromABackupFile.
  ///
  /// In en, this message translates to:
  /// **'From a backup file'**
  String get fromABackupFile;

  /// No description provided for @pasteTheBackupTextInstead.
  ///
  /// In en, this message translates to:
  /// **'Paste the backup text instead'**
  String get pasteTheBackupTextInstead;

  /// No description provided for @exportContactsAsAVcard.
  ///
  /// In en, this message translates to:
  /// **'Export contacts as a vCard file'**
  String get exportContactsAsAVcard;

  /// No description provided for @notEncryptedWorksWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Not encrypted. Works with Google, Apple and other apps'**
  String get notEncryptedWorksWithGoogle;

  /// No description provided for @pasteVcardTextInstead.
  ///
  /// In en, this message translates to:
  /// **'Paste vCard text instead'**
  String get pasteVcardTextInstead;

  /// No description provided for @exportEncryptedBackup.
  ///
  /// In en, this message translates to:
  /// **'Export encrypted backup'**
  String get exportEncryptedBackup;

  /// No description provided for @passphrase8Characters.
  ///
  /// In en, this message translates to:
  /// **'Passphrase (8+ characters)'**
  String get passphrase8Characters;

  /// No description provided for @thePassphraseNeedsAtLeast.
  ///
  /// In en, this message translates to:
  /// **'The passphrase needs at least 8 characters.'**
  String get thePassphraseNeedsAtLeast;

  /// No description provided for @encryptedBackupCopiedToThe.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup copied to the clipboard.'**
  String get encryptedBackupCopiedToThe;

  /// No description provided for @encryptedBackupSaved.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup saved.'**
  String get encryptedBackupSaved;

  /// No description provided for @nothingWasSaved.
  ///
  /// In en, this message translates to:
  /// **'Nothing was saved.'**
  String get nothingWasSaved;

  /// No description provided for @restoreEncryptedBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore encrypted backup'**
  String get restoreEncryptedBackup;

  /// No description provided for @backupText.
  ///
  /// In en, this message translates to:
  /// **'Backup text'**
  String get backupText;

  /// No description provided for @passphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get passphrase;

  /// No description provided for @theBackupAndItsPassphrase.
  ///
  /// In en, this message translates to:
  /// **'The backup and its passphrase are both needed.'**
  String get theBackupAndItsPassphrase;

  /// No description provided for @thereAreNoContactsTo.
  ///
  /// In en, this message translates to:
  /// **'There are no contacts to export yet.'**
  String get thereAreNoContactsTo;

  /// No description provided for @vcardCopiedToTheClipboard.
  ///
  /// In en, this message translates to:
  /// **'vCard copied to the clipboard.'**
  String get vcardCopiedToTheClipboard;

  /// No description provided for @importVcard.
  ///
  /// In en, this message translates to:
  /// **'Import vCard'**
  String get importVcard;

  /// No description provided for @pasteVcardText.
  ///
  /// In en, this message translates to:
  /// **'Paste vCard text'**
  String get pasteVcardText;

  /// No description provided for @deleteForGood.
  ///
  /// In en, this message translates to:
  /// **'Delete for good?'**
  String get deleteForGood;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deletedForGood.
  ///
  /// In en, this message translates to:
  /// **'Deleted for good.'**
  String get deletedForGood;

  /// No description provided for @emptyTheTrash.
  ///
  /// In en, this message translates to:
  /// **'Empty the trash?'**
  String get emptyTheTrash;

  /// No description provided for @emptyTrash.
  ///
  /// In en, this message translates to:
  /// **'Empty trash'**
  String get emptyTrash;

  /// No description provided for @theTrashIsEmptyDeleted.
  ///
  /// In en, this message translates to:
  /// **'The trash is empty.\nDeleted contacts stay here for 30 days.'**
  String get theTrashIsEmptyDeleted;

  /// No description provided for @contactsInTheTrashAre.
  ///
  /// In en, this message translates to:
  /// **'Contacts in the trash are deleted for good after 30 days.'**
  String get contactsInTheTrashAre;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @deleteForGoodX.
  ///
  /// In en, this message translates to:
  /// **'Delete for good'**
  String get deleteForGoodX;

  /// No description provided for @deletedForGoodToday.
  ///
  /// In en, this message translates to:
  /// **'Deleted for good today'**
  String get deletedForGoodToday;

  /// No description provided for @restoreThisPoint.
  ///
  /// In en, this message translates to:
  /// **'Restore this point?'**
  String get restoreThisPoint;

  /// No description provided for @restorePointSaved.
  ///
  /// In en, this message translates to:
  /// **'Restore point saved.'**
  String get restorePointSaved;

  /// No description provided for @saveNow.
  ///
  /// In en, this message translates to:
  /// **'Save now'**
  String get saveNow;

  /// No description provided for @noRestorePointsYet.
  ///
  /// In en, this message translates to:
  /// **'No restore points yet.'**
  String get noRestorePointsYet;

  /// No description provided for @noActivityYet.
  ///
  /// In en, this message translates to:
  /// **'No activity yet.'**
  String get noActivityYet;

  /// No description provided for @contactsPermissionIsNeededTo.
  ///
  /// In en, this message translates to:
  /// **'Contacts permission is needed to show contacts in the Phone and Messages apps.'**
  String get contactsPermissionIsNeededTo;

  /// No description provided for @removeFromThePhone.
  ///
  /// In en, this message translates to:
  /// **'Remove from the phone?'**
  String get removeFromThePhone;

  /// No description provided for @theCopiesInThePhones.
  ///
  /// In en, this message translates to:
  /// **'The copies in the phone\'s contacts are removed. Your contacts stay in the vault. Calls will show numbers instead of names.'**
  String get theCopiesInThePhones;

  /// No description provided for @phoneAndMessages.
  ///
  /// In en, this message translates to:
  /// **'Phone and Messages'**
  String get phoneAndMessages;

  /// No description provided for @showContactsInPhoneAnd.
  ///
  /// In en, this message translates to:
  /// **'Show contacts in Phone and Messages'**
  String get showContactsInPhoneAnd;

  /// No description provided for @callerIdTheDialerAnd.
  ///
  /// In en, this message translates to:
  /// **'Caller ID, the dialer and messaging apps see names'**
  String get callerIdTheDialerAnd;

  /// No description provided for @thisPutsAnUnencryptedCopy.
  ///
  /// In en, this message translates to:
  /// **'This puts an unencrypted copy of the details you pick below in the phone\'s own contacts, under a \"ZT Contacts\" account. Any app you allow to read contacts can see that copy. Your vault stays encrypted and is still where you edit contacts; the copy updates while the app is unlocked and is removed when you turn this off or sign out.'**
  String get thisPutsAnUnencryptedCopy;

  /// No description provided for @whatLeavesTheVault.
  ///
  /// In en, this message translates to:
  /// **'What leaves the vault'**
  String get whatLeavesTheVault;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @alwaysSoCallsShowWho.
  ///
  /// In en, this message translates to:
  /// **'Always, so calls show who it is'**
  String get alwaysSoCallsShowWho;

  /// No description provided for @phoneNumbers.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers'**
  String get phoneNumbers;

  /// No description provided for @neededForCallerId.
  ///
  /// In en, this message translates to:
  /// **'Needed for caller ID'**
  String get neededForCallerId;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @emailAddresses.
  ///
  /// In en, this message translates to:
  /// **'Email addresses'**
  String get emailAddresses;

  /// No description provided for @addresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get addresses;

  /// No description provided for @birthdays.
  ///
  /// In en, this message translates to:
  /// **'Birthdays'**
  String get birthdays;

  /// No description provided for @favourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get favourites;

  /// No description provided for @starredInThePhoneToo.
  ///
  /// In en, this message translates to:
  /// **'Starred in the phone too'**
  String get starredInThePhoneToo;

  /// No description provided for @sendBlockedContactsToVoicemail.
  ///
  /// In en, this message translates to:
  /// **'Send blocked contacts to voicemail'**
  String get sendBlockedContactsToVoicemail;

  /// No description provided for @updatingThePhonesContacts.
  ///
  /// In en, this message translates to:
  /// **'Updating the phone\'s contacts…'**
  String get updatingThePhonesContacts;

  /// No description provided for @waitingToUpdate.
  ///
  /// In en, this message translates to:
  /// **'Waiting to update'**
  String get waitingToUpdate;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @theCardIsReadOn.
  ///
  /// In en, this message translates to:
  /// **'The card is read on this phone. The picture is not uploaded and is deleted once it has been read.'**
  String get theCardIsReadOn;

  /// No description provided for @takeAPhotoOfThe.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the card'**
  String get takeAPhotoOfThe;

  /// No description provided for @chooseAPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get chooseAPhoto;

  /// No description provided for @readingTheCard.
  ///
  /// In en, this message translates to:
  /// **'Reading the card…'**
  String get readingTheCard;

  /// No description provided for @noDetailsCouldBeRead.
  ///
  /// In en, this message translates to:
  /// **'No details could be read from that picture. Try again in good light with the card filling the frame.'**
  String get noDetailsCouldBeRead;

  /// No description provided for @jumpToALetter.
  ///
  /// In en, this message translates to:
  /// **'Jump to a letter'**
  String get jumpToALetter;

  /// No description provided for @nContacts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 contact} other{{count} contacts}}'**
  String nContacts(int count);

  /// No description provided for @typeMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get typeMobile;

  /// No description provided for @typeHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get typeHome;

  /// No description provided for @typeWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get typeWork;

  /// No description provided for @typeMain.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get typeMain;

  /// No description provided for @typeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get typeOther;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @unnamedContact.
  ///
  /// In en, this message translates to:
  /// **'Unnamed Contact'**
  String get unnamedContact;

  /// No description provided for @srcSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get srcSaved;

  /// No description provided for @srcAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get srcAccount;

  /// No description provided for @srcSim.
  ///
  /// In en, this message translates to:
  /// **'SIM'**
  String get srcSim;

  /// No description provided for @rpBeforeMerging.
  ///
  /// In en, this message translates to:
  /// **'Before merging duplicates'**
  String get rpBeforeMerging;

  /// No description provided for @rpDaily.
  ///
  /// In en, this message translates to:
  /// **'Automatic daily restore point'**
  String get rpDaily;

  /// No description provided for @rpWeekly.
  ///
  /// In en, this message translates to:
  /// **'Automatic weekly restore point'**
  String get rpWeekly;

  /// No description provided for @rpBeforeRestoring.
  ///
  /// In en, this message translates to:
  /// **'Before restoring a restore point'**
  String get rpBeforeRestoring;

  /// No description provided for @rpBeforeReplacing.
  ///
  /// In en, this message translates to:
  /// **'Before replacing local contacts'**
  String get rpBeforeReplacing;

  /// No description provided for @rpManual.
  ///
  /// In en, this message translates to:
  /// **'Manual restore point'**
  String get rpManual;

  /// No description provided for @dupSimilar.
  ///
  /// In en, this message translates to:
  /// **'Similar contacts'**
  String get dupSimilar;

  /// No description provided for @dupPhone.
  ///
  /// In en, this message translates to:
  /// **'Same phone number'**
  String get dupPhone;

  /// No description provided for @dupEmail.
  ///
  /// In en, this message translates to:
  /// **'Same email'**
  String get dupEmail;

  /// No description provided for @dupName.
  ///
  /// In en, this message translates to:
  /// **'Same display name'**
  String get dupName;

  /// No description provided for @rpBeforeImport.
  ///
  /// In en, this message translates to:
  /// **'Before import from {source}'**
  String rpBeforeImport(String source);

  /// No description provided for @cantOpenContacts.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your contacts on this device. {error}'**
  String cantOpenContacts(String error);

  /// No description provided for @broughtOver.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Brought over 1 contact.} other{Brought over {count} contacts.}}'**
  String broughtOver(int count);

  /// No description provided for @movedToTrash.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to the trash'**
  String movedToTrash(String name);

  /// No description provided for @couldntShare.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share: {error}'**
  String couldntShare(String error);

  /// No description provided for @qrCodeFor.
  ///
  /// In en, this message translates to:
  /// **'QR code for {name}'**
  String qrCodeFor(String name);

  /// No description provided for @passphraseValue.
  ///
  /// In en, this message translates to:
  /// **'Passphrase: {value}'**
  String passphraseValue(String value);

  /// No description provided for @expiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires: {date}'**
  String expiresAt(String date);

  /// No description provided for @textNumber.
  ///
  /// In en, this message translates to:
  /// **'Text {number}'**
  String textNumber(String number);

  /// No description provided for @interactionCount.
  ///
  /// In en, this message translates to:
  /// **'Interaction count: {count}'**
  String interactionCount(int count);

  /// No description provided for @histName.
  ///
  /// In en, this message translates to:
  /// **'name: {value}'**
  String histName(String value);

  /// No description provided for @histPhone.
  ///
  /// In en, this message translates to:
  /// **'phone: {value}'**
  String histPhone(String value);

  /// No description provided for @histEmail.
  ///
  /// In en, this message translates to:
  /// **'email: {value}'**
  String histEmail(String value);

  /// No description provided for @histCompany.
  ///
  /// In en, this message translates to:
  /// **'company: {value}'**
  String histCompany(String value);

  /// No description provided for @histFavourite.
  ///
  /// In en, this message translates to:
  /// **'favourite'**
  String get histFavourite;

  /// No description provided for @histBlocked.
  ///
  /// In en, this message translates to:
  /// **'blocked'**
  String get histBlocked;

  /// No description provided for @goesBackTo.
  ///
  /// In en, this message translates to:
  /// **'{name} goes back to how it was on {date}, on every device. The photo stays as it is now.'**
  String goesBackTo(String name, String date);

  /// No description provided for @failedToSaveContact.
  ///
  /// In en, this message translates to:
  /// **'Failed to save contact: {error}'**
  String failedToSaveContact(String error);

  /// No description provided for @whatToDoWith.
  ///
  /// In en, this message translates to:
  /// **'What to do with {name}'**
  String whatToDoWith(String name);

  /// No description provided for @readingName.
  ///
  /// In en, this message translates to:
  /// **'Reading {name}…'**
  String readingName(String name);

  /// No description provided for @encryptingPhotos.
  ///
  /// In en, this message translates to:
  /// **'Encrypting photos… {done} of {total}'**
  String encryptingPhotos(int done, int total);

  /// No description provided for @nAdded.
  ///
  /// In en, this message translates to:
  /// **'{count} added'**
  String nAdded(int count);

  /// No description provided for @nUpdated.
  ///
  /// In en, this message translates to:
  /// **'{count} updated'**
  String nUpdated(int count);

  /// No description provided for @nPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String nPhotos(int count);

  /// No description provided for @importedSummary.
  ///
  /// In en, this message translates to:
  /// **'Imported: {details}.'**
  String importedSummary(String details);

  /// No description provided for @importedFromIphoneSummary.
  ///
  /// In en, this message translates to:
  /// **'Imported from this iPhone: {details}.'**
  String importedFromIphoneSummary(String details);

  /// No description provided for @importedFromGoogleSummary.
  ///
  /// In en, this message translates to:
  /// **'Imported from Google: {details}.'**
  String importedFromGoogleSummary(String details);

  /// No description provided for @nothingToImportFrom.
  ///
  /// In en, this message translates to:
  /// **'Nothing to import from {name}.'**
  String nothingToImportFrom(String name);

  /// No description provided for @nothingToImportFromFile.
  ///
  /// In en, this message translates to:
  /// **'Nothing to import from this file.'**
  String get nothingToImportFromFile;

  /// No description provided for @fromSource.
  ///
  /// In en, this message translates to:
  /// **'From {source}'**
  String fromSource(String source);

  /// No description provided for @matchingContactsGet.
  ///
  /// In en, this message translates to:
  /// **'Matching contacts get the missing phones, emails and details added. Nothing you already have is changed or removed, and a restore point is saved first so you can undo the import from Account & Vault.'**
  String get matchingContactsGet;

  /// No description provided for @photosAddedToo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo added too, encrypted on this phone.} other{{count} photos added too, encrypted on this phone.}}'**
  String photosAddedToo(int count);

  /// No description provided for @downloadPhotosFromGoogle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Download 1 photo from Google} other{Download {count} photos from Google}}'**
  String downloadPhotosFromGoogle(int count);

  /// No description provided for @andNMore.
  ///
  /// In en, this message translates to:
  /// **'and {count} more'**
  String andNMore(int count);

  /// No description provided for @importNContacts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 contact} other{Import {count} contacts}}'**
  String importNContacts(int count);

  /// No description provided for @saveName.
  ///
  /// In en, this message translates to:
  /// **'Save {name}'**
  String saveName(String name);

  /// No description provided for @mergedDuplicatesInto.
  ///
  /// In en, this message translates to:
  /// **'Merged duplicates into {name}'**
  String mergedDuplicatesInto(String name);

  /// No description provided for @labelFilter.
  ///
  /// In en, this message translates to:
  /// **'Label: {label}'**
  String labelFilter(String label);

  /// No description provided for @thatDidntWork.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work: {error}'**
  String thatDidntWork(String error);

  /// No description provided for @nMovedToTrash.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 contact moved to the trash} other{{count} contacts moved to the trash}}'**
  String nMovedToTrash(int count);

  /// No description provided for @addedLabelTo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added \"{label}\" to 1 contact} other{Added \"{label}\" to {count} contacts}}'**
  String addedLabelTo(int count, String label);

  /// No description provided for @mergeNIntoOne.
  ///
  /// In en, this message translates to:
  /// **'Merge {count} contacts into one?'**
  String mergeNIntoOne(int count);

  /// No description provided for @mergeExplained.
  ///
  /// In en, this message translates to:
  /// **'{names}\n\nTheir phones, emails and other details are combined. A restore point is saved first, so you can undo this from Settings.'**
  String mergeExplained(String names);

  /// No description provided for @mergedInto.
  ///
  /// In en, this message translates to:
  /// **'Merged into {name}'**
  String mergedInto(String name);

  /// No description provided for @nSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String nSelected(int count);

  /// No description provided for @contactsCount.
  ///
  /// In en, this message translates to:
  /// **'Contacts ({count})'**
  String contactsCount(int count);

  /// No description provided for @birthdaysSoon.
  ///
  /// In en, this message translates to:
  /// **'Birthdays soon ({count})'**
  String birthdaysSoon(int count);

  /// No description provided for @staleContacts.
  ///
  /// In en, this message translates to:
  /// **'Stale contacts ({count})'**
  String staleContacts(int count);

  /// No description provided for @missingPhone.
  ///
  /// In en, this message translates to:
  /// **'Missing phone ({count})'**
  String missingPhone(int count);

  /// No description provided for @addToLabel.
  ///
  /// In en, this message translates to:
  /// **'Add to {label}'**
  String addToLabel(String label);

  /// No description provided for @labelNowHas.
  ///
  /// In en, this message translates to:
  /// **'{label} now has {contacts}.'**
  String labelNowHas(String label, String contacts);

  /// No description provided for @renamedTo.
  ///
  /// In en, this message translates to:
  /// **'Renamed to {name}.'**
  String renamedTo(String name);

  /// No description provided for @deleteTheLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete the label {label}?'**
  String deleteTheLabel(String label);

  /// No description provided for @addedContacts.
  ///
  /// In en, this message translates to:
  /// **'Added {contacts}.'**
  String addedContacts(String contacts);

  /// No description provided for @tookOutOf.
  ///
  /// In en, this message translates to:
  /// **'Took {contacts} out of {label}.'**
  String tookOutOf(String contacts, String label);

  /// No description provided for @emailN.
  ///
  /// In en, this message translates to:
  /// **'Email {count}'**
  String emailN(int count);

  /// No description provided for @textN.
  ///
  /// In en, this message translates to:
  /// **'Text {count}'**
  String textN(int count);

  /// No description provided for @holdRowToSelect.
  ///
  /// In en, this message translates to:
  /// **'{contacts}. Hold a row to select several.'**
  String holdRowToSelect(String contacts);

  /// No description provided for @addN.
  ///
  /// In en, this message translates to:
  /// **'Add {count}'**
  String addN(int count);

  /// No description provided for @editsReplaced.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 edit replaced by a newer one from another device} other{{count} edits replaced by a newer one from another device}}'**
  String editsReplaced(int count);

  /// No description provided for @couldntReadThatFile.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read that file: {error}'**
  String couldntReadThatFile(String error);

  /// No description provided for @importedNContacts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 contact.} other{Imported {count} contacts.}}'**
  String importedNContacts(int count);

  /// No description provided for @savedAsVcard.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 contact saved as a vCard file.} other{{count} contacts saved as a vCard file.}}'**
  String savedAsVcard(int count);

  /// No description provided for @importedFromVcard.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 contact from the vCard.} other{Imported {count} contacts from the vCard.}}'**
  String importedFromVcard(int count);

  /// No description provided for @isBackInContacts.
  ///
  /// In en, this message translates to:
  /// **'{name} is back in your contacts.'**
  String isBackInContacts(String name);

  /// No description provided for @deletedEverywhereName.
  ///
  /// In en, this message translates to:
  /// **'{name} is deleted from every device and can\'t be restored.'**
  String deletedEverywhereName(String name);

  /// No description provided for @deletedEverywhereN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 contact is deleted from every device and can\'t be restored.} other{{count} contacts are deleted from every device and can\'t be restored.}}'**
  String deletedEverywhereN(int count);

  /// No description provided for @deletedNForGood.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Deleted 1 contact for good.} other{Deleted {count} contacts for good.}}'**
  String deletedNForGood(int count);

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String daysLeft(int count);

  /// No description provided for @restorePointExplained.
  ///
  /// In en, this message translates to:
  /// **'Your contacts go back to how they were on {date} ({count} contacts), on every device. A restore point of the current state is taken first, so you can undo this.'**
  String restorePointExplained(String date, int count);

  /// No description provided for @restoredN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Restored 1 contact.} other{Restored {count} contacts.}}'**
  String restoredN(int count);

  /// No description provided for @nOnThisPhone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 contact on this phone} other{{count} contacts on this phone}}'**
  String nOnThisPhone(int count);

  /// No description provided for @cardCouldNotBeRead.
  ///
  /// In en, this message translates to:
  /// **'The card could not be read: {error}'**
  String cardCouldNotBeRead(String error);

  /// No description provided for @accountsOnThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Accounts on this phone'**
  String get accountsOnThisPhone;

  /// No description provided for @neededToReadPhoneAccounts.
  ///
  /// In en, this message translates to:
  /// **'Needed to read the contacts already on this phone.'**
  String get neededToReadPhoneAccounts;

  /// No description provided for @noOtherContactsOnThisPhone.
  ///
  /// In en, this message translates to:
  /// **'No other contacts on this phone'**
  String get noOtherContactsOnThisPhone;

  /// No description provided for @addAccountOrUseFile.
  ///
  /// In en, this message translates to:
  /// **'Add an account in Android Settings, or use an export file below.'**
  String get addAccountOrUseFile;

  /// No description provided for @accountKindGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get accountKindGoogle;

  /// No description provided for @accountKindExchange.
  ///
  /// In en, this message translates to:
  /// **'Outlook / Exchange'**
  String get accountKindExchange;

  /// No description provided for @accountKindSamsung.
  ///
  /// In en, this message translates to:
  /// **'Samsung account'**
  String get accountKindSamsung;

  /// No description provided for @accountKindPhone.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get accountKindPhone;

  /// No description provided for @accountKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other account'**
  String get accountKindOther;

  /// No description provided for @simCard.
  ///
  /// In en, this message translates to:
  /// **'SIM card'**
  String get simCard;

  /// No description provided for @simCardHelp.
  ///
  /// In en, this message translates to:
  /// **'Copies the names and numbers saved on the SIM card. The SIM itself is not changed.'**
  String get simCardHelp;

  /// No description provided for @importFromSimCard.
  ///
  /// In en, this message translates to:
  /// **'Import from SIM card'**
  String get importFromSimCard;

  /// No description provided for @readingSimCard.
  ///
  /// In en, this message translates to:
  /// **'Reading the SIM card…'**
  String get readingSimCard;

  /// No description provided for @noContactsOnSim.
  ///
  /// In en, this message translates to:
  /// **'No contacts found on the SIM card.'**
  String get noContactsOnSim;

  /// No description provided for @fromAnExportFile.
  ///
  /// In en, this message translates to:
  /// **'From an export file'**
  String get fromAnExportFile;

  /// No description provided for @fromAnExportFileHelp.
  ///
  /// In en, this message translates to:
  /// **'A vCard (.vcf) or spreadsheet (.csv) file from Google, iCloud, Outlook or any other app.'**
  String get fromAnExportFileHelp;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get chooseFile;

  /// No description provided for @exportHelpGoogleTitle.
  ///
  /// In en, this message translates to:
  /// **'How to export from Google'**
  String get exportHelpGoogleTitle;

  /// No description provided for @exportHelpGoogle.
  ///
  /// In en, this message translates to:
  /// **'On contacts.google.com tap Export, choose vCard or Google CSV, and save the file.'**
  String get exportHelpGoogle;

  /// No description provided for @exportHelpIcloudTitle.
  ///
  /// In en, this message translates to:
  /// **'How to export from iCloud'**
  String get exportHelpIcloudTitle;

  /// No description provided for @exportHelpIcloud.
  ///
  /// In en, this message translates to:
  /// **'On icloud.com/contacts on a computer, select all contacts (Ctrl+A or ⌘A), click the share button and choose Export vCard.'**
  String get exportHelpIcloud;

  /// No description provided for @exportHelpOutlookTitle.
  ///
  /// In en, this message translates to:
  /// **'How to export from Outlook'**
  String get exportHelpOutlookTitle;

  /// No description provided for @exportHelpOutlook.
  ///
  /// In en, this message translates to:
  /// **'On outlook.com open People, then Manage contacts, Export contacts, All contacts. In Outlook for Windows use File, Open & Export, Import/Export, Export to a file, Comma Separated Values.'**
  String get exportHelpOutlook;

  /// No description provided for @exportHelpSpreadsheetTitle.
  ///
  /// In en, this message translates to:
  /// **'From a spreadsheet'**
  String get exportHelpSpreadsheetTitle;

  /// No description provided for @exportHelpSpreadsheet.
  ///
  /// In en, this message translates to:
  /// **'Save it as CSV with a header row such as Name, Phone, Email. Company, Address, Birthday and Notes columns are read too, in English or Hebrew.'**
  String get exportHelpSpreadsheet;

  /// No description provided for @noContactsFoundIn.
  ///
  /// In en, this message translates to:
  /// **'No contacts found in {source}.'**
  String noContactsFoundIn(String source);

  /// No description provided for @importAContactsFile.
  ///
  /// In en, this message translates to:
  /// **'Import a contacts file'**
  String get importAContactsFile;

  /// No description provided for @aVcfOrCsvFile.
  ///
  /// In en, this message translates to:
  /// **'A .vcf or .csv file from iCloud, Outlook, Google or a spreadsheet'**
  String get aVcfOrCsvFile;

  /// No description provided for @insertIntoKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Insert into ZT Keyboard'**
  String get insertIntoKeyboard;

  /// No description provided for @insertPickHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a contact, then what to type.'**
  String get insertPickHint;

  /// No description provided for @insertNothingToInsert.
  ///
  /// In en, this message translates to:
  /// **'No contacts match.'**
  String get insertNothingToInsert;

  /// No description provided for @birthdayReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to see their details and say hello.'**
  String get birthdayReminderBody;

  /// No description provided for @birthdayReminderHiddenBody.
  ///
  /// In en, this message translates to:
  /// **'Unlock ZT Contacts to see who.'**
  String get birthdayReminderHiddenBody;

  /// No description provided for @reminderHiddenBirthdayToday.
  ///
  /// In en, this message translates to:
  /// **'A birthday today'**
  String get reminderHiddenBirthdayToday;

  /// No description provided for @reminderHiddenAnniversaryToday.
  ///
  /// In en, this message translates to:
  /// **'An anniversary today'**
  String get reminderHiddenAnniversaryToday;

  /// No description provided for @reminderHiddenBirthdayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'A birthday tomorrow'**
  String get reminderHiddenBirthdayTomorrow;

  /// No description provided for @reminderHiddenAnniversaryTomorrow.
  ///
  /// In en, this message translates to:
  /// **'An anniversary tomorrow'**
  String get reminderHiddenAnniversaryTomorrow;

  /// No description provided for @reminderHiddenBirthdayInDays.
  ///
  /// In en, this message translates to:
  /// **'A birthday in {days} days'**
  String reminderHiddenBirthdayInDays(int days);

  /// No description provided for @reminderHiddenAnniversaryInDays.
  ///
  /// In en, this message translates to:
  /// **'An anniversary in {days} days'**
  String reminderHiddenAnniversaryInDays(int days);

  /// No description provided for @reminderBirthdayToday.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s birthday is today'**
  String reminderBirthdayToday(String name);

  /// No description provided for @reminderBirthdayTodayTurns.
  ///
  /// In en, this message translates to:
  /// **'{name} turns {years} today'**
  String reminderBirthdayTodayTurns(String name, int years);

  /// No description provided for @reminderBirthdayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s birthday is tomorrow'**
  String reminderBirthdayTomorrow(String name);

  /// No description provided for @reminderBirthdayTomorrowTurns.
  ///
  /// In en, this message translates to:
  /// **'{name} turns {years} tomorrow'**
  String reminderBirthdayTomorrowTurns(String name, int years);

  /// No description provided for @reminderBirthdayInDays.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s birthday is in {days} days'**
  String reminderBirthdayInDays(String name, int days);

  /// No description provided for @reminderAnniversaryToday.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s anniversary is today'**
  String reminderAnniversaryToday(String name);

  /// No description provided for @reminderAnniversaryTomorrow.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s anniversary is tomorrow'**
  String reminderAnniversaryTomorrow(String name);

  /// No description provided for @reminderAnniversaryInDays.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s anniversary is in {days} days'**
  String reminderAnniversaryInDays(String name, int days);

  /// No description provided for @birthdayRemindersChannel.
  ///
  /// In en, this message translates to:
  /// **'Birthday reminders'**
  String get birthdayRemindersChannel;

  /// No description provided for @birthdayRemindersChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Birthdays and anniversaries of your contacts'**
  String get birthdayRemindersChannelDescription;

  /// No description provided for @notificationsAreOffForZt.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for ZT Contacts. Turn them on in the phone\'s settings to get reminders.'**
  String get notificationsAreOffForZt;

  /// No description provided for @birthdayReminders.
  ///
  /// In en, this message translates to:
  /// **'Birthday reminders'**
  String get birthdayReminders;

  /// No description provided for @birthdayRemindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A notification on this phone for each birthday'**
  String get birthdayRemindersSubtitle;

  /// No description provided for @remindOnTheDay.
  ///
  /// In en, this message translates to:
  /// **'On the day'**
  String get remindOnTheDay;

  /// No description provided for @remindTheDayBefore.
  ///
  /// In en, this message translates to:
  /// **'The day before'**
  String get remindTheDayBefore;

  /// No description provided for @remindAWeekBefore.
  ///
  /// In en, this message translates to:
  /// **'A week before'**
  String get remindAWeekBefore;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get reminderTime;

  /// No description provided for @remindAnniversariesToo.
  ///
  /// In en, this message translates to:
  /// **'Anniversaries too'**
  String get remindAnniversariesToo;

  /// No description provided for @showNamesInReminders.
  ///
  /// In en, this message translates to:
  /// **'Show names in reminders'**
  String get showNamesInReminders;

  /// No description provided for @showNamesInRemindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Off: the reminder says only \"A birthday today\" until you unlock'**
  String get showNamesInRemindersSubtitle;

  /// No description provided for @showNamesOnHomeScreen.
  ///
  /// In en, this message translates to:
  /// **'Show names in the birthdays widget'**
  String get showNamesOnHomeScreen;

  /// No description provided for @showNamesOnHomeScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Off: the widget on the home screen shows only when, not who'**
  String get showNamesOnHomeScreenSubtitle;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @inDays.
  ///
  /// In en, this message translates to:
  /// **'In {days} days'**
  String inDays(int days);

  /// No description provided for @anniversary.
  ///
  /// In en, this message translates to:
  /// **'Anniversary'**
  String get anniversary;

  /// No description provided for @turnsYears.
  ///
  /// In en, this message translates to:
  /// **'Turns {years}'**
  String turnsYears(int years);

  /// No description provided for @anniversaryYears.
  ///
  /// In en, this message translates to:
  /// **'{years} years married'**
  String anniversaryYears(int years);

  /// No description provided for @birthdaysAndAnniversaries.
  ///
  /// In en, this message translates to:
  /// **'Birthdays'**
  String get birthdaysAndAnniversaries;

  /// No description provided for @noBirthdaysYet.
  ///
  /// In en, this message translates to:
  /// **'No birthdays yet. Add one on a contact\'s page and it shows up here.'**
  String get noBirthdaysYet;

  /// No description provided for @nextThirtyDays.
  ///
  /// In en, this message translates to:
  /// **'Next 30 days'**
  String get nextThirtyDays;

  /// No description provided for @laterThisYear.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get laterThisYear;

  /// No description provided for @birthdaysAndReminders.
  ///
  /// In en, this message translates to:
  /// **'Upcoming birthdays and reminders'**
  String get birthdaysAndReminders;

  /// No description provided for @pickAContactToSeeItHere.
  ///
  /// In en, this message translates to:
  /// **'Pick a contact to see it here'**
  String get pickAContactToSeeItHere;

  /// No description provided for @keepInTouchReminder.
  ///
  /// In en, this message translates to:
  /// **'Time to catch up with {name}'**
  String keepInTouchReminder(String name);

  /// No description provided for @keepInTouchReminderHidden.
  ///
  /// In en, this message translates to:
  /// **'Time to catch up with someone'**
  String get keepInTouchReminderHidden;

  /// No description provided for @keepInTouchReminderBody.
  ///
  /// In en, this message translates to:
  /// **'You wanted to keep in touch. Call or send a message?'**
  String get keepInTouchReminderBody;

  /// No description provided for @everyWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get everyWeek;

  /// No description provided for @everyTwoWeeks.
  ///
  /// In en, this message translates to:
  /// **'Every 2 weeks'**
  String get everyTwoWeeks;

  /// No description provided for @everyMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get everyMonth;

  /// No description provided for @everyThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'Every 3 months'**
  String get everyThreeMonths;

  /// No description provided for @everySixMonths.
  ///
  /// In en, this message translates to:
  /// **'Every 6 months'**
  String get everySixMonths;

  /// No description provided for @everyNDays.
  ///
  /// In en, this message translates to:
  /// **'Every {days} days'**
  String everyNDays(int days);

  /// No description provided for @callMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String callMinutes(int minutes);

  /// No description provided for @callSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String callSeconds(int seconds);

  /// No description provided for @incomingCall.
  ///
  /// In en, this message translates to:
  /// **'Incoming call'**
  String get incomingCall;

  /// No description provided for @outgoingCall.
  ///
  /// In en, this message translates to:
  /// **'Outgoing call'**
  String get outgoingCall;

  /// No description provided for @missedCall.
  ///
  /// In en, this message translates to:
  /// **'Missed call'**
  String get missedCall;

  /// No description provided for @event.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get event;

  /// No description provided for @task.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get task;

  /// No description provided for @keepInTouchWith.
  ///
  /// In en, this message translates to:
  /// **'Keep in touch with {name}'**
  String keepInTouchWith(String name);

  /// No description provided for @keepInTouchOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get keepInTouchOff;

  /// No description provided for @keepInTouch.
  ///
  /// In en, this message translates to:
  /// **'Keep in touch'**
  String get keepInTouch;

  /// No description provided for @keepInTouchHint.
  ///
  /// In en, this message translates to:
  /// **'Get a nudge when it\'s been too long'**
  String get keepInTouchHint;

  /// No description provided for @lastTalkedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Talked today} =1{Last talked yesterday} other{Last talked {days} days ago}}'**
  String lastTalkedDaysAgo(int days);

  /// No description provided for @noTalksYet.
  ///
  /// In en, this message translates to:
  /// **'No calls yet'**
  String get noTalksYet;

  /// No description provided for @dueNow.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get dueNow;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @activityEmpty.
  ///
  /// In en, this message translates to:
  /// **'Calls in ZT Phone, events in ZT Calendar and tasks in ZT Tasks with {name} show up here. Calls need ZT Phone\'s call history backup.'**
  String activityEmpty(String name);

  /// No description provided for @seeAllActivity.
  ///
  /// In en, this message translates to:
  /// **'See all ({count})'**
  String seeAllActivity(int count);

  /// No description provided for @keepInTouchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one yet. Open a contact and tap Keep in touch to get a nudge when it\'s been too long.'**
  String get keepInTouchEmpty;

  /// No description provided for @keepInTouchDue.
  ///
  /// In en, this message translates to:
  /// **'Keep in touch ({count} due)'**
  String keepInTouchDue(int count);

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @addContact.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get addContact;

  /// No description provided for @sharedBooks.
  ///
  /// In en, this message translates to:
  /// **'Shared address books'**
  String get sharedBooks;

  /// No description provided for @sharedBooksTile.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Shared address books} =1{1 shared address book} other{{count} shared address books}}'**
  String sharedBooksTile(int count);

  /// No description provided for @sharedBooksHint.
  ///
  /// In en, this message translates to:
  /// **'Keep contacts together with family or a team, end-to-end encrypted'**
  String get sharedBooksHint;

  /// No description provided for @sharedBooksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No shared address books yet. Make one to keep contacts together with family or a team (a babysitter, the plumber, the kids\' friends\' parents), or join one with an invite.'**
  String get sharedBooksEmpty;

  /// No description provided for @newSharedBook.
  ///
  /// In en, this message translates to:
  /// **'New shared address book'**
  String get newSharedBook;

  /// No description provided for @joinSharedBook.
  ///
  /// In en, this message translates to:
  /// **'Join with an invite'**
  String get joinSharedBook;

  /// No description provided for @bookName.
  ///
  /// In en, this message translates to:
  /// **'Address book name'**
  String get bookName;

  /// No description provided for @renameBook.
  ///
  /// In en, this message translates to:
  /// **'Rename address book'**
  String get renameBook;

  /// No description provided for @sharedBookE2e.
  ///
  /// In en, this message translates to:
  /// **'Only the people here can read these contacts: they are end-to-end encrypted, and the server never sees names or numbers.'**
  String get sharedBookE2e;

  /// No description provided for @sharingNeedsInternet.
  ///
  /// In en, this message translates to:
  /// **'Sharing needs an internet connection. Try again when you\'re online.'**
  String get sharingNeedsInternet;

  /// No description provided for @waitingToJoin.
  ///
  /// In en, this message translates to:
  /// **'Waiting to join'**
  String get waitingToJoin;

  /// No description provided for @waitingToJoinHint.
  ///
  /// In en, this message translates to:
  /// **'An owner of the address book needs to let you in.'**
  String get waitingToJoinHint;

  /// No description provided for @waitingToJoinCode.
  ///
  /// In en, this message translates to:
  /// **'Tell the owner this code: {code}'**
  String waitingToJoinCode(String code);

  /// No description provided for @sharedBookSummary.
  ///
  /// In en, this message translates to:
  /// **'{contacts, plural, =1{1 contact} other{{contacts} contacts}} · {people, plural, =1{1 person} other{{people} people}}'**
  String sharedBookSummary(int contacts, int people);

  /// No description provided for @sharedBookPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get sharedBookPeople;

  /// No description provided for @copyMyContactsIn.
  ///
  /// In en, this message translates to:
  /// **'Copy from my contacts'**
  String get copyMyContactsIn;

  /// No description provided for @copiedToBook.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 contact copied} other{{count} contacts copied}}'**
  String copiedToBook(int count);

  /// No description provided for @copyN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Copy} other{Copy {count}}}'**
  String copyN(int count);

  /// No description provided for @sharedBookGone.
  ///
  /// In en, this message translates to:
  /// **'You\'re no longer in this address book.'**
  String get sharedBookGone;

  /// No description provided for @sharedContactGone.
  ///
  /// In en, this message translates to:
  /// **'This contact was removed from the address book.'**
  String get sharedContactGone;

  /// No description provided for @sharedWith.
  ///
  /// In en, this message translates to:
  /// **'Shared with {names}'**
  String sharedWith(String names);

  /// No description provided for @searchThisBook.
  ///
  /// In en, this message translates to:
  /// **'Search this address book'**
  String get searchThisBook;

  /// No description provided for @sharedBookEmpty.
  ///
  /// In en, this message translates to:
  /// **'No contacts here yet. Add one, or copy some from your own contacts.'**
  String get sharedBookEmpty;

  /// No description provided for @saveToMyContacts.
  ///
  /// In en, this message translates to:
  /// **'Save to my contacts'**
  String get saveToMyContacts;

  /// No description provided for @savedToMyContacts.
  ///
  /// In en, this message translates to:
  /// **'Saved to your contacts'**
  String get savedToMyContacts;

  /// No description provided for @removeFromBook.
  ///
  /// In en, this message translates to:
  /// **'Remove from address book'**
  String get removeFromBook;

  /// No description provided for @removeFromBookQ.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeFromBookQ(String name);

  /// No description provided for @removeFromBookBody.
  ///
  /// In en, this message translates to:
  /// **'This contact goes from \"{book}\" for everyone in it.'**
  String removeFromBookBody(String book);

  /// No description provided for @inSharedBook.
  ///
  /// In en, this message translates to:
  /// **'In \"{book}\"'**
  String inSharedBook(String book);

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @desktopApps.
  ///
  /// In en, this message translates to:
  /// **'Desktop contacts apps'**
  String get desktopApps;

  /// No description provided for @desktopAppsSubtitleOff.
  ///
  /// In en, this message translates to:
  /// **'Off. Let Thunderbird, Apple Contacts or Evolution read your contacts over Wi-Fi'**
  String get desktopAppsSubtitleOff;

  /// No description provided for @desktopAppsSubtitleOn.
  ///
  /// In en, this message translates to:
  /// **'On while ZT Contacts is unlocked'**
  String get desktopAppsSubtitleOn;

  /// No description provided for @desktopAppsIntro.
  ///
  /// In en, this message translates to:
  /// **'Your computer\'s contacts app can show your ZT Contacts, read-only, over your home or office Wi-Fi. The phone serves them itself: nothing goes through a server, and it stops when the app locks.'**
  String get desktopAppsIntro;

  /// No description provided for @desktopAppsSwitch.
  ///
  /// In en, this message translates to:
  /// **'Share with computers on this Wi-Fi'**
  String get desktopAppsSwitch;

  /// No description provided for @desktopAppsRunning.
  ///
  /// In en, this message translates to:
  /// **'On. Computers with the password can read your contacts'**
  String get desktopAppsRunning;

  /// No description provided for @desktopAppsStarting.
  ///
  /// In en, this message translates to:
  /// **'Starts when ZT Contacts is unlocked'**
  String get desktopAppsStarting;

  /// No description provided for @desktopAppsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get desktopAppsOff;

  /// No description provided for @desktopAppsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start'**
  String get desktopAppsFailed;

  /// No description provided for @desktopAppsServer.
  ///
  /// In en, this message translates to:
  /// **'Server address (CardDAV)'**
  String get desktopAppsServer;

  /// No description provided for @desktopAppsNoWifi.
  ///
  /// In en, this message translates to:
  /// **'Connect the phone to Wi-Fi to see its address'**
  String get desktopAppsNoWifi;

  /// No description provided for @desktopAppsUser.
  ///
  /// In en, this message translates to:
  /// **'User name'**
  String get desktopAppsUser;

  /// No description provided for @desktopAppsPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get desktopAppsPassword;

  /// No description provided for @desktopAppsFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Certificate fingerprint (SHA-256)'**
  String get desktopAppsFingerprint;

  /// No description provided for @desktopAppsHowTo.
  ///
  /// In en, this message translates to:
  /// **'In your contacts app, add a CardDAV account (Thunderbird: New Address Book, Add CardDAV Address Book; Apple Contacts: Add Account, Other Contacts Account, CardDAV, Manual) with this address, user name and password. The app warns that the certificate isn\'t trusted: check that its fingerprint matches the one above, then trust it. The computer and phone must be on the same Wi-Fi, and the computer refreshes while ZT Contacts is open and unlocked.'**
  String get desktopAppsHowTo;

  /// No description provided for @desktopAppsNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Make a new password'**
  String get desktopAppsNewPassword;

  /// No description provided for @desktopAppsNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Computers using the old one lose access'**
  String get desktopAppsNewPasswordHint;

  /// No description provided for @desktopAppsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Only computers on a local network (home or office Wi-Fi) are answered, only with the password, and only to read. Traffic is encrypted with this phone\'s own certificate. A computer keeps the copy it last read, unencrypted, in its contacts app: turn this on only for computers you trust. Blocked contacts, the trash and shared address books are not shared.'**
  String get desktopAppsPrivacy;

  /// No description provided for @notADuplicate.
  ///
  /// In en, this message translates to:
  /// **'Not a duplicate'**
  String get notADuplicate;

  /// No description provided for @removedFromDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Removed from the duplicates list'**
  String get removedFromDuplicates;

  /// No description provided for @compareContacts.
  ///
  /// In en, this message translates to:
  /// **'Compare contacts'**
  String get compareContacts;

  /// No description provided for @tapACardToOpen.
  ///
  /// In en, this message translates to:
  /// **'Tap a card to open that contact.'**
  String get tapACardToOpen;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'he'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppL10nEn();
    case 'he':
      return AppL10nHe();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

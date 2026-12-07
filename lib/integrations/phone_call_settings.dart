import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A contact's ringtone and vibration are ZT Phone's to keep (ringtone
/// files differ per phone, and it's ZT Phone that rings). Contacts only
/// opens that page there, when a ZT Phone that has it is installed.
class PhoneCallSettingsLink {
  const PhoneCallSettingsLink([
    this._channel = const MethodChannel('zerotrust_contacts/device_contacts'),
  ]);

  final MethodChannel _channel;

  /// Whether the installed ZT Phone can show a contact's call settings.
  Future<bool> available() async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('phoneCallSettings.available') ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Opens ZT Phone on the call settings of the contact [contactId].
  /// False when it couldn't be opened.
  Future<bool> open(String contactId) async {
    try {
      return await _channel.invokeMethod<bool>(
            'phoneCallSettings.open',
            <String, dynamic>{'contactId': contactId},
          ) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

final phoneCallSettingsLinkProvider = Provider<PhoneCallSettingsLink>(
  (Ref ref) => const PhoneCallSettingsLink(),
);

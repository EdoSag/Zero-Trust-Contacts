import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Message securely": private chat in ZT Messages with a contact's
/// number. ZT Messages looks the number up among people who let others
/// find them, and opens the chat. Contacts only hands it the number,
/// when a ZT Messages that can take it is installed.
class ZtMessagesLink {
  const ZtMessagesLink([
    this._channel = const MethodChannel('zerotrust_contacts/device_contacts'),
  ]);

  final MethodChannel _channel;

  /// Whether the installed ZT Messages can open a private chat by number.
  Future<bool> available() async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('ztMessages.available') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Opens ZT Messages on a private chat with [number]. False when it
  /// couldn't be opened.
  Future<bool> chat(String number) async {
    try {
      return await _channel.invokeMethod<bool>(
            'ztMessages.chat',
            <String, dynamic>{'number': number},
          ) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

final ztMessagesLinkProvider = Provider<ZtMessagesLink>(
  (Ref ref) => const ZtMessagesLink(),
);

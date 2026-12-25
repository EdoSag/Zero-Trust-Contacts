import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:zerotrust_contacts/import/mecard.dart';
import 'package:zerotrust_contacts/l10n/l10n.dart';
import 'package:zerotrust_contacts/pages/import_contacts_page.dart';
import 'package:zt_qr_scan/zt_qr_scan.dart';

/// Scans a contact QR code (a vCard or MECARD, like the one "Show QR code"
/// makes) with the camera, on the suite's shared scan page (Core's
/// zt_qr_scan). The picture never leaves the phone: the code is read on the
/// device.
abstract final class ContactQrScan {
  /// Whether this phone has a camera scanner (Android and iOS). Read from
  /// the running system, as before, so a widget test on a computer shows no
  /// scan button.
  static bool get isSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// The contact a scanned [code] holds, as vCard text, or null for any
  /// other code: the scan page then keeps scanning and says so.
  static String? accept(ZtScannedCode code) => vCardFromQr(code.text);

  /// The scan page with Contacts' words; pops with the contact as vCard
  /// text, or null. [scanView] lets tests pass a camera of their own.
  static Widget page(BuildContext context, {ZtScanViewBuilder? scanView}) {
    final AppL10n l10n = context.l10n;
    return ZtQrScanPage<String>(
      accept: accept,
      title: l10n.scanAContactQrCode,
      hint: l10n.pointTheCameraAtA,
      wrongCode: l10n.thatCodeIsNotA,
      cameraRefused: l10n.allowTheCameraForZt,
      scanView: scanView,
    );
  }

  /// Scans a code, then shows what importing it would add. True when a
  /// contact was imported.
  static Future<bool> scanAndImport(
    BuildContext context, {
    ZtScanViewBuilder? scanView,
  }) async {
    final NavigatorState navigator = Navigator.of(context);
    final String fileName = context.l10n.qrCode;
    final String? vCard = await navigator.push<String>(
      MaterialPageRoute<String>(
        builder: (BuildContext context) => page(context, scanView: scanView),
      ),
    );
    if (vCard == null) {
      return false;
    }
    final bool? imported = await navigator.push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ImportContactsPage(fileText: vCard, fileName: fileName),
      ),
    );
    return imported == true;
  }
}

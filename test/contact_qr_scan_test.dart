import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_contacts/l10n/l10n.dart';
import 'package:zerotrust_contacts/pages/contact_qr_scan.dart';
import 'package:zt_qr_scan/zt_qr_scan.dart';

/// A camera view with no camera: the test reads the codes itself.
class _Camera implements ZtScanCamera {
  ZtScanViewRequest? request;

  Widget build(BuildContext context, ZtScanViewRequest r) {
    request = r;
    return const ColoredBox(key: Key('fake-camera'), color: Colors.black);
  }

  void read(String text) => request!.onCode(ZtScannedCode(text));

  @override
  Future<void> pause() async {}

  @override
  Future<bool> hasLight() async => false;

  @override
  Future<void> toggleLight() async {}
}

const String _vCard =
    'BEGIN:VCARD\nVERSION:3.0\nFN:Noa Levi\n'
    'TEL:054-1234567\nEND:VCARD';

void main() {
  test('a vCard or MECARD is a contact; any other code is not', () {
    expect(ContactQrScan.accept(const ZtScannedCode(_vCard)), _vCard);
    expect(
      ContactQrScan.accept(
        const ZtScannedCode('MECARD:N:Levi,Noa;TEL:0541234567;;'),
      ),
      contains('BEGIN:VCARD'),
    );
    expect(
      ContactQrScan.accept(const ZtScannedCode('https://example.com')),
      isNull,
    );
  });

  testWidgets('the scan page in Contacts\' words: a wrong code keeps scanning, a '
      'contact code comes back as vCard', (WidgetTester tester) async {
    final _Camera camera = _Camera();
    String? scanned = 'unset';
    await tester.pumpWidget(
      MaterialApp(
        theme: ZtTheme.light(),
        localizationsDelegates: const <LocalizationsDelegate<Object?>>[
          AppL10n.delegate,
          ...ZtLanguages.delegates,
        ],
        supportedLocales: ZtLanguages.supported,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async =>
                    scanned = await Navigator.of(context).push<String>(
                      MaterialPageRoute<String>(
                        builder: (BuildContext context) =>
                            ContactQrScan.page(context, scanView: camera.build),
                      ),
                    ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    // The app's words load first.
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Scan a contact QR code'), findsOneWidget);
    expect(
      find.text(
        'Point the camera at a contact QR code. It is read on this phone only.',
      ),
      findsOneWidget,
    );

    camera.read('https://example.com');
    await tester.pump();
    expect(find.text('That code is not a contact.'), findsOneWidget);
    expect(find.byKey(const Key('fake-camera')), findsOneWidget);

    camera.read(_vCard);
    await tester.pumpAndSettle();
    expect(scanned, _vCard);
    expect(find.text('Scan a contact QR code'), findsNothing);
  });

  testWidgets('a refused camera says how to allow it', (
    WidgetTester tester,
  ) async {
    final _Camera camera = _Camera();
    await tester.pumpWidget(
      MaterialApp(
        theme: ZtTheme.light(),
        localizationsDelegates: const <LocalizationsDelegate<Object?>>[
          AppL10n.delegate,
          ...ZtLanguages.delegates,
        ],
        supportedLocales: ZtLanguages.supported,
        home: Builder(
          builder: (BuildContext context) =>
              ContactQrScan.page(context, scanView: camera.build),
        ),
      ),
    );
    await tester.pumpAndSettle();
    camera.request!.onPermission(false);
    await tester.pump();
    expect(
      find.text(
        "Allow the camera for ZT Contacts in the phone's settings to scan a code.",
      ),
      findsOneWidget,
    );
  });
}

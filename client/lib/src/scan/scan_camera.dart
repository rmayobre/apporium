import 'package:flutter_zxing/scanner.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the camera until it reads a code. Null if the person leaves.
Future<String?> scanQrCode(BuildContext context) => Navigator.of(
  context,
  rootNavigator: true,
).push<String>(MaterialPageRoute(builder: (context) => const _Scanner()));

class _Scanner extends StatefulWidget {
  const _Scanner();

  @override
  State<_Scanner> createState() => _ScannerState();
}

class _ScannerState extends State<_Scanner> {
  bool _done = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Scan a QR code')),
    body: BarcodeScanner(
      onDetect: (capture) {
        if (_done || !mounted) return;
        _done = true;
        Navigator.pop(context, capture.barcode.text);
      },
    ),
  );
}

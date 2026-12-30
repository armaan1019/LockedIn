import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({super.key});

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  final MobileScannerController _controller = MobileScannerController();

  bool _hasScanned = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned || capture.barcodes.isEmpty) return;

    final barcode = capture.barcodes.first.rawValue;

    if (barcode != null && barcode.isNotEmpty) {
      _hasScanned = true;
      Navigator.pop(context, barcode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Barcode'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Define the scanning rectangle.
          final scanWindow = Rect.fromCenter(
            center: Offset(
              constraints.maxWidth / 2,
              constraints.maxHeight / 2,
            ),
            width: constraints.maxWidth * 0.85,
            height: 150,
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              // Camera preview and barcode detection.
              MobileScanner(
                controller: _controller,
                scanWindow: scanWindow,
                onDetect: _onDetect,
              ),

              // Visual scanning frame.
              ScanWindowOverlay(
                controller: _controller,
                scanWindow: scanWindow,
                borderColor: Theme.of(context).colorScheme.primary,
                borderWidth: 3,
                borderRadius: BorderRadius.circular(12),
                color: Colors.black54,
              ),

              // Instructions.
              Positioned(
                top: scanWindow.top - 55,
                left: 20,
                right: 20,
                child: const Text(
                  'Align the barcode inside the frame',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
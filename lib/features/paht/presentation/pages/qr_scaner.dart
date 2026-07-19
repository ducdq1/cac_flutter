import 'package:citizen_app/features/common/widgets/layouts/base_layout_widget.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:vibration/vibration.dart';

class QRSCaner extends StatefulWidget {
  @override
  _QRSCanerState createState() => _QRSCanerState();
}

class _QRSCanerState extends State<QRSCaner> {
  final MobileScannerController controller = MobileScannerController();
  bool isScanned = false;

  @override
  Widget build(BuildContext context) {
    return BaseLayoutWidget(
      title: 'Quét mã QR',
      body: Column(
        children: <Widget>[
          Expanded(
            flex: 5,
            child: MobileScanner(
              controller: controller,
              onDetect: _onDetect,
            ),
          ),
        ],
      ),
    );
  }

  void _onDetect(BarcodeCapture capture) async {
    try {
      if (isScanned) return;
      final barcodes = capture.barcodes;
      if (barcodes.isEmpty) return;
      final code = barcodes.first.rawValue;
      if (code == null) return;

      isScanned = true;
      await controller.stop();
      final hasVibrator = await Vibration.hasVibrator() ?? false;
      if (hasVibrator) {
        Vibration.vibrate(duration: 100, amplitude: 1);
      }
      Future.delayed(Duration(milliseconds: 1000), () {
        Navigator.of(context).pop(code);
      });
    } catch (e) {}
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

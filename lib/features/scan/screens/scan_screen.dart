import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/app_colors.dart';

enum ScanMode { assign, dismiss }

class ScanScreen extends StatefulWidget {
  final ScanMode mode;
  final String? expectedCode;

  const ScanScreen({
    super.key,
    this.mode = ScanMode.assign,
    this.expectedCode,
  });

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _controller = MobileScannerController();
  bool _scanned = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_scanned) return;
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null) return;

    if (widget.mode == ScanMode.dismiss) {
      if (code != widget.expectedCode) {
        _showWrongCodeFeedback();
        return;
      }
    }

    setState(() => _scanned = true);
    Navigator.pop(context, code);
  }

  void _showWrongCodeFeedback() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Código errado. Tente novamente.'),
        backgroundColor: AppColors.error,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDismiss = widget.mode == ScanMode.dismiss;
    return PopScope(
      canPop: !isDismiss,
      child: Scaffold(
        body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(isDismiss),
                const Spacer(),
                _buildOverlay(),
                const Spacer(),
                _buildBottomHint(isDismiss),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildTopBar(bool isDismiss) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.nightlight_round,
              color: AppColors.accent, size: 26),
          const SizedBox(width: 6),
          Text("Mora'e",
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: Colors.white)),
          const Spacer(),
          if (!isDismiss)
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
        ],
      ),
    );
  }

  Widget _buildOverlay() {
    return Container(
      width: 260,
      height: 260,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.accent, width: 2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Icon(Icons.qr_code_scanner,
          size: 80, color: AppColors.accent),
    );
  }

  Widget _buildBottomHint(bool isDismiss) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 48),
      child: Text(
        isDismiss
            ? 'Escaneie o QR code para dispensar o alarme'
            : 'Aponte a câmera para o QR code',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w500,
          shadows: [Shadow(blurRadius: 8, color: Colors.black)],
        ),
      ),
    );
  }
}

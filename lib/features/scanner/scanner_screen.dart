import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../shared/widgets/glass_scaffold.dart';

/// Scanner Screen - Scan medicine barcode or text
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  static const routeName = '/scanner';

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  int _selectedMode = 0; // 0: barcode, 1: text
  bool _hasCameraPermission = false;
  bool _checkingPermission = true;
  bool _isScanning = false;
  String? _lastDetectedCode;
  MobileScannerController? _scannerController;

  @override
  void initState() {
    super.initState();
    // Only check permission if this is a standalone route 
    // or if we are sure we want to prompt immediately.
    // Given this corresponds to a specific action, we check here.
    _checkCameraPermission();
  }

  @override
  void dispose() {
    _scannerController?.dispose();
    super.dispose();
  }

  Future<void> _checkCameraPermission() async {
    setState(() => _checkingPermission = true);
    
    final status = await Permission.camera.status;
    
    if (status.isGranted) {
      _initScanner();
      setState(() {
        _hasCameraPermission = true;
        _checkingPermission = false;
      });
    } else if (status.isDenied) {
      final result = await Permission.camera.request();
      if (result.isGranted) {
        _initScanner();
        setState(() {
          _hasCameraPermission = true;
          _checkingPermission = false;
        });
      } else {
        setState(() {
          _hasCameraPermission = false;
          _checkingPermission = false;
        });
      }
    } else {
      setState(() {
        _hasCameraPermission = false;
        _checkingPermission = false;
      });
    }
  }

  void _initScanner() {
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  void _onBarcodeDetected(BarcodeCapture capture) {
    if (!_isScanning) return;
    
    for (final barcode in capture.barcodes) {
      final rawValue = barcode.rawValue;
      if (rawValue != null && rawValue.isNotEmpty) {
        setState(() {
          _lastDetectedCode = rawValue;
          _isScanning = false;
        });
        _scannerController?.stop();
        
        // Navigate to add medicine with detected code
        _navigateToAddMedicine(rawValue);
        break;
      }
    }
  }

  void _navigateToAddMedicine(String detectedText) {
    Navigator.of(context).pushNamed(
      '/add-medicine',
      arguments: {'scannedName': detectedText},
    );
  }

  void _startScanning() {
    setState(() {
      _isScanning = true;
      _lastDetectedCode = null;
    });
    _scannerController?.start();
  }

  void _stopScanning() {
    setState(() => _isScanning = false);
    _scannerController?.stop();
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;

    return GlassScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          copy.scannerTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_scannerController != null)
            ValueListenableBuilder(
              valueListenable: _scannerController!,
              builder: (context, state, child) {
                final isTorchOn = state.torchState == TorchState.on;
                return IconButton(
                  icon: Icon(
                    isTorchOn ? Icons.flash_on : Icons.flash_off,
                    color: isTorchOn ? electricCyan : textColor,
                  ),
                  onPressed: () => _scannerController?.toggleTorch(),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Mode selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _ModeButton(
                    label: copy.scannerBarcode,
                    icon: Icons.qr_code_scanner,
                    isSelected: _selectedMode == 0,
                    onTap: () => setState(() => _selectedMode = 0),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ModeButton(
                    label: copy.scannerText, // Relabel in arb or here if needed
                    icon: Icons.auto_graph,
                    isSelected: _selectedMode == 1,
                    onTap: () {
                      setState(() => _selectedMode = 1);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Visual text recognition coming soon. Use Barcode for now.')),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // Camera preview area
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(20),
              ),
              child: _buildCameraContent(copy),
            ),
          ),
          
          // Bottom controls
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Scan button
                  if (_hasCameraPermission && !_checkingPermission)
                    FilledButton.icon(
                      onPressed: _isScanning ? _stopScanning : _startScanning,
                      icon: Icon(_isScanning ? Icons.stop : Icons.camera_alt),
                      label: Text(_isScanning ? copy.scannerStopScanning : copy.scannerStartScanning),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        backgroundColor: _isScanning ? Colors.red : null,
                      ),
                    ),
                  const SizedBox(height: 12),
                  // Manual add button
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushNamed('/add-medicine');
                    },
                    icon: const Icon(Icons.edit),
                    label: Text(copy.scannerManual),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraContent(AppLocalizations copy) {
    if (_checkingPermission) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!_hasCameraPermission) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt, size: 64, color: electricCyan),
            const SizedBox(height: 16),
            Text(
              copy.permissionCameraRequired,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _checkCameraPermission,
              child: Text(copy.scanCabinetGrant),
            ),
          ],
        ),
      );
    }

    if (_scannerController != null && _isScanning) {
      return Stack(
        children: [
          MobileScanner(
            controller: _scannerController!,
            onDetect: _onBarcodeDetected,
          ),
          // Scanning overlay
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: electricCyan, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          // Scanning indicator
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  copy.scanCabinetScanning,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Idle state
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _selectedMode == 0 ? Icons.qr_code_scanner : Icons.document_scanner,
            size: 80,
            color: Colors.white.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            copy.scannerCameraHint,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
            textAlign: TextAlign.center,
          ),
          if (_lastDetectedCode != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: electricCyan.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _lastDetectedCode!,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected 
              ? theme.colorScheme.primary.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected 
                ? theme.colorScheme.primary 
                : Colors.grey.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? theme.colorScheme.primary : Colors.grey),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? theme.colorScheme.primary : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

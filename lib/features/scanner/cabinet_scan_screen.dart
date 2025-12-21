import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../data/data.dart';
import '../../data/services/medicine_extractor.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../theme/app_colors.dart';

/// Detected medicine item from cabinet scan
class DetectedMedicine {
  final String text;
  final String? ingredient;
  final String? strength;
  final double confidence;
  bool isSelected;

  DetectedMedicine({
    required this.text,
    this.ingredient,
    this.strength,
    this.confidence = 0.8,
    this.isSelected = true,
  });

  DetectedMedicine copyWith({bool? isSelected}) {
    return DetectedMedicine(
      text: text,
      ingredient: ingredient,
      strength: strength,
      confidence: confidence,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

/// Cabinet Scan Screen - Scan entire medicine cabinet using OCR
/// Detects multiple medicine boxes and allows batch adding to inventory
class CabinetScanScreen extends StatefulWidget {
  const CabinetScanScreen({super.key});

  static const routeName = '/cabinet-scan';

  @override
  State<CabinetScanScreen> createState() => _CabinetScanScreenState();
}

class _CabinetScanScreenState extends State<CabinetScanScreen> {
  List<DetectedMedicine> _detectedMedicines = [];
  bool _isScanning = true;
  bool _scanComplete = false;
  bool _hasCameraPermission = false;
  bool _checkingPermission = true;
  MobileScannerController? _scannerController;
  final Set<String> _detectedTexts = {}; // For deduplication
  final _extractor = MedicineExtractor();

  @override
  void initState() {
    super.initState();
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

  void _onTextDetected(List<String> texts) {
    if (!_isScanning || texts.isEmpty) return;

    final medicines = texts
        .where((t) => t.length >= 3 && t.length <= 40)
        .where((t) => !t.split('').every((c) => int.tryParse(c) != null))
        .toSet()
        .take(15)
        .map((t) => DetectedMedicine(text: t))
        .toList();

    if (medicines.isNotEmpty) {
      setState(() {
        _detectedMedicines = medicines;
        _isScanning = false;
        _scanComplete = true;
      });
    }
  }

  Future<void> _processDetectedTexts() async {
    if (_detectedTexts.isEmpty) return;

    final extractedList = await _extractor.extract(_detectedTexts.toList());
    
    if (mounted) {
      setState(() {
        _detectedMedicines = extractedList.map((e) {
          final label = e.matchedName ?? e.rawText;
          return DetectedMedicine(
            text: label,
            ingredient: e.ingredient,
            strength: e.strength,
            confidence: e.confidence,
            isSelected: e.confidence >= 0.5, // Auto-select high confidence ones
          );
        }).toList();
        _scanComplete = _detectedMedicines.isNotEmpty;
      });
    }
  }

  void _rescan() {
    _detectedTexts.clear();
    _scannerController?.start();
    setState(() {
      _isScanning = true;
      _scanComplete = false;
      _detectedMedicines = [];
    });
  }

  void _toggleMedicine(DetectedMedicine medicine) {
    setState(() {
      _detectedMedicines = _detectedMedicines.map((m) {
        if (m.text == medicine.text) {
          return m.copyWith(isSelected: !m.isSelected);
        }
        return m;
      }).toList();
    });
  }

  Future<void> _addSelectedMedicines() async {
    final selected = _detectedMedicines
        .where((m) => m.isSelected)
        .toList();
    
    if (selected.isEmpty) return;
    
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final medicineRepo = MedicineRepository();
      final drugService = DrugReferenceService();
      final cabinetRepo = CabinetRepository();
      
      // Get default cabinet
      final defaultCabinet = await cabinetRepo.getDefault();
      
      final db = await AppDatabase.instance.database;
      int savedCount = 0;
      
      await db.transaction((txn) async {
        for (final det in selected) {
          // Try to find matching monograph
          final monograph = await drugService.getMonographByIngredient(det.text);
          
          // Create medicine entry
          final medicineMap = {
            'name': det.text,
            'brandName': null,
            'form': 'Unknown',
            'strength': null,
            'groupId': 'general',
            'monographId': monograph?.id,
            'isPrescription': 0,
            'isForChildren': 0,
            'notes': 'Added via cabinet scan',
          };
          
          final medicineId = await txn.insert('medicines', medicineMap);
          
          // Create inventory entry if cabinet exists
          if (defaultCabinet != null && medicineId > 0) {
            final inventoryMap = {
              'medicineId': medicineId,
              'cabinetId': defaultCabinet.id,
              'quantity': 1.0,
              'unit': 'box',
              'expiryDate': DateTime.now().add(const Duration(days: 365)).toIso8601String(),
              'locationNote': 'Scanned cabinet item',
            };
            await txn.insert('inventory_items', inventoryMap);
          }
          
          savedCount++;
        }
      });

      
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added $savedCount medicines to cabinet'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.pop(context, selected.map((m) => m.text).toList());
      }
    } catch (e) {
      debugPrint('Error saving medicines: $e');
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkTheme ? Colors.white : Colors.black;

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          copy.scanCabinetTitle,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          if (!_hasCameraPermission)
            _buildPermissionDenied(copy, isDarkTheme)
          else ...[
            // Camera preview area
            Expanded(
              flex: 6,
              child: _buildCameraPreview(copy, isDarkTheme),
            ),
            // Detected medicines list
            Expanded(
              flex: 4,
              child: _buildResultsList(copy, isDarkTheme, textColor),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPermissionDenied(AppLocalizations copy, bool isDarkTheme) {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.camera_alt,
              size: 64,
              color: electricCyan,
            ),
            const SizedBox(height: 16),
            Text(
              copy.scanCabinetPermission,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _checkCameraPermission,
              child: Text(copy.scanCabinetGrant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPreview(AppLocalizations copy, bool isDarkTheme) {
    return Stack(
      children: [
        // Live camera preview with MobileScanner
        if (_scannerController != null && !_scanComplete)
          MobileScanner(
            controller: _scannerController!,
            onDetect: (capture) {
              if (!_isScanning || _scanComplete) return;
              
              final barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                final rawValue = barcode.rawValue;
                if (rawValue != null && 
                    rawValue.length >= 3 && 
                    rawValue.length <= 50 &&
                    !_detectedTexts.contains(rawValue)) {
                  _detectedTexts.add(rawValue);
                }
              }
              
              // Process after gathering some results
              if (_detectedTexts.length >= 3 || 
                  (_detectedTexts.isNotEmpty && !_isScanning)) {
                _processDetectedTexts();
              }
            },
          )
        else
          Container(
            color: Colors.black87,
            child: Center(
              child: Text(
                _scanComplete ? copy.scanCabinetDetected(_detectedMedicines.length) : 'Ready to scan',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
            ),
          ),
        // Scanning overlay
        if (_isScanning)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: electricCyan,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    copy.scanCabinetScanning,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        if (_isScanning && _detectedTexts.isNotEmpty)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Center(
              child: ElevatedButton.icon(
                onPressed: () => setState(() => _isScanning = false),
                icon: const Icon(Icons.check),
                label: const Text('Finish Scan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: electricCyan,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildResultsList(AppLocalizations copy, bool isDarkTheme, Color textColor) {
    final selectedCount = _detectedMedicines.where((m) => m.isSelected).length;

    return Container(
      color: isDarkTheme ? Colors.black.withValues(alpha: 0.8) : Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                copy.scanCabinetDetected(selectedCount),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: textColor,
                ),
              ),
              if (_scanComplete)
                TextButton.icon(
                  onPressed: _rescan,
                  icon: const Icon(Icons.refresh),
                  label: Text(copy.scanCabinetRescan),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // Medicine list
          Expanded(
            child: _detectedMedicines.isEmpty && !_isScanning
                ? Center(
                    child: Text(
                      copy.scanCabinetNoResults,
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.separated(
                    itemCount: _detectedMedicines.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final medicine = _detectedMedicines[index];
                      return _DetectedMedicineItem(
                        medicine: medicine,
                        onToggle: () => _toggleMedicine(medicine),
                        isDarkTheme: isDarkTheme,
                      );
                    },
                  ),
          ),
          const SizedBox(height: 8),
          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(copy.dialogCancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: selectedCount > 0 ? _addSelectedMedicines : null,
                  icon: const Icon(Icons.add),
                  label: Text(copy.scanCabinetAdd),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetectedMedicineItem extends StatelessWidget {
  const _DetectedMedicineItem({
    required this.medicine,
    required this.onToggle,
    required this.isDarkTheme,
  });

  final DetectedMedicine medicine;
  final VoidCallback onToggle;
  final bool isDarkTheme;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: medicine.isSelected
              ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
              : Colors.transparent,
          border: Border.all(
            color: medicine.isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.withOpacity(0.3),
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Checkbox(
              value: medicine.isSelected,
              onChanged: (_) => onToggle(),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicine.text,
                    style: TextStyle(
                      color: isDarkTheme ? Colors.white : Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (medicine.strength != null || medicine.confidence > 0)
                    Text(
                      '${medicine.strength ?? ''} ${medicine.confidence > 0 ? '(${(medicine.confidence * 100).round()}% match)' : ''}',
                      style: TextStyle(
                        fontSize: 11,
                        color: (isDarkTheme ? Colors.white70 : Colors.black54),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

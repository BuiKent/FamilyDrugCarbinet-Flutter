import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/ocr/prescription_parser.dart' as core_parser;
import '../../core/ocr/prescription_dictionary.dart';
import '../../core/ocr/drug_matcher.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/data.dart';
import '../../data/repositories/parsed_drug_repository.dart';
// Removed old services: medicine_extractor.dart, prescription_parser.dart
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../shared/widgets/drug_suggestion_dialog.dart';
import '../../theme/app_colors.dart';
import 'prescription_review_screen.dart';

/// Scanning mode for the vision engine
enum VisionMode { medicine, prescription }

/// Detected medicine item from cabinet scan
class DetectedMedicine {
  final String text;
  final String? ingredient;
  final String? strength;
  final String? company;
  final double confidence;
  bool isSelected;

  DetectedMedicine({
    required this.text,
    this.ingredient,
    this.strength,
    this.company,
    this.confidence = 0.8,
    this.isSelected = true,
  });

  DetectedMedicine copyWith({bool? isSelected}) {
    return DetectedMedicine(
      text: text,
      ingredient: ingredient,
      strength: strength,
      company: company,
      confidence: confidence,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

/// Cabinet Scan Screen - Scan entire medicine cabinet or prescriptions using OCR
class CabinetScanScreen extends StatefulWidget {
  final bool isActive;
  final VoidCallback? onBack;
  const CabinetScanScreen({super.key, this.isActive = true, this.onBack});

  static const routeName = '/cabinet-scan';

  @override
  State<CabinetScanScreen> createState() => _CabinetScanScreenState();
}

class _CabinetScanScreenState extends State<CabinetScanScreen> with WidgetsBindingObserver {
  final core_parser.PrescriptionParser _parser = core_parser.PrescriptionParser();
  VisionMode _mode = VisionMode.medicine;
  List<DetectedMedicine> _detectedMedicines = [];
  core_parser.PrescriptionParseResult? _parseResult;
  
  bool _isScanning = false;
  bool _scanComplete = false;
  bool _hasCameraPermission = false;
  bool _checkingPermission = false; // Start as false so didUpdateWidget can trigger it
  
  MobileScannerController? _scannerController;
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  final _imagePicker = ImagePicker();
  final Set<String> _detectedTexts = {};
  String? _cameraError;
  
  // Real-time OCR state
  String? _liveDetectedText;
  bool _isProcessingFrame = false;
  DateTime? _lastFrameProcessed;
  
  // Multi-page prescription scanning
  List<String> _capturedPages = [];
  bool _isMultiPageMode = false;
  
  // In-app high-quality capture
  bool _captureNextFrame = false;
  InputImage? _lastCapturedFrame;
  
  // Smart cache repository
  final ParsedDrugRepository _drugRepository = ParsedDrugRepository();

  @override
  void initState() {
    super.initState();
    debugPrint('📸 [CabinetScanScreen] initState');
    WidgetsBinding.instance.addObserver(this);
    
    // Pre-initialize scanner controller for faster camera startup
    _initScanner();
    
    // Check permission immediately IF started as active, otherwise wait for didUpdateWidget
    if (widget.isActive) {
      _checkCameraPermission();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_hasCameraPermission && _scannerController != null && widget.isActive) {
      if (state == AppLifecycleState.resumed) {
        debugPrint('📸 [CabinetScanScreen] App resumed, starting camera...');
        _scannerController?.start().catchError((e) {
          if (mounted) setState(() => _cameraError = e.toString());
        });
      } else if (state == AppLifecycleState.paused) {
        debugPrint('📸 [CabinetScanScreen] App paused, stopping camera...');
        _scannerController?.stop();
      }
    }
  }

  @override
  void didUpdateWidget(CabinetScanScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    debugPrint('📸 [CabinetScanScreen] didUpdateWidget: isActive ${oldWidget.isActive} -> ${widget.isActive}');
    
    if (widget.isActive && !oldWidget.isActive) {
      if (!_hasCameraPermission && !_checkingPermission) {
        debugPrint('📸 [CabinetScanScreen] Tab became active, requesting permission...');
        _checkCameraPermission();
      } else if (_hasCameraPermission && _scannerController != null) {
        debugPrint('📸 [CabinetScanScreen] Starting camera...');
        _scannerController!.start().then((_) {
          debugPrint('📸 [CabinetScanScreen] Camera started successfully');
        }).catchError((e) {
          debugPrint('📸 [CabinetScanScreen] Failed to start camera: $e');
        });
      }
    } else if (!widget.isActive && oldWidget.isActive) {
      if (_hasCameraPermission && _scannerController != null) {
        debugPrint('📸 [CabinetScanScreen] Stopping camera (deferred)...');
        // Defer stop to next frame to avoid blocking UI during tab transition
        Future.delayed(const Duration(milliseconds: 100), () {
          if (!mounted) return;
          _scannerController?.stop().then((_) {
            debugPrint('📸 [CabinetScanScreen] Camera stopped successfully');
          }).catchError((e) {
            debugPrint('📸 [CabinetScanScreen] Failed to stop camera: $e');
          });
        });
      }
    }
  }

  @override
  void dispose() {
    debugPrint('📸 [CabinetScanScreen] dispose');
    WidgetsBinding.instance.removeObserver(this);
    _scannerController?.stop();
    _scannerController?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _checkCameraPermission() async {
    if (_checkingPermission) return;
    setState(() => _checkingPermission = true);
    
    try {
      final status = await Permission.camera.status;
      debugPrint('📸 [CabinetScanScreen] Current camera status: $status');
      
      if (status.isGranted) {
        _onPermissionGranted();
      } else if (status.isPermanentlyDenied) {
        // User permanently denied, show settings dialog
        if (mounted) {
          setState(() {
            _hasCameraPermission = false;
            _checkingPermission = false;
          });
          _showSettingsDialog();
        }
      } else {
        final result = await Permission.camera.request();
        debugPrint('📸 [CabinetScanScreen] Request camera result: $result');
        if (result.isGranted) {
          _onPermissionGranted();
        } else {
          if (mounted) {
            setState(() {
              _hasCameraPermission = false;
              _checkingPermission = false;
            });
          }
        }
      }
    } catch (e) {
      debugPrint('📸 [CabinetScanScreen] Permission error: $e');
      if (mounted) setState(() => _checkingPermission = false);
    }
  }

  void _onPermissionGranted() {
    if (!mounted) return;
    _initScanner();
    setState(() {
      _hasCameraPermission = true;
      _checkingPermission = false;
    });
    
    // Auto-start if widget is active
    if (widget.isActive && _scannerController != null) {
      debugPrint('📸 [CabinetScanScreen] Permission granted, starting camera auto...');
      _scannerController?.start();
    }
  }

  void _initScanner() {
    if (_scannerController != null) return;
    debugPrint('📸 [CabinetScanScreen] Initializing scanner controller');
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
      autoStart: false, // We control start/stop manually
      returnImage: true, // Enable image return for real-time OCR
    );
  }

  /// Process camera frame for real-time OCR (Medicine mode only)
  Future<void> _processRealtimeFrame(BarcodeCapture capture) async {
    final imageBytes = capture.image;
    if (imageBytes == null) return;
    
    // Store frame if in-app capture is requested
    if (_captureNextFrame && _lastCapturedFrame == null) {
      _lastCapturedFrame = InputImage.fromBytes(
        bytes: imageBytes,
        metadata: InputImageMetadata(
          size: const Size(720, 1280),
          rotation: InputImageRotation.rotation0deg,
          format: InputImageFormat.nv21,
          bytesPerRow: 720,
        ),
      );
      debugPrint('📸 [CabinetScanScreen] Frame captured for in-app processing');
      return; // Don't process for real-time OCR
    }
    
    // Only process in Medicine mode
    if (_mode != VisionMode.medicine) return;
    
    // Skip if already processing or scan is complete
    if (_isProcessingFrame || _scanComplete) return;
    
    // Rate limit: process max 2 frames per second
    final now = DateTime.now();
    if (_lastFrameProcessed != null && 
        now.difference(_lastFrameProcessed!).inMilliseconds < 500) {
      return;
    }
    
    _isProcessingFrame = true;
    _lastFrameProcessed = now;
    
    try {
      // mobile_scanner returns JPEG bytes, use default dimensions
      // ML Kit can handle various image sizes
      final inputImage = InputImage.fromBytes(
        bytes: imageBytes,
        metadata: InputImageMetadata(
          size: const Size(720, 1280), // Default portrait resolution
          rotation: InputImageRotation.rotation0deg,
          format: InputImageFormat.nv21,
          bytesPerRow: 720,
        ),
      );
      
      final recognizedText = await _textRecognizer.processImage(inputImage);
      final text = recognizedText.text;
      
      if (text.length > 3 && mounted) {
        // Extract the most prominent line (likely medicine name)
        final lines = text.split('\n').where((l) => l.trim().length > 2).toList();
        if (lines.isNotEmpty) {
          setState(() {
            _liveDetectedText = lines.first.trim();
          });
          debugPrint('📸 [CabinetScanScreen] Live OCR: $_liveDetectedText');
        }
      }
    } catch (e) {
      debugPrint('📸 [CabinetScanScreen] Real-time OCR error: $e');
    } finally {
      _isProcessingFrame = false;
    }
  }

  /// Confirm current live detected text as a medicine
  void _confirmLiveDetection() {
    if (_liveDetectedText == null || _liveDetectedText!.isEmpty) return;
    
    // Haptic feedback on medicine added
    HapticFeedback.mediumImpact();
    
    setState(() {
      _detectedMedicines.add(DetectedMedicine(
        text: _liveDetectedText!,
        confidence: 0.85,
        isSelected: true,
      ));
      _liveDetectedText = null;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added: ${_detectedMedicines.last.text}'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  /// In-app high-quality capture using mobile_scanner 7.x API
  Future<void> _captureInApp() async {
    if (_scannerController == null) {
      debugPrint("📸 [CabinetScanScreen] ❌ Scanner controller is null");
      return;
    }
    
    setState(() => _isScanning = true);
    debugPrint("📸 [CabinetScanScreen] 🎬 Starting in-app capture...");
    debugPrint("📸 [CabinetScanScreen] 📊 Mode: $_mode");
    debugPrint("📸 [CabinetScanScreen] 📊 Scanner active: ${_scannerController != null}");

    try {
      // IMPORTANT: In mobile_scanner 7.x, we need to use the onDetect callback
      // to get frames with image data. We'll set a flag and wait for next frame.
      debugPrint("📸 [CabinetScanScreen] 🔄 Setting capture flag...");
      _captureNextFrame = true;
      
      // Wait for the next frame to be captured via onDetect callback
      debugPrint("📸 [CabinetScanScreen] ⏳ Waiting for next frame (500ms)...");
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (_lastCapturedFrame != null) {
        debugPrint("📸 [CabinetScanScreen] ✅ Frame captured successfully!");
        debugPrint("📸 [CabinetScanScreen] 🔍 Processing with ML Kit...");
        
        final inputImage = _lastCapturedFrame!;
        final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
        
        final List<String> lines = [];
        for (TextBlock block in recognizedText.blocks) {
          for (TextLine line in block.lines) {
            lines.add(line.text);
          }
        }

        debugPrint("📸 [CabinetScanScreen] 📝 Detected ${lines.length} lines of text");
        if (lines.isNotEmpty) {
          debugPrint("📸 [CabinetScanScreen] 📄 First line: ${lines.first}");
        }
        
        _detectedTexts.clear();
        _detectedTexts.addAll(lines);
        
        debugPrint("📸 [CabinetScanScreen] 🧠 Processing detected texts...");
        await _processDetectedTexts();
        _lastCapturedFrame = null;
        debugPrint("📸 [CabinetScanScreen] ✅ In-app capture completed successfully!");
      } else {
        debugPrint("📸 [CabinetScanScreen] ❌ Failed to capture frame - _lastCapturedFrame is null");
        debugPrint("📸 [CabinetScanScreen] 💡 This means onDetect callback didn't provide image data");
        debugPrint("📸 [CabinetScanScreen] 💡 Falling back to system camera...");
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Không thể chụp trong app, sử dụng camera hệ thống..."),
              duration: Duration(seconds: 2),
            ),
          );
        }
        
        // Fallback to system camera
        await _captureAndScan();
      }
    } catch (e, stackTrace) {
      debugPrint("📸 [CabinetScanScreen] ❌ In-app capture error: $e");
      debugPrint("📸 [CabinetScanScreen] 📚 Stack trace: $stackTrace");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi chụp ảnh: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      _captureNextFrame = false;
      if (mounted) setState(() => _isScanning = false);
      debugPrint("📸 [CabinetScanScreen] 🏁 Capture process finished");
    }
  }

  /// Legacy method using ImagePicker (system camera)
  Future<void> _captureAndScan() async {
    setState(() => _isScanning = true);
    
    // Crucial: Stop existing scanner before launching system camera to avoid resource conflict
    await _scannerController?.stop();
    debugPrint("📸 [CabinetScanScreen] Scanner stopped for system camera");

    try {
      // Use ImagePicker for high-quality capture (better for OCR than video frames)
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 2000,
        maxHeight: 2000,
        imageQuality: 90,
      );

      if (photo == null) {
        setState(() => _isScanning = false);
        // Restart scanner if cancelled
        if (widget.isActive && !_scanComplete) {
          _scannerController?.start();
        }
        return;
      }

      final inputImage = InputImage.fromFilePath(photo.path);
      debugPrint("📸 [CabinetScanScreen] Running ML Kit Text Recognition...");
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      final List<String> lines = [];
      for (TextBlock block in recognizedText.blocks) {
        for (TextLine line in block.lines) {
          lines.add(line.text);
        }
      }

      debugPrint("📸 [CabinetScanScreen] Detected ${lines.length} lines of text");
      _detectedTexts.clear();
      _detectedTexts.addAll(lines);
      
      await _processDetectedTexts();
    } catch (e) {
      debugPrint("📸 [CabinetScanScreen] OCR Error: $e");
      if (mounted) {
        // Haptic feedback on error
        HapticFeedback.heavyImpact();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi nhận diện: $e"), backgroundColor: Colors.red),
        );
      }
      // Restart scanner on error
      if (widget.isActive && !_scanComplete) {
        _scannerController?.start();
      }
    } finally {
      _initScanner(); // Ensure scanner exists
      // Restart scanner
      if (widget.isActive && !_scanComplete) {
        _scannerController?.start().catchError((e) {
          if (mounted) setState(() => _cameraError = e.toString());
        });
      }
      if (mounted) setState(() => _isScanning = false);
    }
  }

  Future<void> _processDetectedTexts() async {
    if (_detectedTexts.isEmpty) return;
    
    final fullText = _detectedTexts.join("\n");
    debugPrint("📸 [CabinetScanScreen] Processing detected text: \n$fullText");

    // SMART CACHE: Try quick lookup first for Medicine mode
    if (_mode == VisionMode.medicine && _detectedTexts.length == 1) {
      final cachedMed = await _drugRepository.quickLookup(_detectedTexts.first);
      if (cachedMed != null) {
        debugPrint("📸 [CabinetScanScreen] ✨ Cache HIT! Using cached result for: ${cachedMed.name}");
        
        // Haptic feedback for instant result
        HapticFeedback.lightImpact();
        
        if (mounted) {
          setState(() {
            _detectedMedicines = [
              DetectedMedicine(
                text: cachedMed.name,
                ingredient: cachedMed.activeIngredient,
                strength: cachedMed.strength,
                confidence: cachedMed.confidence,
                isSelected: true,
              )
            ];
            _scanComplete = true;
            _isScanning = false;
          });
        }
        return; // Skip expensive parsing!
      }
      debugPrint("📸 [CabinetScanScreen] Cache MISS. Proceeding with full parse...");
    }

    // Use the NEW superior engine
    final result = core_parser.PrescriptionParser.parse(fullText);
    
    // SMART SUGGESTIONS: Check if confidence is low and show suggestions
    if (_mode == VisionMode.medicine && 
        result.medications.isNotEmpty && 
        result.medications.first.confidence < 0.7) {
      
      final lowConfidenceMed = result.medications.first;
      final suggestions = await _drugRepository.findSimilarDrugs(
        lowConfidenceMed.name,
        threshold: 0.75,
        limit: 3,
      );
      
      if (suggestions.isNotEmpty && mounted) {
        // Show suggestion dialog
        final selected = await showDialog<core_parser.ParsedMedication>(
          context: context,
          builder: (context) => DrugSuggestionDialog(
            ocrText: lowConfidenceMed.name,
            suggestions: suggestions,
            ocrConfidence: lowConfidenceMed.confidence,
          ),
        );
        
        if (selected != null) {
          // User selected a suggestion - use it!
          debugPrint("📸 [CabinetScanScreen] User selected suggestion: ${selected.name}");
          
          // Confirm in database to improve accuracy
          await _drugRepository.confirmParsedDrug(selected.name);
          
          // Haptic feedback
          HapticFeedback.mediumImpact();
          
          if (mounted) {
            setState(() {
              _detectedMedicines = [
                DetectedMedicine(
                  text: selected.name,
                  ingredient: selected.activeIngredient,
                  strength: selected.strength,
                  confidence: 1.0, // User confirmed = 100% confidence
                  isSelected: true,
                )
              ];
              _scanComplete = true;
              _isScanning = false;
            });
          }
          return; // Skip normal processing
        }
      }
    }
    
    // Save parsed medications to learning database
    for (final med in result.medications) {
      await _drugRepository.upsertParsedDrug(med, rawText: fullText);
    }
    
    if (mounted) {
      // Haptic feedback on successful scan
      HapticFeedback.lightImpact();
      
      setState(() {
        _parseResult = core_parser.PrescriptionParseResult(
          prescription: result,
          warnings: [], // Core parse doesn't return result wrapper with warnings yet in simple parse call
          overallConfidence: 0.8,
        );
        
        // Map ParsedMedication to UI DetectedMedicine
        _detectedMedicines = result.medications.map((m) {
          return DetectedMedicine(
            text: m.name,
            ingredient: m.activeIngredient,
            strength: m.strength,
            confidence: m.confidence,
            isSelected: m.confidence >= 0.5,
          );
        }).toList();
        
        _scanComplete = true;
        _isScanning = false;
      });
    }
  }

  /// Show dialog to redirect user to app settings for permission
  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera Permission Required'),
        content: const Text(
          'Camera permission is required to scan medicines and prescriptions. '
          'Please enable it in your device settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  /// Navigate to the full prescription review screen
  void _navigateToReview(core_parser.ParsedPrescription prescription) {
    Navigator.pushNamed(
      context,
      PrescriptionReviewScreen.routeName,
      arguments: {'prescription': prescription},
    );
  }

  void _rescan() {
    _detectedTexts.clear();
    _parseResult = null;
    _cameraError = null;
    _capturedPages.clear();
    _isMultiPageMode = false;
    _scannerController?.start();
    setState(() {
      _isScanning = false;
      _scanComplete = false;
      _detectedMedicines = [];
    });
  }

  /// Start multi-page mode for prescription scanning
  void _startMultiPageMode() {
    setState(() {
      _isMultiPageMode = true;
      _capturedPages.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Multi-page mode: Capture each page, then tap "Done" when finished'),
        duration: Duration(seconds: 3),
      ),
    );
  }

  /// Add current page to multi-page collection
  Future<void> _capturePageForMultiPage() async {
    setState(() => _isScanning = true);
    await _scannerController?.stop();
    
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 2000,
        maxHeight: 2000,
        imageQuality: 90,
      );

      if (photo == null) {
        setState(() => _isScanning = false);
        _scannerController?.start();
        return;
      }

      final inputImage = InputImage.fromFilePath(photo.path);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      final List<String> lines = [];
      for (TextBlock block in recognizedText.blocks) {
        for (TextLine line in block.lines) {
          lines.add(line.text);
        }
      }
      
      final pageText = lines.join('\n');
      setState(() {
        _capturedPages.add(pageText);
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Page ${_capturedPages.length} captured. Tap "Add Page" for more or "Done" to finish.'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      debugPrint('📸 [CabinetScanScreen] Multi-page capture error: $e');
    } finally {
      _scannerController?.start();
      if (mounted) setState(() => _isScanning = false);
    }
  }

  /// Finish multi-page scanning and process all pages
  Future<void> _finishMultiPageScan() async {
    if (_capturedPages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No pages captured'), backgroundColor: Colors.orange),
      );
      return;
    }
    
    setState(() => _isScanning = true);
    
    try {
      final result = core_parser.PrescriptionParser.parseFromPages(_capturedPages);
      
      setState(() {
        _parseResult = result;
        _detectedMedicines = result.prescription.medications.map((m) {
          return DetectedMedicine(
            text: m.name,
            ingredient: m.activeIngredient,
            strength: m.strength,
            company: null,
            confidence: m.confidence,
            isSelected: true,
          );
        }).toList();
        _scanComplete = true;
        _isMultiPageMode = false;
      });
    } catch (e) {
      debugPrint('📸 [CabinetScanScreen] Multi-page parse error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error parsing: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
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
    final selected = _detectedMedicines.where((m) => m.isSelected).toList();
    if (selected.isEmpty) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final drugService = DrugReferenceService();
      final cabinetRepo = CabinetRepository();
      final defaultCabinet = await cabinetRepo.getDefault();
      
      final db = await AppDatabase.instance.database;
      int savedCount = 0;
      
      await db.transaction((txn) async {
        for (final det in selected) {
          final monograph = await drugService.getMonographByIngredient(det.text);
          final medicineMap = {
            'name': det.text,
            'brandName': null,
            'form': 'Unknown',
            'strength': det.strength,
            'groupId': 'general',
            'monographId': monograph?.id,
            'isPrescription': _mode == VisionMode.prescription ? 1 : 0,
            'isForChildren': 0,
            'notes': 'Added via Scan (${_mode.name})' + (det.company != null ? ' - Co: ${det.company}' : ''),
          };
          final medicineId = await txn.insert('medicines', medicineMap);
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
        Navigator.pop(context); // Pop the progress dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added $savedCount medicines'), backgroundColor: Colors.green),
        );
        
        // Go back to Home tab instead of popping the screen
        if (widget.onBack != null) {
          widget.onBack!();
        } else if (Navigator.canPop(context)) {
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return GlassScaffold(
      appBar: AppBar(
        title: Text(copy.navScan, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor), 
          onPressed: () {
            if (widget.onBack != null) {
              widget.onBack!();
            } else if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          }
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (!_scanComplete)
            _buildModeToggle(copy, textColor),
        ],
      ),
      body: Column(
        children: [
          if (!_hasCameraPermission)
            _buildPermissionDenied(copy, isDark)
          else ...[
            Expanded(flex: 5, child: _buildCameraPreview(copy, isDark)),
            Expanded(flex: 5, child: _buildResultsArea(copy, isDark, textColor)),
          ],
        ],
      ),
    );
  }

  Widget _buildModeToggle(AppLocalizations copy, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: SegmentedButton<VisionMode>(
        segments: [
          ButtonSegment(value: VisionMode.medicine, label: Text(copy.scanModeMedicine), icon: const Icon(Icons.medication)),
          ButtonSegment(value: VisionMode.prescription, label: Text(copy.scanModePrescription), icon: const Icon(Icons.description)),
        ],
        selected: {_mode},
        onSelectionChanged: (val) => setState(() {
          _mode = val.first;
          _detectedTexts.clear();
        }),
      ),
    );
  }

  Widget _buildPermissionDenied(AppLocalizations copy, bool isDark) {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt, size: 64, color: electricCyan),
            const SizedBox(height: 16),
            Text(copy.scanCabinetPermission, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _checkCameraPermission, child: Text(copy.scanCabinetGrant)),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPreview(AppLocalizations copy, bool isDark) {
    return Stack(
      children: [
        // Only render MobileScanner when screen is active to avoid background resource usage
        if (_scannerController != null && !_scanComplete && widget.isActive)
          MobileScanner(
            key: const ValueKey('scanner_view'), // Ensure fresh platform view
            controller: _scannerController!,
            onDetect: (capture) async {
              debugPrint('📸 [onDetect] 🎬 Frame detected!');
              debugPrint('📸 [onDetect] 📊 Image available: ${capture.image != null}');
              debugPrint('📸 [onDetect] 📊 Barcodes: ${capture.barcodes.length}');
              debugPrint('📸 [onDetect] 📊 Capture flag: $_captureNextFrame');
              
              // Store frame for in-app capture if requested
              if (_captureNextFrame && capture.image != null) {
                try {
                  debugPrint('📸 [onDetect] ✅ Capturing frame for in-app OCR...');
                  
                  final imageBytes = capture.image!;
                  debugPrint('📸 [onDetect] 📦 Image bytes length: ${imageBytes.length}');
                  
                  // Convert Uint8List to InputImage for ML Kit
                  // In mobile_scanner 7.x, capture.image is Uint8List (raw bytes)
                  // We use typical camera resolution (adjust if needed)
                  final inputImage = InputImage.fromBytes(
                    bytes: imageBytes,
                    metadata: InputImageMetadata(
                      size: const Size(720, 1280), // Typical portrait camera resolution
                      rotation: InputImageRotation.rotation0deg,
                      format: InputImageFormat.nv21, // mobile_scanner uses NV21 format
                      bytesPerRow: 720,
                    ),
                  );
                  
                  _lastCapturedFrame = inputImage;
                  debugPrint('📸 [onDetect] ✅ Frame converted to InputImage successfully!');
                  debugPrint('📸 [onDetect] 📐 Using resolution: 720x1280');
                  
                } catch (e, stackTrace) {
                  debugPrint('📸 [onDetect] ❌ Frame capture error: $e');
                  debugPrint('📸 [onDetect] 📚 Stack trace: $stackTrace');
                }
              }
              
              // Real-time OCR for Medicine mode (if enabled)
              if (_mode == VisionMode.medicine && capture.image != null && !_captureNextFrame) {
                debugPrint('📸 [onDetect] 🔄 Real-time OCR mode detected (currently disabled)');
                // Could enable real-time OCR here in the future
                // For now, we only capture on button press
              }
            },
          )
        else
          Container(
            color: Colors.black.withValues(alpha: 0.9),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_cameraError != null ? Icons.error_outline : Icons.camera_alt, 
                       color: (_cameraError != null ? Colors.red : Colors.white).withValues(alpha: 0.3), size: 48),
                  const SizedBox(height: 16),
                  Text(
                    _cameraError ?? (_scanComplete ? 'Scan results ready' : 'Initializing camera...'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: (_cameraError != null ? Colors.red : Colors.white).withValues(alpha: 0.5)),
                  ),
                  if (_cameraError != null) ...[
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: _rescan, child: const Text('Retry')),
                  ],
                ],
              ),
            ),
          ),
        
        // Live detected text overlay (Medicine mode)
        if (_mode == VisionMode.medicine && _liveDetectedText != null && !_scanComplete)
          Positioned(
            top: 60,
            left: 16, right: 16,
            child: GestureDetector(
              onTap: _confirmLiveDetection,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: electricCyan, width: 2),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _liveDetectedText!,
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap to add this medicine',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.add_circle, color: electricCyan, size: 32),
                  ],
                ),
              ),
            ),
          ),
        
        // Capture/Scan button for both modes
        if (!_scanComplete)
          Positioned(
            bottom: 24,
            left: 0, right: 0,
            child: _mode == VisionMode.prescription && _isMultiPageMode 
              ? _buildMultiPageControls()
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Main scan/capture button
                    FloatingActionButton.large(
                      heroTag: 'scan_capture',
                      onPressed: _isScanning ? null : _captureInApp,
                      backgroundColor: electricCyan,
                      child: Icon(
                        _mode == VisionMode.medicine ? Icons.document_scanner : Icons.camera_alt,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    // Multi-page mode button (Prescription only)
                    if (_mode == VisionMode.prescription)
                      FloatingActionButton.extended(
                        heroTag: 'multi_page',
                        onPressed: _isScanning ? null : _startMultiPageMode,
                        backgroundColor: Colors.orange,
                        icon: const Icon(Icons.library_books, color: Colors.white),
                        label: const Text('Multi-page', style: TextStyle(color: Colors.white)),
                      ),
                  ],
                ),
          ),

        // Multi-page indicator
        if (_isMultiPageMode && _capturedPages.isNotEmpty)
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_capturedPages.length} page(s)',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),

        if (_isScanning)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: electricCyan),
                const SizedBox(height: 16),
                Text('Align medicine and tap capture', style: const TextStyle(color: Colors.white, backgroundColor: Colors.black54)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildMultiPageControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Cancel multi-page
        FloatingActionButton(
          heroTag: 'cancel_multi',
          onPressed: () {
            setState(() {
              _isMultiPageMode = false;
              _capturedPages.clear();
            });
          },
          backgroundColor: Colors.grey,
          child: const Icon(Icons.close, color: Colors.white),
        ),
        // Add page
        FloatingActionButton.large(
          heroTag: 'add_page',
          onPressed: _isScanning ? null : _capturePageForMultiPage,
          backgroundColor: Colors.orange,
          child: const Icon(Icons.add_a_photo, color: Colors.white),
        ),
        // Done (process all pages)
        FloatingActionButton.extended(
          heroTag: 'done_multi',
          onPressed: (_isScanning || _capturedPages.isEmpty) ? null : _finishMultiPageScan,
          backgroundColor: Colors.green,
          icon: const Icon(Icons.check, color: Colors.white),
          label: const Text('Done', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildResultsArea(AppLocalizations copy, bool isDark, Color textColor) {
    if (_mode == VisionMode.prescription && _parseResult != null && _scanComplete) {
      return _buildPrescriptionResults(copy, isDark, textColor);
    }
    return _buildResultsList(copy, isDark, textColor);
  }

  Widget _buildPrescriptionResults(AppLocalizations copy, bool isDark, Color textColor) {
    final data = _parseResult!.prescription;
    return Container(
      color: isDark ? Colors.black.withValues(alpha: 0.8) : Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(copy.scanPrescriptionParsed, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              TextButton(onPressed: _rescan, child: Text(copy.scanCabinetRescan)),
            ],
          ),
          const Divider(),
          Expanded(
            child: ListView(
              children: [
                _buildInfoRow(copy.scanPrescriptionPatient, data.patientName ?? 'N/A', Icons.person),
                _buildInfoRow('Info', '${data.patientAge ?? "?"}y${data.patientGender != null ? " / ${data.patientGender}" : ""} ${data.patientWeight != null ? "/ ${data.patientWeight}kg" : ""}', Icons.health_and_safety),
                _buildInfoRow(copy.scanPrescriptionDoctor, data.doctorName ?? 'N/A', Icons.medical_services),
                _buildInfoRow(copy.scanPrescriptionDate, data.prescriptionDate ?? 'N/A', Icons.calendar_today),
                const SizedBox(height: 16),
                const Text('Medicines Detected:', style: TextStyle(fontWeight: FontWeight.bold)),
                ..._detectedMedicines.map((m) => _DetectedMedicineItem(
                  medicine: m, 
                  onToggle: () => _toggleMedicine(m), 
                  isDarkTheme: isDark,
                )),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: _addSelectedMedicines,
            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            child: Text(copy.scanCabinetAdd),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _navigateToReview(data),
            icon: const Icon(Icons.preview),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
            label: const Text('Review Full Details'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildResultsList(AppLocalizations copy, bool isDark, Color textColor) {
    final selectedCount = _detectedMedicines.where((m) => m.isSelected).length;
    final hasLowConfidence = _detectedMedicines.any((m) => m.confidence > 0 && m.confidence < 0.5);
    
    return Container(
      color: isDark ? Colors.black.withOpacity(0.8) : Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Low confidence warning banner
          if (hasLowConfidence)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange, width: 1),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber, color: Colors.orange, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Some results have low confidence. Please verify manually.',
                      style: TextStyle(
                        color: isDark ? Colors.orange.shade200 : Colors.orange.shade800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(copy.scanCabinetDetected(selectedCount), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
              if (_scanComplete) TextButton.icon(onPressed: _rescan, icon: const Icon(Icons.refresh), label: Text(copy.scanCabinetRescan)),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _detectedMedicines.isEmpty && !_isScanning
                ? Center(child: Text(copy.scanCabinetNoResults, style: const TextStyle(color: Colors.grey)))
                : ListView.separated(
                    itemCount: _detectedMedicines.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) => _DetectedMedicineItem(
                      medicine: _detectedMedicines[index],
                      onToggle: () => _toggleMedicine(_detectedMedicines[index]),
                      isDarkTheme: isDark,
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: OutlinedButton(
                onPressed: () {
                  if (widget.onBack != null) {
                    widget.onBack!();
                  } else if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                }, 
                child: Text(copy.dialogCancel)
              )),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton.icon(onPressed: selectedCount > 0 ? _addSelectedMedicines : null, icon: const Icon(Icons.add), label: Text(copy.scanCabinetAdd))),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetectedMedicineItem extends StatelessWidget {
  const _DetectedMedicineItem({required this.medicine, required this.onToggle, required this.isDarkTheme});
  final DetectedMedicine medicine;
  final VoidCallback onToggle;
  final bool isDarkTheme;

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: medicine.isSelected ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1) : Colors.transparent,
          border: Border.all(color: medicine.isSelected ? Theme.of(context).colorScheme.primary : Colors.grey.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Checkbox(value: medicine.isSelected, onChanged: (_) => onToggle()),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(medicine.text, style: TextStyle(color: isDarkTheme ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
                      ),
                      // Confidence indicator chip
                      if (medicine.confidence > 0 && medicine.confidence < 1)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getConfidenceColor(medicine.confidence).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _getConfidenceColor(medicine.confidence), width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                medicine.confidence >= 0.8 ? Icons.verified : 
                                medicine.confidence >= 0.5 ? Icons.help_outline : Icons.warning_amber,
                                size: 12,
                                color: _getConfidenceColor(medicine.confidence),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${(medicine.confidence * 100).round()}%',
                                style: TextStyle(
                                  fontSize: 10, 
                                  fontWeight: FontWeight.bold,
                                  color: _getConfidenceColor(medicine.confidence),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  if (medicine.strength != null || medicine.company != null)
                    Text(
                      '${medicine.strength ?? ""} ${medicine.company != null ? "(${copy.scanManufacturer}: ${medicine.company})" : ""}',
                      style: TextStyle(fontSize: 11, color: isDarkTheme ? Colors.white70 : Colors.black54),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return Colors.green;
    if (confidence >= 0.5) return Colors.orange;
    return Colors.red;
  }
}

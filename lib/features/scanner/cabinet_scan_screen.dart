import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/ocr/prescription_parser.dart' as core_parser;
import '../../core/ocr/prescription_dictionary.dart';
import '../../core/ocr/drug_matcher.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/data.dart' hide DrugMatcher, MatchResult, MatchType;
import '../../data/repositories/parsed_drug_repository.dart';
// Removed old services: medicine_extractor.dart, prescription_parser.dart
import '../../l10n/app_localizations.dart';
// import '../../shared/widgets/glass_scaffold.dart';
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
  VisionMode _mode = VisionMode.medicine;
  List<DetectedMedicine> _detectedMedicines = [];
  core_parser.PrescriptionParseResult? _parseResult;
  
  bool _isScanning = false;
  bool _scanComplete = false;
  bool _hasCameraPermission = false;
  bool _checkingPermission = false; // Start as false so didUpdateWidget can trigger it
  
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  final _imagePicker = ImagePicker();
  final Set<String> _detectedTexts = {};
  String? _cameraError;
  bool _isInitializing = false;
  
  // Real-time OCR state
  String? _liveWinnerName;
  String? _liveDisplayWinner;
  String? _liveDetectedText; // Deprecated but kept for UI binding if needed, will transition to _liveDisplayWinner
  bool _isProcessingFrame = false;
  DateTime? _lastFrameProcessed;
  
  // Multi-page prescription scanning
  List<String> _capturedPages = [];
  bool _isMultiPageMode = false;
  
  bool _captureNextFrame = false;
  
  // Smart cache repository
  final ParsedDrugRepository _drugRepository = ParsedDrugRepository();
  
  // OCR Stability Engine
  final Map<String, double> _detectionScores = {};
  static const double _scoreThreshold = 2.0; // Minimum score to display
  static const double _autoAddScoreThreshold = 5.0; // Score required for hands-free auto-add
  static const double _decayFactor = 0.8; // Decay old results per frame
  String? _currentDetectedStrength;
  String? _currentDetectedManufacturer;
  DateTime? _lastStrengthUpdate;
  DateTime? _lastManufacturerUpdate;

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
    if (_hasCameraPermission && widget.isActive) {
      if (state == AppLifecycleState.resumed) {
        debugPrint('📸 [CabinetScanScreen] App resumed, re-initializing camera...');
        _initScanner();
      } else if (state == AppLifecycleState.paused) {
        debugPrint('📸 [CabinetScanScreen] App paused, disposing camera controller...');
        _cameraController?.dispose();
        _cameraController = null;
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
      } else if (_hasCameraPermission) {
        debugPrint('📸 [CabinetScanScreen] Tab became active, initializing camera...');
        _initScanner();
      }
    } else if (!widget.isActive && oldWidget.isActive) {
      if (_cameraController != null) {
        debugPrint('📸 [CabinetScanScreen] Tab became inactive, disposing camera...');
        _cameraController?.dispose();
        _cameraController = null;
      }
    }
  }

  @override
  void dispose() {
    debugPrint('📸 [CabinetScanScreen] dispose');
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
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
  }

  void _initScanner() async {
    if (_cameraController != null || !widget.isActive) return;
    
    _initScannerInternal(ResolutionPreset.medium);
  }

  Future<void> _initScannerInternal(ResolutionPreset preset) async {
    if (_isInitializing) {
      debugPrint('📸 [CabinetScanScreen] Camera is already initializing, skipping...');
      return;
    }
    
    _isInitializing = true;
    try {
      debugPrint('📸 [CabinetScanScreen] Initializing camera controller with $preset');
      
      // Ensure previous controller is disposed
      if (_cameraController != null) {
        debugPrint('📸 [CabinetScanScreen] Disposing existing controller...');
        await _cameraController!.dispose();
        _cameraController = null;
      }

      if (_cameras.isEmpty) {
        _cameras = await availableCameras();
      }
      
      if (_cameras.isEmpty) {
        if (mounted) setState(() => _cameraError = 'No cameras found');
        return;
      }

      final camera = _cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );

      _cameraController = CameraController(
        camera,
        preset,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid ? ImageFormatGroup.nv21 : ImageFormatGroup.bgra8888,
      );

      await _cameraController!.initialize();
      
      if (!mounted) {
        await _cameraController?.dispose();
        _cameraController = null;
        return;
      }

      // Start image stream for real-time OCR
      _startImageStream();

      setState(() => _cameraError = null);
    } catch (e) {
      debugPrint('📸 [CabinetScanScreen] Camera initialization error ($preset): $e');
      
      // Fallback Strategy: If medium fails, try low.
      if (preset == ResolutionPreset.medium && mounted) {
        debugPrint('📸 [CabinetScanScreen] Retrying with ResolutionPreset.low...');
        _isInitializing = false; // Allow retry
        _initScannerInternal(ResolutionPreset.low);
        return;
      }
      
      if (mounted) setState(() => _cameraError = e.toString());
    } finally {
      _isInitializing = false;
    }
  }

  void _startImageStream() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;

    _cameraController!.startImageStream((CameraImage image) {
      if (_isProcessingFrame || _scanComplete) return;
      
      // Call the process frame method
      _processCameraImage(image);
    });
  }

  /// Process camera frame for real-time OCR (Medicine mode only)
  Future<void> _processCameraImage(CameraImage image) async {
    if (_isProcessingFrame || _scanComplete) return;

    // Rate limit: process max 2 frames per second
    final now = DateTime.now();
    if (_lastFrameProcessed != null && 
        now.difference(_lastFrameProcessed!).inMilliseconds < 600) {
      return;
    }

    _isProcessingFrame = true;
    _lastFrameProcessed = now;

    try {
      final inputImage = _inputImageFromCameraImage(image);
      if (inputImage == null) return;

      final recognizedText = await _textRecognizer.processImage(inputImage);
      
      final lines = recognizedText.blocks
          .expand((b) => b.lines)
          .map((l) => l.text.trim())
          .where((t) => t.length > 2)
          .toList();

      if (lines.isNotEmpty) {
        debugPrint('📸 [MLKit] Raw detected: ${lines.join(" | ")}');
      }

      if (lines.isNotEmpty && mounted) {
        if (_captureNextFrame) {
          _detectedTexts.clear();
          _detectedTexts.addAll(lines);
          await _processDetectedTexts();
          _captureNextFrame = false;
        } else if (_mode == VisionMode.medicine) {
          // --- OCR STABILITY ENGINE LOGIC ---
          
          // 1. Decay existing scores
          _detectionScores.updateAll((key, value) => value * _decayFactor);
          _detectionScores.removeWhere((key, value) => value < 0.1);
          
          // Pre-fetch normalized mapping for FAST lookup
          final drugMap = PrescriptionDictionary.getNormalizedMapping();
          
          // 2. Score new detections
          for (final rawLine in lines) {
            // Check for strength/dosage anywhere in the line (e.g. "5 mg", "500mg/tab", "Aerius 5mg")
            // This is more relaxed than before to capture variants like mg/tab, mg/caps
            final strengthRegex = RegExp(r'(\d+\.?\d*)\s*(mg|ml|g|mcg|%|iu|tab|caps|tablet|capsule)([/\s]*(tab|caps|tablet|capsule))?\b', caseSensitive: false);
            final strengthMatch = strengthRegex.firstMatch(rawLine);
            if (strengthMatch != null) {
              _currentDetectedStrength = strengthMatch.group(0)?.trim();
              _lastStrengthUpdate = DateTime.now();
              
              // If the line consists ONLY of the strength (or just noise around it), don't process further
              final remainingText = rawLine.replaceFirst(strengthRegex, '').trim();
              if (remainingText.isEmpty || remainingText.length < 3) {
                continue; 
              }
              // Otherwise, we continue to process the line in case it contains a drug name (e.g. "Aerius 10mg")
            }

            // CHECK DRUG DICTIONARY (Lookahead logic) - Using FAST FIND
            final match = DrugMatcher.fastFindBestMatch(rawLine, drugMap);
            
            // Use the "Lookahead" name if found, otherwise keep raw text
            final targetName = match != null ? match.matchedName : rawLine;

            // BLACKLIST CHECK: If it's a known manufacturer, ignore it as a drug winner
            // but store it as a secondary attribute
            final matchingManufacturer = PrescriptionDictionary.manufacturers.firstWhere(
              (m) => targetName.toLowerCase().contains(m.toLowerCase()),
              orElse: () => "",
            );
            
            if (matchingManufacturer.isNotEmpty) {
              _currentDetectedManufacturer = matchingManufacturer;
              _lastManufacturerUpdate = DateTime.now();
              continue; // Don't use manufacturer name as a drug winner name
            }

            double scoreIncrement = 1.0;
            
            if (match != null && match.confidence > 0.85) {
              scoreIncrement += 2.0; // Bonus for strong medicine match
            }
            
            // JUNK FILTER: Penalize generic dosage fragments that aren't clean "Strength" 
            // but might be part of a sentence like "19/tab"
            final isGenericFragment = RegExp(r'\d+/\s*(tab|caps|box)', caseSensitive: false).hasMatch(rawLine);
            if (isGenericFragment) {
              scoreIncrement -= 0.5;
            }

            _detectionScores.update(targetName, (val) => val + scoreIncrement, ifAbsent: () => scoreIncrement);
          }
          
          // 3. Find the "Winner"
          String? winner;
          double maxScore = 0;
          _detectionScores.forEach((text, score) {
            if (score > maxScore) {
              maxScore = score;
              winner = text;
            }
          });
          
          // 4. Update UI if winner is stable enough
          if (winner != null && maxScore >= _scoreThreshold) {
            // Auto-clear attributes if too old
            if (_lastStrengthUpdate != null && DateTime.now().difference(_lastStrengthUpdate!).inSeconds > 3) {
              _currentDetectedStrength = null;
            }
            if (_lastManufacturerUpdate != null && DateTime.now().difference(_lastManufacturerUpdate!).inSeconds > 5) {
              _currentDetectedManufacturer = null;
            }

            // Construct preferred display format: [Brand] [Strength] ([Ingredient])
            final ingredient = PrescriptionDictionary.getIngredientFromBrand(winner!);
            String displayWinner = winner!;
            if (_currentDetectedStrength != null) {
              displayWinner = "$displayWinner $_currentDetectedStrength";
            }
            if (ingredient != null) {
              displayWinner = "$displayWinner ($ingredient)";
            }

            if (displayWinner != _liveDisplayWinner) {
              setState(() {
                _liveWinnerName = winner;
                _liveDisplayWinner = displayWinner;
                _liveDetectedText = displayWinner; // Deprecated sync
              });
              debugPrint('📸 [CabinetScanScreen] Stable Winner: $displayWinner (Score: ${maxScore.toStringAsFixed(1)})');
            }
            
            // --- AUTO-ADD LOGIC ---
            if (maxScore >= _autoAddScoreThreshold) {
              final isDictionaryMatch = PrescriptionDictionary.isKnownDrugName(winner!);
              final isDuplicate = _detectedMedicines.any((m) => 
                m.text.toLowerCase() == winner!.toLowerCase() || 
                (m.ingredient != null && winner!.toLowerCase().contains(m.ingredient!.toLowerCase()))
              );
              
              if (isDictionaryMatch && !isDuplicate) {
                debugPrint('📸 [CabinetScanScreen] ✨ AUTO-ADD Triggered for: $displayWinner');
                _confirmLiveDetection(isAutoAdd: true);
                _detectionScores[winner!] = 0; 
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('📸 [CabinetScanScreen] OCR error: $e');
    } finally {
      _isProcessingFrame = false;
    }
  }

  /// Helper to convert CameraImage to InputImage for ML Kit
  InputImage? _inputImageFromCameraImage(CameraImage image) {
    if (_cameraController == null) return null;

    final sensorOrientation = _cameraController!.description.sensorOrientation;
    
    // Manual mapping of rotation
    InputImageRotation rotation;
    switch (sensorOrientation) {
      case 90: rotation = InputImageRotation.rotation90deg; break;
      case 180: rotation = InputImageRotation.rotation180deg; break;
      case 270: rotation = InputImageRotation.rotation270deg; break;
      default: rotation = InputImageRotation.rotation0deg;
    }

    final format = InputImageFormatValue.fromRawValue(image.format.raw) ?? 
                  (Platform.isAndroid ? InputImageFormat.nv21 : InputImageFormat.bgra8888);

    // Concatenate all planes for ML Kit
    final allBytes = BytesBuilder();
    for (final plane in image.planes) {
      allBytes.add(plane.bytes);
    }

    return InputImage.fromBytes(
      bytes: allBytes.toBytes(),
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  /// Confirm current live detected text as a medicine
  void _confirmLiveDetection({bool isAutoAdd = false}) {
    // Use the raw winner name if available, otherwise fallback to cleaned live text
    final rawName = _liveWinnerName;
    if (rawName == null && (_liveDetectedText == null || _liveDetectedText!.isEmpty)) return;
    
    final newText = rawName ?? _liveDetectedText!;
    final newIngredient = PrescriptionDictionary.getIngredientFromBrand(newText);
    final isNewGeneric = PrescriptionDictionary.commonIngredients.any((ing) => newText.toLowerCase().contains(ing.toLowerCase()));

    // Haptic feedback
    if (isAutoAdd) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
    
    setState(() {
      bool handled = false;
      
      // 1. Check for Subsumption or Merging with existing entries
      for (int i = 0; i < _detectedMedicines.length; i++) {
        final existing = _detectedMedicines[i];
        final existingText = existing.text.toLowerCase();
        final lowerNewText = newText.toLowerCase();

        // CASE A: Subsumption (Para vs Paracetamol)
        // If new is longer/fuller version of existing
        if (lowerNewText.contains(existingText) && lowerNewText.length > existingText.length) {
          debugPrint('🧠 [OCR Brain] Upgrade: "$existingText" -> "$newText" (Subsumed)');
          _detectedMedicines[i] = DetectedMedicine(
            text: newText,
            ingredient: newIngredient ?? existing.ingredient,
            confidence: 0.95,
            isSelected: true,
          );
          handled = true;
          break;
        }
        // If existing is already fuller version of new, just ignore new one
        if (existingText.contains(lowerNewText) && existingText.length >= lowerNewText.length) {
          handled = true;
          break;
        }

        // CASE B: Brand-Generic Linking (Aerius vs Desloratadine)
        bool isLinked = false;
        
        // 1. New Brand + Existing Generic
        if (newIngredient != null && existing.ingredient == null) {
          if (existingText.contains(newIngredient.toLowerCase())) {
            isLinked = true;
          }
        } 
        // 2. New Generic + Existing Brand
        else if (isNewGeneric && existing.ingredient != null && existing.text.toLowerCase() != lowerNewText) {
          if (existing.ingredient?.toLowerCase() == lowerNewText) {
            isLinked = true;
          }
        }
        // 3. New Brand + Existing (Brand + Generic)
        // Only link if the brand names are essentially the same to avoid merging different brands (Panadol vs Hapacol)
        else if (newIngredient != null && existing.ingredient != null) {
          if (existing.ingredient?.toLowerCase() == newIngredient.toLowerCase()) {
            // Check if brand names are similar or one is a subset
            if (lowerNewText.contains(existingText) || existingText.contains(lowerNewText)) {
              isLinked = true;
            }
          }
        }

        if (isLinked) {
          // Merge logic: Prioritize the Brand Name as the primary name
          String mergedName = existing.text;
          
          if (newIngredient != null && !existingText.contains(lowerNewText)) {
              // We found a brand name for an existing entry (bare generic or Bare entry)
              debugPrint('🧠 [OCR Brain] Linking: Brand "$newText" + Generic "${existing.text}"');
              mergedName = newText; // Use the brand name as primary
          } else if (isNewGeneric && !existingText.contains(lowerNewText)) {
              // We found the generic for an existing brand entry - link it
              debugPrint('🧠 [OCR Brain] Linking: Brand "${existing.text}" + Generic "$newText"');
          }

          _detectedMedicines[i] = DetectedMedicine(
            text: mergedName,
            ingredient: newIngredient ?? existing.ingredient ?? (isNewGeneric ? newText : null),
            strength: _currentDetectedStrength ?? existing.strength,
            company: _currentDetectedManufacturer ?? existing.company,
            confidence: 1.0, 
            isSelected: true,
          );
          handled = true;
          break;
        }
      }

      if (!handled) {
        _detectedMedicines.add(DetectedMedicine(
          text: newText,
          ingredient: newIngredient,
          strength: _currentDetectedStrength,
          company: _currentDetectedManufacturer,
          confidence: 0.95,
          isSelected: true,
        ));
      }
      _liveDetectedText = null;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isAutoAdd ? '✨ Tự động thêm: ${_detectedMedicines.last.text}' : 'Đã thêm: ${_detectedMedicines.last.text}'),
          backgroundColor: isAutoAdd ? electricCyan : Colors.green,
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// In-app high-quality capture
  Future<void> _captureInApp() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;
    
    // Check if we already have a live result to confirm
    if (_liveDetectedText != null && _liveDetectedText!.isNotEmpty) {
      _confirmLiveDetection();
      return;
    }

    setState(() => _isScanning = true);
    debugPrint("📸 [CabinetScanScreen] Triggering full resolution capture...");

    try {
      // Use takePicture for the absolute highest quality OCR
      final XFile photo = await _cameraController!.takePicture();
      final inputImage = InputImage.fromFilePath(photo.path);
      
      debugPrint("📸 [CabinetScanScreen] Running ML Kit on full image...");
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      final List<String> lines = [];
      for (TextBlock block in recognizedText.blocks) {
        for (TextLine line in block.lines) {
          lines.add(line.text);
        }
      }

      debugPrint("📸 [CabinetScanScreen] Detected ${lines.length} lines");
      if (lines.isNotEmpty) {
        _detectedTexts.clear();
        _detectedTexts.addAll(lines);
        await _processDetectedTexts();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Không tìm thấy chữ. Hãy thử lại gần hơn.")),
          );
        }
      }
      
      // Delete temp file
      try {
        await File(photo.path).delete();
      } catch (e) {
        debugPrint('Error deleting temp photo: $e');
      }
      
    } catch (e) {
      debugPrint("📸 [CabinetScanScreen] Capture error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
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
    _detectionScores.clear();
    _liveDetectedText = null;
    _currentDetectedStrength = null;
    _currentDetectedManufacturer = null;
    _lastStrengthUpdate = null;
    _lastManufacturerUpdate = null;
    _initScanner();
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
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;
    
    setState(() => _isScanning = true);
    
    try {
      // Use takePicture for high-quality OCR on prescription pages
      final XFile photo = await _cameraController!.takePicture();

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
      
      // Delete temp file
      try {
        await File(photo.path).delete();
      } catch (e) {
        debugPrint('Error deleting temp photo: $e');
      }
      
    } catch (e) {
      debugPrint('📸 [CabinetScanScreen] Multi-page capture error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error capturing page: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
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
      
      // Pre-fetch monographs to avoid deadlock (querying via db instead of txn inside a transaction)
      final monographs = <String, DrugMonograph?>{};
      for (final det in selected) {
        monographs[det.text] = await drugService.getMonographByIngredient(det.text);
      }
      
      await db.transaction((txn) async {
        for (final det in selected) {
          final monograph = monographs[det.text];
          // Helper to map therapeutic class string from monograph/OCR to a valid group ID
          String mapToGroupId(String? tClass) {
            if (tClass == null || tClass.isEmpty) return 'pain_fever';
            final tc = tClass.toLowerCase();
            if (tc.contains('sốt') || tc.contains('giảm đau') || tc.contains('fever') || tc.contains('pain')) return 'pain_fever';
            if (tc.contains('huyết áp') || tc.contains('blood pressure')) return 'blood_pressure';
            if (tc.contains('tiêu hoá') || tc.contains('dạ dày') || tc.contains('stomach') || tc.contains('digestive')) return 'digestive';
            if (tc.contains('dị ứng') || tc.contains('allergy') || tc.contains('histamin')) return 'allergy';
            if (tc.contains('kháng sinh') || tc.contains('antibiotic')) return 'antibiotic';
            if (tc.contains('ho') || tc.contains('hô hấp') || tc.contains('respiratory')) return 'respiratory';
            if (tc.contains('vitamin') || tc.contains('khoáng') || tc.contains('mineral')) return 'vitamins';
            if (tc.contains('da liễu') || tc.contains('da') || tc.contains('skin')) return 'dermatology';
            if (tc.contains('trẻ em') || tc.contains('kids')) return 'kids';
            if (tc.contains('cấp cứu') || tc.contains('emergency')) return 'emergency';
            return 'pain_fever'; // Default fallback
          }

          final groupId = mapToGroupId(monograph?.therapeuticClass);
          debugPrint('📸 [CabinetScanScreen] Mapping ${monograph?.therapeuticClass} -> $groupId');

          final medicineMap = {
            'name': det.text,
            'brandName': null,
            'form': 'Unknown',
            'strength': det.strength,
            'groupId': groupId,
            'monographId': monograph?.id,
            'isPrescription': _mode == VisionMode.prescription ? 1 : 0,
            'isForChildren': 0,
            'notes': 'Added via Scan (${_mode.name})${det.company != null ? " - Co: ${det.company}" : ""}',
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
        
        // Go back to Home tab and return true to indicate refresh needed
        if (widget.onBack != null) {
          widget.onBack!();
          // We can't return a value through onBack, so we might need another way 
          // to trigger refresh if onBack doesn't handle it.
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

    return Scaffold(
      backgroundColor: Colors.transparent,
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
          _detectionScores.clear();
          _liveDetectedText = null;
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
        // Camera preview
        if (_cameraController != null && _cameraController!.value.isInitialized && !_scanComplete && widget.isActive)
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _cameraController!.value.previewSize!.height,
                height: _cameraController!.value.previewSize!.width,
                child: CameraPreview(_cameraController!),
              ),
            ),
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
      color: isDark ? Colors.black.withValues(alpha: 0.8) : Colors.white,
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
                    separatorBuilder: (_, index) => const SizedBox(height: 8),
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
                        child: Text(
                          '${medicine.text}${medicine.ingredient != null ? " (${medicine.ingredient})" : ""}', 
                          style: TextStyle(color: isDarkTheme ? Colors.white : Colors.black, fontWeight: FontWeight.bold)
                        ),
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

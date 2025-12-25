import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:characters/characters.dart';
import 'prescription_dictionary.dart';
import 'drug_matcher.dart';

/// Result wrapper with prescription, warnings, and confidence
class PrescriptionParseResult {
  final ParsedPrescription prescription;
  final List<String> warnings;
  final double overallConfidence;

  PrescriptionParseResult({
    required this.prescription,
    required this.warnings,
    required this.overallConfidence,
  });
}

/// Parsed prescription result
class ParsedPrescription {
  final String? doctorName;
  final String? clinicName;
  final String? patientName;
  final String? patientAge;
  final String? patientWeight;
  final String? patientGender;
  final String? prescriptionDate;
  final String? expiryDate;
  final String? diagnosis;
  final List<ParsedMedication> medications;
  final String rawText;
  final String detectedLanguage; // "vi", "en", "mixed", "unknown"

  ParsedPrescription({
    this.doctorName,
    this.clinicName,
    this.patientName,
    this.patientAge,
    this.patientWeight,
    this.patientGender,
    this.prescriptionDate,
    this.expiryDate,
    this.diagnosis,
    this.medications = const [],
    this.rawText = "",
    this.detectedLanguage = "unknown",
  });
}

/// Structured dosage information
class Dosage {
  final double? unitPerDose;
  final String? unitType;
  final double? timesPerDay;
  final String? scheduleNote;
  final int? durationDays;

  Dosage({
    this.unitPerDose,
    this.unitType,
    this.timesPerDay,
    this.scheduleNote,
    this.durationDays,
  });
}

/// Parsed medication entry
class ParsedMedication {
  final int? index;
  final String rawLine;
  final String name;
  final String? strength;
  final String? form;
  final String? activeIngredient;
  final Dosage? dosage;
  final String? dosageText;
  final String? frequency;
  final String? duration;
  final String? instructions;
  final String? quantity;
  final double confidence;

  ParsedMedication({
    this.index,
    required this.rawLine,
    required this.name,
    this.strength,
    this.form,
    this.activeIngredient,
    this.dosage,
    this.dosageText,
    this.frequency,
    this.duration,
    this.instructions,
    this.quantity,
    this.confidence = 0.0,
  });
}

/// Text block for grouping related lines
class TextBlock {
  final List<String> lines = [];
  final List<int> lineNumbers = [];
  BlockType blockType = BlockType.unknown;

  TextBlock({this.blockType = BlockType.unknown});
}

enum BlockType {
  header,
  patient,
  diagnosis,
  medication,
  instruction,
  unknown,
}

/// Parser for prescription text from OCR
class PrescriptionParser {
  static const String tag = "PrescriptionParser";

  /// Process multiple pages - combines text and returns full result
  static PrescriptionParseResult parseFromPages(List<String> pages) {
    debugPrint("[DEBUG_OCR] Parsing from ${pages.length} pages");
    final joinedText = pages.join("\n\n---PAGE BREAK---\n\n");
    final prescription = parse(joinedText);

    // Generate warnings
    final warnings = <String>[];
    if (prescription.medications.isEmpty) {
      warnings.add("Không phát hiện được thuốc nào trong đơn. Vui lòng chụp lại cho rõ hoặc kiểm tra OCR.");
    }
    if (prescription.medications.any((m) => m.confidence < 0.5)) {
      warnings.add("Một số dòng thuốc có độ tin cậy thấp, nên kiểm tra và chỉnh tay trước khi lưu.");
    }

    final double overallConfidence = prescription.medications.isEmpty
        ? 0.0
        : prescription.medications.map((m) => m.confidence).reduce((a, b) => a + b) / prescription.medications.length;

    return PrescriptionParseResult(
      prescription: prescription,
      warnings: warnings,
      overallConfidence: overallConfidence,
    );
  }

  /// Main parse function
  static ParsedPrescription parse(String rawText) {
    if (rawText.trim().isEmpty) return ParsedPrescription(rawText: rawText);

    // Normalize lines
    final lines = rawText
        .replaceAll("\r\n", "\n")
        .replaceAll("\r", "\n")
        .split("\n")
        .map((l) => l.trim().replaceAll(RegExp(r"\s+"), " "))
        .where((l) => l.isNotEmpty)
        .toList();

    final detectedLanguage = _detectLanguage(rawText);
    debugPrint("[DEBUG_OCR] Detected language: $detectedLanguage");

    // Group lines into logical blocks
    debugPrint("[DEBUG_OCR] Grouping ${lines.length} lines into blocks...");
    final blocks = _groupIntoBlocks(lines);
    debugPrint("[DEBUG_OCR] Created ${blocks.length} blocks");

    // Extract header info
    debugPrint("[DEBUG_OCR] Extracting header info...");
    final headerInfo = _extractHeaderInfo(blocks, lines);

    // Extract medications
    debugPrint("[DEBUG_OCR] Extracting medications...");
    final medications = _extractMedications(blocks, lines);
    debugPrint("[DEBUG_OCR] Extracted ${medications.length} medications");

    return ParsedPrescription(
      doctorName: headerInfo["doctor"],
      clinicName: headerInfo["clinic"],
      patientName: headerInfo["patient"],
      patientAge: headerInfo["age"],
      patientWeight: headerInfo["weight"],
      patientGender: headerInfo["gender"],
      prescriptionDate: headerInfo["date"],
      expiryDate: headerInfo["expiry"],
      diagnosis: headerInfo["diagnosis"],
      medications: medications,
      rawText: rawText,
      detectedLanguage: detectedLanguage,
    );
  }

  static String _detectLanguage(String text) {
    final lower = text.toLowerCase();
    const viIndicators = ["ngày", "thuốc", "viên", "uống", "bác sĩ", "bệnh nhân", "liều"];
    const enIndicators = ["tablet", "daily", "doctor", "patient", "take", "capsule", "mg"];

    final viCount = viIndicators.where((i) => lower.contains(i)).length;
    final enCount = enIndicators.where((i) => lower.contains(i)).length;

    if (viCount > enCount + 2) return "vi";
    if (enCount > viCount + 2) return "en";
    if (viCount > 0 && enCount > 0) return "mixed";
    return "unknown";
  }

  static List<TextBlock> _groupIntoBlocks(List<String> lines) {
    final blocks = <TextBlock>[];
    var currentBlock = TextBlock();

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final blockType = _classifyLine(line);

      debugPrint("[DEBUG_OCR] Classifying line: '$line' -> $blockType");

      if (_shouldStartNewBlock(currentBlock, blockType)) {
        if (currentBlock.lines.isNotEmpty) {
          debugPrint("[DEBUG_OCR] Starting new block. Finished block type: ${currentBlock.blockType}");
          blocks.add(currentBlock);
        }
        currentBlock = TextBlock(blockType: blockType);
      }

      currentBlock.lines.add(line);
      currentBlock.lineNumbers.add(i);

      if (currentBlock.blockType == BlockType.unknown && blockType != BlockType.unknown) {
        currentBlock.blockType = blockType;
      }
    }

    if (currentBlock.lines.isNotEmpty) {
      blocks.add(currentBlock);
    }

    return blocks;
  }

  static BlockType _classifyLine(String line) {
    final lower = line.toLowerCase();
    if (PrescriptionDictionary.containsDoctorKeyword(line)) return BlockType.header;
    if (PrescriptionDictionary.containsDateKeyword(line)) return BlockType.header;
    if (PrescriptionDictionary.diagnosisKeywords.any((kw) => lower.contains(kw))) return BlockType.diagnosis;
    if (PrescriptionDictionary.patientKeywords.any((kw) => lower.contains(kw))) return BlockType.patient;
    if (_containsMedicationMarker(lower)) return BlockType.medication;
    if (_containsInstructionPattern(lower)) return BlockType.instruction;
    if (PrescriptionDictionary.calculateDrugNameScore(line) > 30) return BlockType.medication;
    return BlockType.unknown;
  }

  static bool _containsMedicationMarker(String text) {
    if (RegExp(r"^\d+[.)\s]").hasMatch(text)) return true;
    if (text.startsWith("-") || text.startsWith("•")) return true;
    return PrescriptionDictionary.medicationSectionKeywords.any((kw) => text.contains(kw));
  }

  static bool _containsInstructionPattern(String text) {
    return PrescriptionDictionary.timeOfDayPatterns.keys.any((kw) => text.contains(kw)) ||
        PrescriptionDictionary.frequencyPatterns.keys.any((kw) => text.contains(kw));
  }

  static bool _shouldStartNewBlock(TextBlock current, BlockType newType) {
    if (current.lines.isEmpty) return false;
    if (newType == BlockType.unknown) return false;
    if (current.blockType == BlockType.unknown) return false;
    if (current.blockType == BlockType.medication && newType == BlockType.instruction) return false;
    return current.blockType != newType;
  }

  static Map<String, String?> _extractHeaderInfo(List<TextBlock> blocks, List<String> allLines) {
    final result = <String, String?>{};
    final headerLines = blocks
        .where((b) => b.blockType == BlockType.header || b.blockType == BlockType.patient)
        .expand((b) => b.lines)
        .toList();

    final topLines = allLines.take(6);

    for (final line in [...headerLines, ...topLines]) {
      final lower = line.toLowerCase();

      // Doctor
      if (PrescriptionDictionary.doctorKeywords.any((kw) => lower.contains(kw))) {
        result["doctor"] ??= _extractValueAfterKeyword(line, PrescriptionDictionary.doctorKeywords);
      }

      // Date
      if (PrescriptionDictionary.dateKeywords.any((kw) => lower.contains(kw))) {
        result["date"] ??= _extractDate(line);
      }

      // Clinic
      const clinicKeywords = ["phòng khám", "clinic", "bệnh viện", "hospital", "trung tâm", "pk", "bv"];
      if (clinicKeywords.any((kw) => lower.contains(kw)) || _isLikelyClinicName(line)) {
        result["clinic"] ??= line.trim();
      }

      // Patient
      const namePatterns = ["họ tên:", "họ và tên:", "bệnh nhân:", "patient:", "name:", "tên bn:"];
      for (final pattern in namePatterns) {
        if (lower.contains(pattern)) {
          var value = line.substring(lower.indexOf(pattern) + pattern.length).trim();
          final tuoiIdx = value.toLowerCase().indexOf("tuổi");
          if (tuoiIdx > 0) value = value.substring(0, tuoiIdx).trim();
          value = value.replaceAll(RegExp(r'^[:\-\s,]+'), '').trim();
          if (value.isNotEmpty) result["patient"] = value;
        }
      }

      // Age
      final agePatterns = [
        RegExp(r"(tuổi|age)[:：]?\s*(\d{1,3})", caseSensitive: false),
        RegExp(r"(\d{1,3})\s*(tuổi|years?\s*old)", caseSensitive: false),
      ];
      for (final pattern in agePatterns) {
        final match = pattern.firstMatch(line);
        if (match != null) {
          final ageValue = match.group(2) ?? match.group(1);
          if (ageValue != null) {
            final age = int.tryParse(ageValue);
            if (age != null && age >= 1 && age <= 120) result["age"] = ageValue;
          }
        }
      }

      // Weight
      final weightPatterns = [
        RegExp(r"(cân nặng|trọng lượng|weight)[:：]?\s*(\d+(\.\d+)?)\s*(kg|kí)?", caseSensitive: false),
        RegExp(r"(\d+(\.\d+)?)\s*(kg|kí)", caseSensitive: false),
      ];
      for (final pattern in weightPatterns) {
        final match = pattern.firstMatch(line);
        if (match != null) {
          result["weight"] = match.group(2);
        }
      }

      // Gender
      final genderPatterns = [
        RegExp(r"(giới tính|giới|gender|phái)[:：]?\s*(Nam|Nữ|Male|Female)", caseSensitive: false),
      ];
      for (final pattern in genderPatterns) {
        final match = pattern.firstMatch(line);
        if (match != null) {
          result["gender"] = match.group(2);
        }
      }

      // Expiry date (HSD, Hạn sử dụng, Expiry, Exp)
      final expiryPatterns = [
        RegExp(r"(hsd|hạn sử dụng|hạn dùng|expiry|exp\.?|expires?)[:：]?\s*(\d{1,2}[/\-]\d{1,2}[/\-]\d{2,4})", caseSensitive: false),
        RegExp(r"(hsd|hạn sử dụng|hạn dùng|expiry|exp\.?|expires?)[:：]?\s*(\d{1,2}[/\-]\d{2,4})", caseSensitive: false),
      ];
      for (final pattern in expiryPatterns) {
        final match = pattern.firstMatch(line);
        if (match != null && result["expiry"] == null) {
          result["expiry"] = match.group(2);
        }
      }
    }

    // Diagnosis
    final diagBlock = blocks.firstWhere((b) => b.blockType == BlockType.diagnosis, orElse: () => TextBlock());
    if (diagBlock.lines.isNotEmpty) {
      final line = diagBlock.lines.first;
      for (final kw in PrescriptionDictionary.diagnosisKeywords) {
        if (line.toLowerCase().contains(kw)) {
          result["diagnosis"] = line.substring(line.toLowerCase().indexOf(kw) + kw.length).replaceAll(RegExp(r'^[:\-\s,]+'), '').trim();
          break;
        }
      }
    }

    return result;
  }

  static bool _isLikelyClinicName(String line) {
    if (line.length < 10) return false;
    final upperCount = line.characters.where((c) => c == c.toUpperCase() && c != c.toLowerCase()).length;
    final upperRatio = upperCount / line.length;
    const medKeywords = ["BV", "BỆNH VIỆN", "PHÒNG KHÁM", "PK", "HOSPITAL", "CLINIC", "TRUNG TÂM"];
    return upperRatio > 0.4 || medKeywords.any((kw) => line.toUpperCase().contains(kw));
  }

  static List<ParsedMedication> _extractMedications(List<TextBlock> blocks, List<String> allLines) {
    final medications = <ParsedMedication>[];
    final medBlocks = blocks.where((b) => b.blockType == BlockType.medication || (b.blockType == BlockType.unknown && b.lines.any((l) => PrescriptionDictionary.calculateDrugNameScore(l) > 20)));

    for (final block in medBlocks) {
      medications.addAll(_parseMedicationBlock(block, allLines));
    }

    // Missed scanning
    for (var i = 0; i < allLines.length; i++) {
      final line = allLines[i];
      if (PrescriptionDictionary.calculateDrugNameScore(line) > 40) {
        final name = _extractDrugName(line);
        if (name != null && !medications.any((m) => m.name.toLowerCase() == name.toLowerCase())) {
          final med = _parseSingleMedicationLine(line, i, allLines);
          if (med != null) medications.add(med);
        }
      }
    }

    return medications.fold<List<ParsedMedication>>([], (list, med) {
      if (!list.any((m) => m.name.toLowerCase() == med.name.toLowerCase())) list.add(med);
      return list;
    });
  }

  static List<ParsedMedication> _parseMedicationBlock(TextBlock block, List<String> allLines) {
    final list = <ParsedMedication>[];
    String? currentDrugLine;
    var currentInstructions = <String>[];

    for (final line in block.lines) {
      if (PrescriptionDictionary.calculateDrugNameScore(line) > 20 || _containsMedicationMarker(line.toLowerCase())) {
        if (currentDrugLine != null) {
          final med = _createMedication(currentDrugLine, currentInstructions);
          if (med != null) list.add(med);
        }
        currentDrugLine = line;
        currentInstructions = [];
      } else {
        currentInstructions.add(line);
      }
    }

    if (currentDrugLine != null) {
      final med = _createMedication(currentDrugLine, currentInstructions);
      if (med != null) list.add(med);
    }

    return list;
  }

  static var _medicationCounter = 0;

  static ParsedMedication? _createMedication(String drugLine, List<String> instructions) {
    debugPrint("[DEBUG_OCR] Attempting to create medication from line: '$drugLine'");
    final name = _extractDrugName(drugLine);
    if (name == null) {
      debugPrint("[DEBUG_OCR] Failed to extract drug name from line");
      return null;
    }
    debugPrint("[DEBUG_OCR] Extracted name: $name");

    final allText = ([drugLine, ...instructions]).join(" ");
    final indexMatch = RegExp(r"^\s*(\d{1,2})[.)]").firstMatch(drugLine);
    final index = int.tryParse(indexMatch?.group(1) ?? '') ?? ++_medicationCounter;

    final dosageStruct = _parseDosageStructured(allText);

    return ParsedMedication(
      index: index,
      rawLine: drugLine,
      name: name,
      strength: _extractStrength(drugLine),
      form: PrescriptionDictionary.extractForm(allText),
      activeIngredient: PrescriptionDictionary.getIngredientFromBrand(name),
      dosage: dosageStruct,
      dosageText: _extractDosageText(allText),
      frequency: _extractFrequencyText(allText),
      duration: _extractDuration(allText),
      instructions: _extractUsageInstructions(allText),
      quantity: _extractQuantity(allText),
      confidence: _calculateConfidence(drugLine, instructions, dosageStruct),
    );
  }

  static ParsedMedication? _parseSingleMedicationLine(String line, int index, List<String> allLines) {
    final name = _extractDrugName(line);
    if (name == null) return null;

    var nextLines = <String>[];
    if (index + 1 < allLines.length) {
      for (var i = index + 1; i < min(index + 3, allLines.length); i++) {
        if (PrescriptionDictionary.calculateDrugNameScore(allLines[i]) < 20) {
          nextLines.add(allLines[i]);
        } else {
          break;
        }
      }
    }

    return _createMedication(line, nextLines);
  }

  static Dosage? _parseDosageStructured(String text) {
    final lower = text.toLowerCase();
    final unitPattern = RegExp(r"(mỗi\s*(lần|buổi)\s*)?(\d+([.,]\d+)?)\s*(viên|v\b|giọt|gói|goi|ống|ong|ml|mL|cc)", caseSensitive: false);
    final unitMatch = unitPattern.firstMatch(lower);
    final unitPerDose = double.tryParse(unitMatch?.group(3)?.replaceAll(",", ".") ?? '');
    final unitType = unitMatch?.group(5)?.trim();

    double? timesPerDay;
    final freqPattern = RegExp(r"(\d+([.,]\d+)?)\s*(lần/ngày|l/ngày|lần\s*ngày|x/day|times daily)", caseSensitive: false);
    final freqMatch = freqPattern.firstMatch(lower);
    if (freqMatch != null) {
      timesPerDay = double.tryParse(freqMatch.group(1)?.replaceAll(",", ".") ?? '');
    } else {
      final hasSangTruaToi = lower.contains("sáng trưa tối") || 
          (lower.contains("sáng") && lower.contains("trưa") && lower.contains("tối"));
      final hasSangToi = lower.contains("sáng tối") || 
          (lower.contains("sáng") && lower.contains("tối") && !lower.contains("trưa"));
      final hasSang = lower.contains("sáng") || lower.contains("sang ");
      final hasTrua = lower.contains("trưa") || lower.contains("trua");
      final hasToi = lower.contains("tối") || lower.contains("toi ");
      
      if (hasSangTruaToi) {
        timesPerDay = 3.0;
      } else if (hasSangToi || (hasSang && hasToi)) {
        timesPerDay = 2.0;
      } else if (hasSang || hasTrua || hasToi) {
        timesPerDay = 1.0;
      } else {
        timesPerDay = PrescriptionDictionary.extractFrequency(text)?.toDouble();
      }
    }

    int? durationDays;
    final durationPattern = RegExp(r"(trong|x|uống)?\s*(\d{1,3})\s*(ngày|days?)", caseSensitive: false);
    final durationMatch = durationPattern.firstMatch(lower);
    if (durationMatch != null) {
      durationDays = int.tryParse(durationMatch.group(2) ?? '');
    }

    final scheduleNote = _extractScheduleNote(text);

    if (unitPerDose == null && timesPerDay == null && durationDays == null && scheduleNote == null) return null;

    return Dosage(
      unitPerDose: unitPerDose,
      unitType: unitType,
      timesPerDay: timesPerDay,
      scheduleNote: scheduleNote,
      durationDays: durationDays,
    );
  }

  static String? _extractScheduleNote(String text) {
    final lower = text.toLowerCase();
    const keywords = [
      "uống", "sau ăn", "trước ăn", "khi đau", "khi sốt", "khi cần", 
      "sáng", "trưa", "tối", "trước khi ngủ", "buổi sáng", "buổi tối"
    ];
    final found = keywords.where((kw) => lower.contains(kw)).toList();
    return found.isEmpty ? null : found.join(", ");
  }

  static String? _extractDrugName(String line) {
    var rawName = line.trim();
    debugPrint("[DEBUG_OCR] Extracting drug name from raw: '$rawName'");
    var name = rawName;
    name = name.replaceFirst(RegExp(r"^\d+[.)\s]+"), "");
    name = name.replaceFirst(RegExp(r"^[-•]\s*"), "");
    
    // Remove strength from end
    name = name.replaceFirst(RegExp(r"\d+(?:[.,]\d+)?\s*(mg|ml|g|mcg|iu|%).*$", caseSensitive: false), "");
    
    // Remove quantity
    name = name.replaceFirst(RegExp(r"\s+x\s*\d+.*$", caseSensitive: false), "");
    name = name.replaceFirst(RegExp(r"\s+\d+\s*(viên|gói|ống|chai).*$", caseSensitive: false), "");
    
    name = name.trim();

    if (name.length < 3) {
      debugPrint("[DEBUG_OCR] Name too short after filtering: '$name'");
      return null;
    }
    
    if (PrescriptionDictionary.isNoise(name)) {
      debugPrint("[DEBUG_OCR] Name identified as noise: '$name'");
      return null;
    }

    if (PrescriptionDictionary.isKnownDrugName(name)) {
      debugPrint("[DEBUG_OCR] Found exact match in dictionary: '$name'");
      return name;
    }

    final knownNames = PrescriptionDictionary.getAllKnownDrugNames();
    final drugMap = PrescriptionDictionary.getNormalizedMapping();
    debugPrint("[DEBUG_OCR] Performing fuzzy match for: '$name'");
    final fuzzy = DrugMatcher.findBestMatch(name, knownNames, minConfidence: 0.6, normalizedMapping: drugMap);
    if (fuzzy != null) {
      debugPrint("[DEBUG_OCR] Fuzzy match found: '${fuzzy.matchedName}' (Confidence: ${fuzzy.confidence})");
      return fuzzy.matchedName;
    }

    final expanded = DrugMatcher.expandTruncatedName(name, knownNames);
    if (expanded != null) {
      debugPrint("[DEBUG_OCR] Expanded truncated name: '$expanded'");
      return expanded;
    }

    final ocrCorrected = DrugMatcher.applyOcrCorrections(name);
    if (ocrCorrected != name) {
      debugPrint("[DEBUG_OCR] Applied OCR corrections: '$name' -> '$ocrCorrected'");
      final fuzzy2 = DrugMatcher.findBestMatch(ocrCorrected, knownNames, minConfidence: 0.6, normalizedMapping: drugMap);
      if (fuzzy2 != null) {
        debugPrint("[DEBUG_OCR] Fuzzy match found after OCR correction: '${fuzzy2.matchedName}'");
        return fuzzy2.matchedName;
      }
    }

    return name.length >= 3 ? name : null;
  }

  static String? _extractStrength(String text) {
    final patterns = [
      RegExp(r"(\d+(?:[.,]\d+)?\s*mg\s*/\s*\d*\s*ml)", caseSensitive: false),
      RegExp(r"(\d+(?:[.,]\d+)?\s*%)", caseSensitive: false),
      RegExp(r"(\d+(?:[.,]\d+)?\s*(mg|ml|g|mcg|iu))", caseSensitive: false),
    ];
    for (final p in patterns) {
      final m = p.firstMatch(text);
      if (m != null) return m.group(0)?.toUpperCase().replaceAll(" ", "");
    }
    return null;
  }

  static String? _extractDosageText(String text) {
    final patterns = [
      RegExp(r"(\d+(?:[.,]\d+)?\s*(viên|gói|ống|ml|giọt|muỗng|thìa|tablets?|caps?))", caseSensitive: false),
      RegExp(r"(uống|dùng)\s+(\d+)", caseSensitive: false),
    ];
    for (final p in patterns) {
      final m = p.firstMatch(text);
      if (m != null) return m.group(0);
    }
    return null;
  }

  static String? _extractFrequencyText(String text) {
    for (final kw in PrescriptionDictionary.frequencyPatterns.keys) {
      if (text.toLowerCase().contains(kw)) return kw;
    }
    final numeric = RegExp(r"(\d+)\s*(lần/ngày|lần\s*/\s*ngày|x/day|times daily)", caseSensitive: false).firstMatch(text);
    return numeric?.group(0);
  }

  static String? _extractDuration(String text) {
    return RegExp(r"(\d+)\s*(ngày|tuần|tháng|days?|weeks?|months?)", caseSensitive: false).firstMatch(text)?.group(0);
  }

  static String? _extractUsageInstructions(String text) {
    final list = <String>[];
    for (final kw in PrescriptionDictionary.timeOfDayPatterns.keys) {
      if (text.toLowerCase().contains(kw)) list.add(kw);
    }
    return list.isEmpty ? null : list.join(", ");
  }

  static String? _extractQuantity(String text) {
    final patterns = [
      RegExp(r"số lượng:?\s*(\d+)", caseSensitive: false),
      RegExp(r"qty:?\s*(\d+)", caseSensitive: false),
      RegExp(r"(\d+)\s*(viên|gói|ống|chai|hộp|vỉ)", caseSensitive: false),
      RegExp(r"x\s*(\d+)\s*(viên|gói|ống)", caseSensitive: false),
    ];
    for (final p in patterns) {
      final m = p.firstMatch(text);
      if (m != null) return m.group(0);
    }
    return null;
  }

  static String? _extractDate(String text) {
    final patterns = [
      RegExp(r"(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})"),
      RegExp(r"Ngày (\d{1,2}) tháng (\d{1,2}) năm (\d{4})", caseSensitive: false),
    ];
    for (final p in patterns) {
      final m = p.firstMatch(text);
      if (m != null) return m.group(0);
    }
    return null;
  }

  static String? _extractValueAfterKeyword(String text, List<String> keywords) {
    final lower = text.toLowerCase();
    for (final kw in keywords) {
      if (lower.contains(kw)) {
        final val = text.substring(lower.indexOf(kw) + kw.length).replaceAll(RegExp(r"^[:\s]+"), "").trim();
        if (val.length > 2) return val;
      }
    }
    return null;
  }

  static double _calculateConfidence(String drugLine, List<String> instructions, Dosage? dosage) {
    var confidence = 0.2;
    final score = PrescriptionDictionary.calculateDrugNameScore(drugLine);
    confidence += (score / 100.0).clamp(0.0, 0.3);
    if (instructions.isNotEmpty) confidence += 0.1;
    if (_extractStrength(drugLine) != null) confidence += 0.15;
    if (PrescriptionDictionary.extractForm(drugLine) != null) confidence += 0.1;
    if (dosage != null) {
      if (dosage.unitPerDose != null && dosage.unitType != null) confidence += 0.1;
      if (dosage.timesPerDay != null) confidence += 0.05;
      if (dosage.durationDays != null) confidence += 0.05;
    }
    return confidence.clamp(0.0, 1.0);
  }
}

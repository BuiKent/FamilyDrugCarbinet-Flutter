import '../models/models.dart';
import '../repositories/drug_reference_service.dart';
import 'drug_matcher.dart';
import 'medical_dictionary.dart';

/// Scanning mode for the vision engine
enum VisionMode { medicine, prescription }

/// Result of medicine extraction from OCR
class ExtractedMedicine {
  final String rawText;
  final String? matchedName;
  final double confidence;
  final String? ingredient;
  final String? strength;
  final String? form;
  final String? company;

  const ExtractedMedicine({
    required this.rawText,
    this.matchedName,
    this.confidence = 0.0,
    this.ingredient,
    this.strength,
    this.form,
    this.company,
  });

  bool get isConfident => confidence >= 0.7;
}

/// Service to extract medicine & prescription information from raw OCR text blocks
class MedicineExtractor {
  final DrugReferenceService _drugRef;
  final DrugMatcher _matcher = DrugMatcher();
  final MedicalDictionary _dictionary = MedicalDictionary();
  
  MedicineExtractor({DrugReferenceService? drugRef}) 
      : _drugRef = drugRef ?? DrugReferenceService();

  /// Initialize the medical dictionary (load known drug names)
  Future<void> initializeDictionary() => _dictionary.init();

  /// Normalize text commonly found on blister packs (repetitive names)
  String normalizeBlisterText(String input) {
    // Split by common delimiters and remove duplicates
    final parts = input.split(RegExp(r'[\s,./\-\(\)]+')).where((s) => s.length > 2).toSet();
    if (parts.length < input.split(' ').length / 2) {
      return parts.join(' ');
    }
    return input;
  }

  /// Extract potential medicines from a list of OCR text blocks
  Future<List<ExtractedMedicine>> extract(List<String> textBlocks, {VisionMode mode = VisionMode.medicine}) async {
    if (textBlocks.isEmpty) return [];

    final results = <ExtractedMedicine>[];
    final monographs = await _drugRef.getAllMonographs();
    final ingredients = monographs.map((m) => m.activeIngredient).toList();
    
    for (var block in textBlocks) {
      var cleaned = block.trim();
      if (cleaned.length < 3) continue;

      // Handle blister pack repetition
      cleaned = normalizeBlisterText(cleaned);

      // 1. Calculate medical relevance score
      final medScore = _dictionary.calculateMedicalScore(cleaned);
      
      // 2. Try fuzzy match against ingredients
      final match = _matcher.findBestMatch(cleaned, ingredients);
      
      if (match != null) {
        results.add(ExtractedMedicine(
          rawText: cleaned,
          matchedName: match.matchedName,
          confidence: match.confidence * (1.0 + medScore),
          ingredient: match.matchedName,
          company: _dictionary.extractCompany(block), // Use original block for company
        ));
        continue;
      }

      // 3. Look for high-confidence patterns (e.g. "Paracetamol 500mg")
      final strengthMatch = RegExp(r'(\d+)\s*(mg|ml|g|mcg|iu)', caseSensitive: false).firstMatch(cleaned);
      if (strengthMatch != null) {
        final strength = strengthMatch.group(0);
        final namePart = cleaned.replaceAll(strengthMatch.group(0)!, '').trim();
        
        if (namePart.length >= 3) {
          final nameMatch = _matcher.findBestMatch(namePart, ingredients);
          if (nameMatch != null) {
            results.add(ExtractedMedicine(
              rawText: cleaned,
              matchedName: nameMatch.matchedName,
              confidence: nameMatch.confidence * 1.2 * (1.0 + medScore),
              ingredient: nameMatch.matchedName,
              strength: strength,
              company: _dictionary.extractCompany(block),
            ));
            continue;
          }
        }
      }

      // 4. Fallback for medical-looking lines
      if (medScore > 0.4) {
        results.add(ExtractedMedicine(
          rawText: cleaned,
          confidence: 0.3 + medScore,
          company: _dictionary.extractCompany(block),
        ));
      }
    }

    // Sort by confidence
    results.sort((a, b) => b.confidence.compareTo(a.confidence));
    
    // Deduplicate
    final unique = <String, ExtractedMedicine>{};
    for (final r in results) {
      final key = (r.ingredient ?? r.rawText).toLowerCase();
      if (!unique.containsKey(key) || r.confidence > unique[key]!.confidence) {
        unique[key] = r;
      }
    }

    return unique.values.toList();
  }
}

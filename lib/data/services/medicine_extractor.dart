import '../models/models.dart';
import '../repositories/drug_reference_service.dart';
import 'drug_matcher.dart';

/// Result of medicine extraction from OCR
class ExtractedMedicine {
  final String rawText;
  final String? matchedName;
  final double confidence;
  final String? ingredient;
  final String? strength;
  final String? form;

  const ExtractedMedicine({
    required this.rawText,
    this.matchedName,
    this.confidence = 0.0,
    this.ingredient,
    this.strength,
    this.form,
  });

  bool get isConfident => confidence >= 0.7;
}

/// Service to extract medicine information from raw OCR text blocks
class MedicineExtractor {
  final DrugReferenceService _drugRef;
  final DrugMatcher _matcher = DrugMatcher();
  
  MedicineExtractor({DrugReferenceService? drugRef}) 
      : _drugRef = drugRef ?? DrugReferenceService();

  /// Extract potential medicines from a list of OCR text blocks
  Future<List<ExtractedMedicine>> extract(List<String> textBlocks) async {
    if (textBlocks.isEmpty) return [];

    final results = <ExtractedMedicine>[];
    final monographs = await _drugRef.getAllMonographs();
    final ingredients = monographs.map((m) => m.activeIngredient).toList();
    
    // TODO: Ideally we'd also have a list of common brand names
    // For now we match against ingredients and looks for patterns
    
    for (final block in textBlocks) {
      final cleaned = block.trim();
      if (cleaned.length < 3) continue;

      // 1. Try fuzzy match against ingredients
      final match = _matcher.findBestMatch(cleaned, ingredients);
      
      if (match != null) {
        results.add(ExtractedMedicine(
          rawText: cleaned,
          matchedName: match.matchedName,
          confidence: match.confidence,
          ingredient: match.matchedName,
        ));
        continue;
      }

      // 2. Look for high-confidence patterns (e.g. "Paracetamol 500mg")
      final strengthMatch = RegExp(r'(\d+)\s*(mg|ml|g|mcg)', caseSensitive: false).firstMatch(cleaned);
      if (strengthMatch != null) {
        final strength = strengthMatch.group(0);
        final namePart = cleaned.replaceAll(strengthMatch.group(0)!, '').trim();
        
        if (namePart.length >= 3) {
          final nameMatch = _matcher.findBestMatch(namePart, ingredients);
          if (nameMatch != null) {
            results.add(ExtractedMedicine(
              rawText: cleaned,
              matchedName: nameMatch.matchedName,
              confidence: nameMatch.confidence * 1.1, // Boost confidence if strength is present
              ingredient: nameMatch.matchedName,
              strength: strength,
            ));
            continue;
          }
        }
      }

      // 3. Fallback: just return as-is if it looks like a name (not too many numbers, etc)
      if (cleaned.length < 25 && !RegExp(r'\d{5,}').hasMatch(cleaned)) {
        results.add(ExtractedMedicine(
          rawText: cleaned,
          confidence: 0.3,
        ));
      }
    }

    // Sort by confidence
    results.sort((a, b) => b.confidence.compareTo(a.confidence));
    
    // Deduplicate (keep highest confidence for same ingredient)
    final unique = <String, ExtractedMedicine>{};
    for (final r in results) {
      final key = r.ingredient ?? r.rawText;
      if (!unique.containsKey(key)) {
        unique[key] = r;
      }
    }

    return unique.values.toList();
  }
}

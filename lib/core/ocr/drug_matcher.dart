import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:string_similarity/string_similarity.dart';

/// Fuzzy drug name matcher for OCR text correction
class DrugMatcher {
  /// Match result with confidence score
  static MatchResult? findBestMatch(
    String query,
    List<String> knownNames, {
    double minConfidence = 0.5,
  }) {
    if (query.isEmpty || query.length < 3) return null;

    final normalizedQuery = _normalize(query);
    // debugPrint("[DEBUG_OCR] findBestMatch query: '$query', normalized: '$normalizedQuery'");
    MatchResult? bestMatch;

    for (final name in knownNames) {
      final normalizedName = _normalize(name);

      // 1. Exact match (after normalization)
      if (normalizedQuery == normalizedName) {
        debugPrint("[DEBUG_OCR] Exact match found for '$query': '$name'");
        return MatchResult(
          matchedName: name,
          originalQuery: query,
          confidence: 1.0,
          matchType: MatchType.exact,
        );
      }

      // 2. Case-insensitive exact match
      if (normalizedQuery.toLowerCase() == normalizedName.toLowerCase()) {
        final result = MatchResult(
          matchedName: name,
          originalQuery: query,
          confidence: 0.98,
          matchType: MatchType.normalized,
        );
        if (bestMatch == null || result.confidence > bestMatch.confidence) {
          bestMatch = result;
        }
        continue;
      }

      // 3. String similarity (Levenshtein/Dice coefficient)
      final double similarity = query.similarityTo(name);
      if (similarity >= 0.85) {
        // debugPrint("[DEBUG_OCR] Similarity match: '$query' vs '$name' = $similarity");
        final result = MatchResult(
          matchedName: name,
          originalQuery: query,
          confidence: similarity,
          matchType: MatchType.levenshtein,
        );
        if (bestMatch == null || result.confidence > (bestMatch?.confidence ?? 0)) {
          bestMatch = result;
        }
      }

      // 4. Prefix matching
      final int prefixLen = min(normalizedQuery.length, min(normalizedName.length, 5));
      if (prefixLen >= 4 &&
          normalizedQuery.substring(0, prefixLen).toLowerCase() ==
              normalizedName.substring(0, prefixLen).toLowerCase()) {
        final double confidence = prefixLen / normalizedName.length;
        if (confidence >= 0.6) {
          final result = MatchResult(
            matchedName: name,
            originalQuery: query,
            confidence: confidence * 0.9,
            matchType: MatchType.prefix,
          );
          if (bestMatch == null || result.confidence > (bestMatch?.confidence ?? 0)) {
            bestMatch = result;
          }
        }
      }

      // 5. Contains match (query is part of name)
      if (normalizedName.toLowerCase().contains(normalizedQuery.toLowerCase()) && normalizedQuery.length >= 4) {
        final double confidence = normalizedQuery.length / normalizedName.length;
        if (confidence >= 0.5) {
          final result = MatchResult(
            matchedName: name,
            originalQuery: query,
            confidence: confidence * 0.8,
            matchType: MatchType.contains,
          );
          if (bestMatch == null || result.confidence > (bestMatch?.confidence ?? 0)) {
            bestMatch = result;
          }
        }
      }
    }

    if (bestMatch != null && bestMatch.confidence >= minConfidence) {
       debugPrint("[DEBUG_OCR] Best match for '$query' is '${bestMatch.matchedName}' (${bestMatch.confidence})");
       return bestMatch;
    }
    return null;
  }

  /// Normalize text: remove non-alphanumeric, lowercase, and diacritics
  static String _normalize(String text) {
    // Simplified for Dart, avoiding heavy diacritics mapping for now unless needed
    // or use a library for diacritics if necessary.
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')
        .trim();
  }

  /// Apply common OCR corrections
  static String applyOcrCorrections(String text) {
    String result = text.toLowerCase();
    const corrections = {
      "0": "o",
      "1": "l",
      "5": "s",
      "rn": "m",
      "cl": "d",
      "ii": "n",
    };
    corrections.forEach((wrong, right) {
      result = result.replaceAll(wrong, right);
    });
    return result;
  }

  /// Try to expand a truncated drug name (Vietnamese often say "Para" instead of "Paracetamol")
  static String? expandTruncatedName(String shortName, List<String> knownNames) {
    final normalized = _normalize(shortName);
    if (normalized.length < 3) return null;

    for (final name in knownNames) {
      if (_normalize(name).startsWith(normalized)) {
        return name;
      }
    }
    return null;
  }
}

enum MatchType {
  exact,
  normalized,
  levenshtein,
  prefix,
  suffixRemoved,
  contains,
  none,
}

class MatchResult {
  final String matchedName;
  final String originalQuery;
  final double confidence;
  final MatchType matchType;

  MatchResult({
    required this.matchedName,
    required this.originalQuery,
    required this.confidence,
    required this.matchType,
  });
}

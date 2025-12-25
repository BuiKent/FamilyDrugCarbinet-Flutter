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
    Map<String, String>? normalizedMapping,
  }) {
    if (query.isEmpty || query.length < 3) return null;

    final normalizedQuery = _normalize(query);
    MatchResult? bestMatch;

    // 1. FAST PATH: Exact match using normalized mapping
    if (normalizedMapping != null) {
      final exactMatchOriginal = normalizedMapping[normalizedQuery];
      if (exactMatchOriginal != null) {
        return MatchResult(
          matchedName: exactMatchOriginal,
          originalQuery: query,
          confidence: 1.0,
          matchType: MatchType.exact,
        );
      }
    }

    // 2. SLOW PATH: Iterative matching for fuzzy results
    for (final name in knownNames) {
      // Use pre-normalized name if we can to avoid regex overhead
      final String normalizedName;
      if (normalizedMapping != null) {
        // This is tricky because mapping is normalized -> original
        // But we are iterating over knownNames (original)
        // Optimization: In real-time mode, we should iterate over normalized keys instead.
        normalizedName = name.toLowerCase().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').trim();
      } else {
        normalizedName = _normalize(name);
      }

      // Exact match (after normalization)
      if (normalizedQuery == normalizedName) {
        return MatchResult(
          matchedName: name,
          originalQuery: query,
          confidence: 1.0,
          matchType: MatchType.exact,
        );
      }

      // Case-insensitive exact match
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

      // String similarity (Levenshtein/Dice coefficient)
      // Only do this for reasonably similar candidates to save CPU
      if (query.length >= 3 && name.length >= 3) {
         final double similarity = query.similarityTo(name);
         if (similarity >= 0.85) {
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
      }

      // Prefix matching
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
    }

    if (bestMatch != null && bestMatch.confidence >= minConfidence) {
       return bestMatch;
    }
    return null;
  }

  /// High-performance fuzzy match using pre-normalized data
  static MatchResult? fastFindBestMatch(
    String query,
    Map<String, String> normalizedMapping, {
    double minConfidence = 0.5,
  }) {
    if (query.isEmpty || query.length < 3) return null;

    final normalizedQuery = _normalize(query);
    
    // 1. Exact match
    final exact = normalizedMapping[normalizedQuery];
    if (exact != null) {
      return MatchResult(
        matchedName: exact,
        originalQuery: query,
        confidence: 1.0,
        matchType: MatchType.exact,
      );
    }

    // 2. Fuzzy match only if needed
    MatchResult? bestMatch;
    
    // Iterate over normalized keys (usually shorter/cleaner)
    for (final entry in normalizedMapping.entries) {
      final normName = entry.key;
      final originalName = entry.value;

      // Prefix check is Very Fast
      if (normName.startsWith(normalizedQuery) || normalizedQuery.startsWith(normName)) {
        final double confidence = min(normName.length, normalizedQuery.length) / max(normName.length, normalizedQuery.length);
        if (confidence >= 0.7) {
          final result = MatchResult(
            matchedName: originalName,
            originalQuery: query,
            confidence: confidence * 0.9,
            matchType: MatchType.prefix,
          );
          if (bestMatch == null || result.confidence > bestMatch.confidence) {
            bestMatch = result;
          }
        }
      }
    }

    if (bestMatch != null && bestMatch.confidence >= minConfidence) {
      return bestMatch;
    }
    
    return null;
  }

  /// Normalize text: remove non-alphanumeric, lowercase, and diacritics
  static String _normalize(String text) {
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

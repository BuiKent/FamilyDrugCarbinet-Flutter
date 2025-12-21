import 'dart:math';

/// Match result types
enum MatchType {
  exact,         // 100% match
  normalized,    // Match after normalization
  levenshtein,   // Typo correction
  prefix,        // First N chars match
  suffixRemoved, // Ending removed
  contains,      // Query contained in name
  none,
}

/// Match result with confidence score
class MatchResult {
  final String matchedName;
  final String originalQuery;
  final double confidence; // 0.0 - 1.0
  final MatchType matchType;

  const MatchResult({
    required this.matchedName,
    required this.originalQuery,
    required this.confidence,
    required this.matchType,
  });
}

/// Fuzzy drug name matcher for OCR text correction
/// Uses multiple strategies: Levenshtein, Vietnamese normalization, prefix matching
class DrugMatcher {
  /// Vietnamese diacritics mapping for normalization
  static const _diacriticsMap = {
    'á': 'a', 'à': 'a', 'ả': 'a', 'ã': 'a', 'ạ': 'a',
    'ă': 'a', 'ắ': 'a', 'ằ': 'a', 'ẳ': 'a', 'ẵ': 'a', 'ặ': 'a',
    'â': 'a', 'ấ': 'a', 'ầ': 'a', 'ẩ': 'a', 'ẫ': 'a', 'ậ': 'a',
    'é': 'e', 'è': 'e', 'ẻ': 'e', 'ẽ': 'e', 'ẹ': 'e',
    'ê': 'e', 'ế': 'e', 'ề': 'e', 'ể': 'e', 'ễ': 'e', 'ệ': 'e',
    'í': 'i', 'ì': 'i', 'ỉ': 'i', 'ĩ': 'i', 'ị': 'i',
    'ó': 'o', 'ò': 'o', 'ỏ': 'o', 'õ': 'o', 'ọ': 'o',
    'ô': 'o', 'ố': 'o', 'ồ': 'o', 'ổ': 'o', 'ỗ': 'o', 'ộ': 'o',
    'ơ': 'o', 'ớ': 'o', 'ờ': 'o', 'ở': 'o', 'ỡ': 'o', 'ợ': 'o',
    'ú': 'u', 'ù': 'u', 'ủ': 'u', 'ũ': 'u', 'ụ': 'u',
    'ư': 'u', 'ứ': 'u', 'ừ': 'u', 'ử': 'u', 'ữ': 'u', 'ự': 'u',
    'ý': 'y', 'ỳ': 'y', 'ỷ': 'y', 'ỹ': 'y', 'ỵ': 'y',
    'đ': 'd',
  };

  /// Common OCR misreads
  static const _ocrCorrections = {
    '0': 'o', '1': 'l', '5': 's',
    'rn': 'm', 'cl': 'd', 'ii': 'n',
  };

  /// Form name corrections
  static const _formCorrections = {
    'viêm': 'viên',
    'vien': 'viên',
    'goi': 'gói',
    'ong': 'ống',
    'lon': 'lọ',
    'siro': 'siro',
    'sirô': 'siro',
  };

  /// Find best match from a list of known drug names
  MatchResult? findBestMatch(
    String query,
    List<String> knownNames, {
    double minConfidence = 0.5,
  }) {
    final trimmed = query.trim();
    if (trimmed.isEmpty || trimmed.length < 3) return null;

    final normalizedQuery = normalize(trimmed);
    MatchResult? bestMatch;

    for (final name in knownNames) {
      if (name.length < 3) continue;
      
      // OPTIMIZATION: Length-based pre-filter
      // If length difference is too large, it can't be a good Levenshtein match
      final normalizedName = normalize(name);
      final lenDiff = (normalizedQuery.length - normalizedName.length).abs();
      if (lenDiff > 3 && !normalizedName.contains(normalizedQuery) && !normalizedQuery.contains(normalizedName)) {
        continue;
      }

      // 1. Exact match (after normalization) - Case sensitive check first for speed
      if (normalizedQuery == normalizedName) {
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
        // EARLY EXIT for high confidence
        if (result.confidence >= 0.98) break; 
        continue;
      }

      // 3. Levenshtein distance (for typos)
      // Only run if lengths are close enough
      if (lenDiff <= 2) {
        final distance = levenshteinDistance(normalizedQuery, normalizedName);
        final maxLen = max(normalizedQuery.length, normalizedName.length);
        if (distance <= 2 && maxLen >= 5) {
          final confidence = 1.0 - (distance / maxLen);
          if (confidence >= 0.85) {
            final result = MatchResult(
              matchedName: name,
              originalQuery: query,
              confidence: confidence,
              matchType: MatchType.levenshtein,
            );
            if (bestMatch == null || result.confidence > bestMatch.confidence) {
              bestMatch = result;
            }
          }
        }
      }

      // 4. Prefix matching
      final prefixLen = min(normalizedQuery.length, min(normalizedName.length, 5));
      if (prefixLen >= 4) {
        if (normalizedName.toLowerCase().startsWith(normalizedQuery.substring(0, prefixLen).toLowerCase())) {
          final confidence = prefixLen / normalizedName.length;
          if (confidence >= 0.6) {
            final result = MatchResult(
              matchedName: name,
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

      // 5. Contains match (Substring)
      if (normalizedName.length > normalizedQuery.length && 
          normalizedName.toLowerCase().contains(normalizedQuery.toLowerCase()) && 
          normalizedQuery.length >= 4) {
        final confidence = normalizedQuery.length / normalizedName.length;
        if (confidence >= 0.5) {
          final result = MatchResult(
            matchedName: name,
            originalQuery: query,
            confidence: confidence * 0.8,
            matchType: MatchType.contains,
          );
          if (bestMatch == null || result.confidence > bestMatch.confidence) {
            bestMatch = result;
          }
        }
      }
    }

    return bestMatch != null && bestMatch.confidence >= minConfidence ? bestMatch : null;
  }

  /// Normalize text: lowercase, remove diacritics, keep alphanumeric only
  /// Optimized to avoid character list splitting/joining
  String normalize(String text) {
    if (text.isEmpty) return '';
    final buffer = StringBuffer();
    final lower = text.toLowerCase();
    
    for (var i = 0; i < lower.length; i++) {
      final char = lower[i];
      final mapped = _diacriticsMap[char];
      if (mapped != null) {
        buffer.write(mapped);
      } else {
        // Only keep a-z and 0-9
        final code = lower.codeUnitAt(i);
        if ((code >= 97 && code <= 122) || (code >= 48 && code <= 57)) {
          buffer.write(char);
        }
      }
    }
    return buffer.toString();
  }

  /// Apply common OCR corrections
  String applyOcrCorrections(String text) {
    var result = text.toLowerCase();
    _ocrCorrections.forEach((wrong, right) {
      result = result.replaceAll(wrong, right);
    });
    return result;
  }

  /// Fix common form OCR errors
  String correctFormName(String input) {
    final lower = input.toLowerCase().trim();
    return _formCorrections[lower] ?? input;
  }

  /// Normalize strength format
  String normalizeStrength(String input) {
    return input
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll(',', '.')
        .toLowerCase();
  }

  /// Calculate Levenshtein distance between two strings
  int levenshteinDistance(String s1, String s2) {
    final m = s1.length;
    final n = s2.length;

    if (m == 0) return n;
    if (n == 0) return m;

    final dp = List.generate(m + 1, (_) => List<int>.filled(n + 1, 0));

    for (var i = 0; i <= m; i++) dp[i][0] = i;
    for (var j = 0; j <= n; j++) dp[0][j] = j;

    for (var i = 1; i <= m; i++) {
      for (var j = 1; j <= n; j++) {
        final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        dp[i][j] = [
          dp[i - 1][j] + 1,
          dp[i][j - 1] + 1,
          dp[i - 1][j - 1] + cost,
        ].reduce(min);
      }
    }

    return dp[m][n];
  }

  /// Calculate similarity score (0-1) based on Levenshtein
  double similarityScore(String s1, String s2) {
    final maxLen = max(s1.length, s2.length);
    if (maxLen == 0) return 1.0;
    final distance = levenshteinDistance(s1.toLowerCase(), s2.toLowerCase());
    return 1.0 - (distance / maxLen);
  }

  /// Try to expand a truncated drug name
  String? expandTruncatedName(String shortName, List<String> knownNames) {
    final normalized = normalize(shortName);
    if (normalized.length < 3) return null;

    return knownNames
        .where((name) => normalize(name).startsWith(normalized))
        .firstOrNull;
  }
}

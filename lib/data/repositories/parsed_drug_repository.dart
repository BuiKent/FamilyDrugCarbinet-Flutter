import 'package:sqflite/sqflite.dart';
import 'package:string_similarity/string_similarity.dart';
import '../../core/ocr/prescription_parser.dart';
import '../database/app_database.dart';

/// Repository for managing learned drug data from OCR scans
class ParsedDrugRepository {
  final AppDatabase _db;

  ParsedDrugRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  /// Upsert a parsed drug into the learning database
  Future<void> upsertParsedDrug(ParsedMedication med, {String? language, String? rawText}) async {
    final db = await _db.database;
    final normalized = med.name.toLowerCase().trim();

    // Check if exists
    final List<Map<String, dynamic>> existing = await db.query(
      'parsed_drugs',
      where: 'normalizedName = ?',
      whereArgs: [normalized],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      // Update counts
      final int currentScanCount = existing.first['scanCount'] as int;
      await db.update(
        'parsed_drugs',
        {
          'scanCount': currentScanCount + 1,
          'lastSeenAt': DateTime.now().toIso8601String(),
          'confidenceScore': (med.confidence + (existing.first['confidenceScore'] as double)) / 2,
        },
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    } else {
      // Insert new
      await db.insert('parsed_drugs', {
        'originalName': med.name,
        'normalizedName': normalized,
        'activeIngredient': med.activeIngredient,
        'strength': med.strength,
        'formKey': med.form,
        'confidenceScore': med.confidence,
        'detectedLanguage': language,
        'firstSeenAt': DateTime.now().toIso8601String(),
        'lastSeenAt': DateTime.now().toIso8601String(),
        'rawTextSample': rawText?.substring(0, rawText.length > 500 ? 500 : rawText.length),
      });
    }
  }

  /// Record a user confirmation of a parse
  Future<void> confirmParsedDrug(String name) async {
    final db = await _db.database;
    final normalized = name.toLowerCase().trim();

    final List<Map<String, dynamic>> existing = await db.query(
      'parsed_drugs',
      where: 'normalizedName = ?',
      whereArgs: [normalized],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      final int currentConfirmCount = existing.first['confirmCount'] as int;
      await db.update(
        'parsed_drugs',
        {'confirmCount': currentConfirmCount + 1},
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }
  }

  /// Search for learned drugs by name
  Future<List<Map<String, dynamic>>> searchLearnedDrugs(String query) async {
    final db = await _db.database;
    return await db.query(
      'parsed_drugs',
      where: 'normalizedName LIKE ? OR originalName LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'confirmCount DESC, scanCount DESC',
      limit: 20,
    );
  }

  /// Get top recognized drugs
  Future<List<Map<String, dynamic>>> getTopDrugs({int limit = 50}) async {
    final db = await _db.database;
    return await db.query(
      'parsed_drugs',
      orderBy: 'scanCount DESC, confirmCount DESC',
      limit: limit,
    );
  }

  // ========== SMART CACHE LOOKUP METHODS ==========

  /// Quick exact match lookup for instant results
  Future<ParsedMedication?> findExactMatch(String drugName) async {
    final db = await _db.database;
    final normalized = drugName.toLowerCase().trim();

    final results = await db.query(
      'parsed_drugs',
      where: 'normalizedName = ?',
      whereArgs: [normalized],
      limit: 1,
    );

    if (results.isEmpty) return null;

    final row = results.first;
    return ParsedMedication(
      rawLine: row['rawTextSample'] as String? ?? '',
      name: row['originalName'] as String,
      activeIngredient: row['activeIngredient'] as String?,
      strength: row['strength'] as String?,
      form: row['formKey'] as String?,
      confidence: row['confidenceScore'] as double,
    );
  }

  /// Fuzzy match lookup for similar drug names (>threshold similarity)
  Future<List<ParsedMedication>> findSimilarDrugs(
    String drugName, {
    double threshold = 0.8,
    int limit = 5,
  }) async {
    final db = await _db.database;
    final normalized = drugName.toLowerCase().trim();

    // Get all drugs for fuzzy matching
    final allDrugs = await db.query(
      'parsed_drugs',
      orderBy: 'scanCount DESC, confirmCount DESC',
      limit: 100, // Limit search space for performance
    );

    final List<MapEntry<Map<String, dynamic>, double>> matches = [];

    for (final drug in allDrugs) {
      final drugNormalized = drug['normalizedName'] as String;
      final similarity = normalized.similarityTo(drugNormalized);

      if (similarity >= threshold) {
        matches.add(MapEntry(drug, similarity));
      }
    }

    // Sort by similarity descending
    matches.sort((a, b) => b.value.compareTo(a.value));

    // Convert to ParsedMedication
    return matches.take(limit).map((entry) {
      final row = entry.key;
      return ParsedMedication(
        rawLine: row['rawTextSample'] as String? ?? '',
        name: row['originalName'] as String,
        activeIngredient: row['activeIngredient'] as String?,
        strength: row['strength'] as String?,
        form: row['formKey'] as String?,
        confidence: row['confidenceScore'] as double,
      );
    }).toList();
  }

  /// Get frequently used drugs for quick suggestions
  Future<List<ParsedMedication>> getFrequentlyUsed({int limit = 10}) async {
    final db = await _db.database;

    final results = await db.query(
      'parsed_drugs',
      where: 'scanCount >= ? OR confirmCount >= ?',
      whereArgs: [2, 1], // At least 2 scans or 1 confirmation
      orderBy: 'confirmCount DESC, scanCount DESC, lastSeenAt DESC',
      limit: limit,
    );

    return results.map((row) {
      return ParsedMedication(
        rawLine: row['rawTextSample'] as String? ?? '',
        name: row['originalName'] as String,
        activeIngredient: row['activeIngredient'] as String?,
        strength: row['strength'] as String?,
        form: row['formKey'] as String?,
        confidence: row['confidenceScore'] as double,
      );
    }).toList();
  }

  /// Quick lookup: Try exact match first, then fuzzy match
  Future<ParsedMedication?> quickLookup(String drugName) async {
    // 1. Try exact match first (fastest)
    final exactMatch = await findExactMatch(drugName);
    if (exactMatch != null) {
      return exactMatch;
    }

    // 2. Try fuzzy match with high threshold
    final similarDrugs = await findSimilarDrugs(drugName, threshold: 0.85, limit: 1);
    if (similarDrugs.isNotEmpty) {
      return similarDrugs.first;
    }

    return null;
  }
}

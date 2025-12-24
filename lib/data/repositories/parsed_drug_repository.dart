import 'package:sqflite/sqflite.dart';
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
}

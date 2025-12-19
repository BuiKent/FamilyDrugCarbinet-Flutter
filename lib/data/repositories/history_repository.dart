import '../database/app_database.dart';
import '../models/models.dart';

/// Repository for Usage Log / History operations
class HistoryRepository {
  final AppDatabase _db;

  HistoryRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  /// Get all usage logs
  Future<List<UsageLog>> getAll({int? limit}) async {
    final db = await _db.database;
    final maps = await db.query(
      'usage_logs',
      orderBy: 'at DESC',
      limit: limit,
    );
    return maps.map((m) => UsageLog.fromMap(m)).toList();
  }

  /// Get all usage logs with medicine names
  Future<List<UsageLogWithMedicine>> getAllWithMedicine({int? limit}) async {
    final db = await _db.database;
    final result = await db.rawQuery('''
      SELECT ul.*, m.name as medicineName, fm.name as memberName
      FROM usage_logs ul
      LEFT JOIN medicines m ON ul.medicineId = m.id
      LEFT JOIN family_members fm ON ul.memberId = fm.id
      ORDER BY ul.at DESC
      ${limit != null ? 'LIMIT $limit' : ''}
    ''');
    
    return result.map((row) => UsageLogWithMedicine(
      log: UsageLog.fromMap(row),
      medicineName: (row['medicineName'] as String?) ?? 'Unknown Medicine',
      memberName: row['memberName'] as String?,
    )).toList();
  }

  /// Get logs by date range
  Future<List<UsageLog>> getByDateRange(DateTime start, DateTime end) async {
    final db = await _db.database;
    final maps = await db.query(
      'usage_logs',
      where: 'at >= ? AND at <= ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'at DESC',
    );
    return maps.map((m) => UsageLog.fromMap(m)).toList();
  }

  /// Get logs for last N days
  Future<List<UsageLog>> getLastNDays(int days) async {
    final end = DateTime.now();
    final start = end.subtract(Duration(days: days));
    return getByDateRange(start, end);
  }

  /// Get logs for a medicine
  Future<List<UsageLog>> getByMedicine(int medicineId) async {
    final db = await _db.database;
    final maps = await db.query(
      'usage_logs',
      where: 'medicineId = ?',
      whereArgs: [medicineId],
      orderBy: 'at DESC',
    );
    return maps.map((m) => UsageLog.fromMap(m)).toList();
  }

  /// Get logs for a member
  Future<List<UsageLog>> getByMember(int memberId) async {
    final db = await _db.database;
    final maps = await db.query(
      'usage_logs',
      where: 'memberId = ?',
      whereArgs: [memberId],
      orderBy: 'at DESC',
    );
    return maps.map((m) => UsageLog.fromMap(m)).toList();
  }

  /// Get logs by action type
  Future<List<UsageLog>> getByActionType(UsageActionType actionType) async {
    final db = await _db.database;
    final maps = await db.query(
      'usage_logs',
      where: 'actionType = ?',
      whereArgs: [actionType.name],
      orderBy: 'at DESC',
    );
    return maps.map((m) => UsageLog.fromMap(m)).toList();
  }

  /// Get dose logs for a medicine and member in last 24 hours
  Future<List<UsageLog>> getDosesLast24Hours(int medicineId, int? memberId) async {
    final db = await _db.database;
    final since = DateTime.now().subtract(const Duration(hours: 24));
    
    String where = 'medicineId = ? AND actionType = ? AND at >= ?';
    List<dynamic> args = [medicineId, 'TOOK_DOSE', since.toIso8601String()];
    
    if (memberId != null) {
      where += ' AND memberId = ?';
      args.add(memberId);
    }

    final maps = await db.query(
      'usage_logs',
      where: where,
      whereArgs: args,
      orderBy: 'at DESC',
    );
    return maps.map((m) => UsageLog.fromMap(m)).toList();
  }

  /// Get last dose time for a medicine
  Future<DateTime?> getLastDoseTime(int medicineId, int? memberId) async {
    final db = await _db.database;
    
    String where = 'medicineId = ? AND actionType = ?';
    List<dynamic> args = [medicineId, 'TOOK_DOSE'];
    
    if (memberId != null) {
      where += ' AND memberId = ?';
      args.add(memberId);
    }

    final maps = await db.query(
      'usage_logs',
      where: where,
      whereArgs: args,
      orderBy: 'at DESC',
      limit: 1,
    );
    
    if (maps.isEmpty) return null;
    return DateTime.parse(maps.first['at'] as String);
  }

  /// Log a new action
  Future<int> insert(UsageLog log) async {
    final db = await _db.database;
    return db.insert('usage_logs', log.toMap()..remove('id'));
  }

  /// Log a dose taken
  Future<int> logDose({
    required int medicineId,
    required double amount,
    required String unit,
    int? memberId,
    String? notes,
  }) async {
    final log = UsageLog(
      medicineId: medicineId,
      memberId: memberId,
      actionType: UsageActionType.tookDose,
      amount: amount,
      unit: unit,
      at: DateTime.now(),
      notes: notes,
    );
    return insert(log);
  }

  /// Log stock added
  Future<int> logStockAdded({
    required int medicineId,
    required double amount,
    required String unit,
    String? notes,
  }) async {
    final log = UsageLog(
      medicineId: medicineId,
      actionType: UsageActionType.addedStock,
      amount: amount,
      unit: unit,
      at: DateTime.now(),
      notes: notes,
    );
    return insert(log);
  }

  /// Delete a log
  Future<int> delete(int id) async {
    final db = await _db.database;
    return db.delete('usage_logs', where: 'id = ?', whereArgs: [id]);
  }

  /// Get top used medicines
  Future<List<Map<String, dynamic>>> getTopUsedMedicines({int limit = 5}) async {
    final db = await _db.database;
    final result = await db.rawQuery('''
      SELECT medicineId, COUNT(*) as usageCount
      FROM usage_logs
      WHERE actionType = 'TOOK_DOSE'
      GROUP BY medicineId
      ORDER BY usageCount DESC
      LIMIT ?
    ''', [limit]);
    return result;
  }

  /// Get total dose amount in last 24 hours for a medicine
  Future<double> getTotalDose24Hours(int medicineId, int? memberId) async {
    final db = await _db.database;
    final since = DateTime.now().subtract(const Duration(hours: 24));
    
    String query = '''
      SELECT SUM(amount) as total
      FROM usage_logs
      WHERE medicineId = ? AND actionType = 'TOOK_DOSE' AND at >= ?
    ''';
    List<dynamic> args = [medicineId, since.toIso8601String()];
    
    if (memberId != null) {
      query += ' AND memberId = ?';
      args.add(memberId);
    }

    final result = await db.rawQuery(query, args);
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Get cumulative dose of an active ingredient across ALL medicines in last 24 hours
  /// Critical for hepatotoxic drugs like Paracetamol that appear in multiple products
  /// (e.g., Panadol, Tylenol, cold medicines all contain Paracetamol)
  Future<double> getCumulativeDoseByIngredient(
    String activeIngredient,
    int? memberId,
  ) async {
    final db = await _db.database;
    final since = DateTime.now().subtract(const Duration(hours: 24));
    
    // Join usage_logs with medicines and drug_monographs to find all doses
    // of medicines containing the specified active ingredient
    String query = '''
      SELECT SUM(ul.amount) as total
      FROM usage_logs ul
      INNER JOIN medicines m ON ul.medicineId = m.id
      LEFT JOIN drug_monographs dm ON m.monographId = dm.id
      WHERE ul.actionType = 'TOOK_DOSE' 
        AND ul.at >= ?
        AND (
          LOWER(m.name) LIKE ? 
          OR LOWER(dm.activeIngredient) LIKE ?
        )
    ''';
    
    final ingredientPattern = '%${activeIngredient.toLowerCase()}%';
    List<dynamic> args = [since.toIso8601String(), ingredientPattern, ingredientPattern];
    
    if (memberId != null) {
      query += ' AND ul.memberId = ?';
      args.add(memberId);
    }

    final result = await db.rawQuery(query, args);
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Check if cumulative Paracetamol dose is approaching daily limit (4000mg)
  /// Returns warning level: 0 = safe, 1 = caution (>3000mg), 2 = danger (>3500mg)
  Future<int> checkParacetamolSafetyLevel(int? memberId) async {
    final total = await getCumulativeDoseByIngredient('paracetamol', memberId);
    // Also check acetaminophen (US name for paracetamol)
    final totalAcetaminophen = await getCumulativeDoseByIngredient('acetaminophen', memberId);
    final combined = total + totalAcetaminophen;
    
    if (combined >= 3500) return 2; // DANGER - near max 4000mg
    if (combined >= 3000) return 1; // CAUTION
    return 0; // Safe
  }
}


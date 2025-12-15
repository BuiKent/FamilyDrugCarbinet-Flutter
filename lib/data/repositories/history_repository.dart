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
}

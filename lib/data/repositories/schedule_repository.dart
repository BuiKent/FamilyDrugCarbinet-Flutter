import '../database/app_database.dart';
import '../models/models.dart';

/// Repository for Medication Schedule operations
class ScheduleRepository {
  final AppDatabase _db;

  ScheduleRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  /// Get all schedules
  Future<List<MedicationSchedule>> getAll() async {
    final db = await _db.database;
    final maps = await db.query('medication_schedules', orderBy: 'createdAt DESC');
    return maps.map((m) => MedicationSchedule.fromMap(m)).toList();
  }

  /// Get active schedules
  Future<List<MedicationSchedule>> getActive() async {
    final db = await _db.database;
    final maps = await db.query(
      'medication_schedules',
      where: 'status = ?',
      whereArgs: ['ACTIVE'],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => MedicationSchedule.fromMap(m)).toList();
  }

  /// Get completed schedules
  Future<List<MedicationSchedule>> getCompleted() async {
    final db = await _db.database;
    final maps = await db.query(
      'medication_schedules',
      where: 'status = ?',
      whereArgs: ['COMPLETED'],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => MedicationSchedule.fromMap(m)).toList();
  }

  /// Get schedules by status
  Future<List<MedicationSchedule>> getByStatus(ScheduleStatus status) async {
    final db = await _db.database;
    final maps = await db.query(
      'medication_schedules',
      where: 'status = ?',
      whereArgs: [status.name],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => MedicationSchedule.fromMap(m)).toList();
  }

  /// Get schedule by ID
  Future<MedicationSchedule?> getById(int id) async {
    final db = await _db.database;
    final maps = await db.query(
      'medication_schedules',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return MedicationSchedule.fromMap(maps.first);
  }

  /// Get schedules for a member
  Future<List<MedicationSchedule>> getByMember(int memberId) async {
    final db = await _db.database;
    final maps = await db.query(
      'medication_schedules',
      where: 'memberId = ?',
      whereArgs: [memberId],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => MedicationSchedule.fromMap(m)).toList();
  }

  /// Get schedules for a medicine
  Future<List<MedicationSchedule>> getByMedicine(int medicineId) async {
    final db = await _db.database;
    final maps = await db.query(
      'medication_schedules',
      where: 'medicineId = ?',
      whereArgs: [medicineId],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => MedicationSchedule.fromMap(m)).toList();
  }

  /// Insert a schedule
  Future<int> insert(MedicationSchedule schedule) async {
    final db = await _db.database;
    return db.insert('medication_schedules', schedule.toMap()..remove('id'));
  }

  /// Update a schedule
  Future<int> update(MedicationSchedule schedule) async {
    final db = await _db.database;
    return db.update(
      'medication_schedules',
      schedule.toMap(),
      where: 'id = ?',
      whereArgs: [schedule.id],
    );
  }

  /// Update schedule status
  Future<int> updateStatus(int id, ScheduleStatus status) async {
    final db = await _db.database;
    return db.update(
      'medication_schedules',
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete a schedule
  Future<int> delete(int id) async {
    final db = await _db.database;
    return db.delete('medication_schedules', where: 'id = ?', whereArgs: [id]);
  }

  /// Get active schedule count
  Future<int> getActiveCount() async {
    final db = await _db.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM medication_schedules WHERE status = ?',
      ['ACTIVE'],
    );
    return result.first['cnt'] as int? ?? 0;
  }

  /// Get completed schedule count
  Future<int> getCompletedCount() async {
    final db = await _db.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM medication_schedules WHERE status = ?',
      ['COMPLETED'],
    );
    return result.first['cnt'] as int? ?? 0;
  }
}

import '../database/app_database.dart';
import '../models/models.dart';

/// Repository for Cabinet operations
class CabinetRepository {
  final AppDatabase _db;

  CabinetRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  /// Get all cabinets
  Future<List<Cabinet>> getAll() async {
    final db = await _db.database;
    final maps = await db.query('cabinets', orderBy: 'sortOrder ASC');
    return maps.map((m) => Cabinet.fromMap(m)).toList();
  }

  /// Get default cabinet
  Future<Cabinet?> getDefault() async {
    final db = await _db.database;
    final maps = await db.query(
      'cabinets',
      where: 'isDefault = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Cabinet.fromMap(maps.first);
  }

  /// Get cabinet by ID
  Future<Cabinet?> getById(int id) async {
    final db = await _db.database;
    final maps = await db.query(
      'cabinets',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Cabinet.fromMap(maps.first);
  }

  /// Insert a new cabinet with createdAt
  Future<int> insert(Cabinet cabinet) async {
    final db = await _db.database;
    final data = cabinet.toMap()..remove('id');
    if (data['createdAt'] == null) {
      data['createdAt'] = DateTime.now().toIso8601String();
    }
    return db.insert('cabinets', data);
  }

  /// Update a cabinet
  Future<int> update(Cabinet cabinet) async {
    final db = await _db.database;
    return db.update(
      'cabinets',
      cabinet.toMap(),
      where: 'id = ?',
      whereArgs: [cabinet.id],
    );
  }

  /// Delete a cabinet
  Future<int> delete(int id) async {
    final db = await _db.database;
    return db.delete('cabinets', where: 'id = ?', whereArgs: [id]);
  }
}

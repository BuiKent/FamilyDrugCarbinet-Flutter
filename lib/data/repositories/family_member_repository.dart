import '../database/app_database.dart';
import '../models/models.dart';

/// Repository for Family Member operations
class FamilyMemberRepository {
  final AppDatabase _db;

  FamilyMemberRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  /// Get all family members
  Future<List<FamilyMember>> getAll() async {
    final db = await _db.database;
    final maps = await db.query('members', orderBy: 'name ASC');
    return maps.map((m) => FamilyMember.fromMap(m)).toList();
  }

  /// Get member by ID
  Future<FamilyMember?> getById(int id) async {
    final db = await _db.database;
    final maps = await db.query(
      'members',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return FamilyMember.fromMap(maps.first);
  }

  /// Get children (age < 12)
  Future<List<FamilyMember>> getChildren() async {
    final db = await _db.database;
    final currentYear = DateTime.now().year;
    final maps = await db.query(
      'members',
      where: 'yearOfBirth IS NOT NULL AND (? - yearOfBirth) < 12',
      whereArgs: [currentYear],
      orderBy: 'yearOfBirth DESC',
    );
    return maps.map((m) => FamilyMember.fromMap(m)).toList();
  }

  /// Get elderly members (age > 60)
  Future<List<FamilyMember>> getElderly() async {
    final db = await _db.database;
    final currentYear = DateTime.now().year;
    final maps = await db.query(
      'members',
      where: 'yearOfBirth IS NOT NULL AND (? - yearOfBirth) > 60',
      whereArgs: [currentYear],
      orderBy: 'yearOfBirth ASC',
    );
    return maps.map((m) => FamilyMember.fromMap(m)).toList();
  }

  /// Get pregnant members
  Future<List<FamilyMember>> getPregnant() async {
    final db = await _db.database;
    final maps = await db.query(
      'members',
      where: 'isPregnant = ?',
      whereArgs: [1],
    );
    return maps.map((m) => FamilyMember.fromMap(m)).toList();
  }

  /// Get breastfeeding members
  Future<List<FamilyMember>> getBreastfeeding() async {
    final db = await _db.database;
    final maps = await db.query(
      'members',
      where: 'isBreastfeeding = ?',
      whereArgs: [1],
    );
    return maps.map((m) => FamilyMember.fromMap(m)).toList();
  }

  /// Get members with liver issues
  Future<List<FamilyMember>> getWithLiverIssues() async {
    final db = await _db.database;
    final maps = await db.query(
      'members',
      where: 'hasLiverIssue = ?',
      whereArgs: [1],
    );
    return maps.map((m) => FamilyMember.fromMap(m)).toList();
  }

  /// Get members with kidney issues
  Future<List<FamilyMember>> getWithKidneyIssues() async {
    final db = await _db.database;
    final maps = await db.query(
      'members',
      where: 'hasKidneyIssue = ?',
      whereArgs: [1],
    );
    return maps.map((m) => FamilyMember.fromMap(m)).toList();
  }

  /// Check if any member has specific allergy
  Future<List<FamilyMember>> getMembersAllergicTo(String ingredient) async {
    final db = await _db.database;
    final maps = await db.query(
      'members',
      where: 'allergies LIKE ?',
      whereArgs: ['%$ingredient%'],
    );
    return maps.map((m) => FamilyMember.fromMap(m)).toList();
  }

  /// Insert a member
  Future<int> insert(FamilyMember member) async {
    final db = await _db.database;
    return db.insert('members', member.toMap()..remove('id'));
  }

  /// Update a member
  Future<int> update(FamilyMember member) async {
    final db = await _db.database;
    return db.update(
      'members',
      member.toMap(),
      where: 'id = ?',
      whereArgs: [member.id],
    );
  }

  /// Delete a member
  Future<int> delete(int id) async {
    final db = await _db.database;
    return db.delete('members', where: 'id = ?', whereArgs: [id]);
  }

  /// Get family health summary for Health Twin
  Future<Map<String, dynamic>> getFamilyHealthSummary() async {
    final members = await getAll();
    final currentYear = DateTime.now().year;
    
    return {
      'totalMembers': members.length,
      'hasChildUnder6': members.any((m) => 
        m.yearOfBirth != null && (currentYear - m.yearOfBirth!) < 6),
      'hasChildUnder12': members.any((m) => 
        m.yearOfBirth != null && (currentYear - m.yearOfBirth!) < 12),
      'hasElderly': members.any((m) => 
        m.yearOfBirth != null && (currentYear - m.yearOfBirth!) > 60),
      'hasPregnant': members.any((m) => m.isPregnant),
      'hasBreastfeeding': members.any((m) => m.isBreastfeeding),
      'hasLiverIssue': members.any((m) => m.hasLiverIssue),
      'hasKidneyIssue': members.any((m) => m.hasKidneyIssue),
      'chronicConditions': members
        .expand((m) => m.conditionList)
        .toSet()
        .toList(),
    };
  }
}

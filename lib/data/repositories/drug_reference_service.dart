import 'dart:convert';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import '../models/models.dart';

/// Service for Drug Reference data (monographs, interactions, rules)
class DrugReferenceService {
  final AppDatabase _db;
  
  // Cache for quick lookups
  List<DrugMonograph>? _monographsCache;
  List<DrugInteraction>? _interactionsCache;
  List<MedicineGroup>? _groupsCache;

  DrugReferenceService({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  // ============ MEDICINE GROUPS ============

  /// Get all medicine groups
  Future<List<MedicineGroup>> getAllGroups() async {
    if (_groupsCache != null) return _groupsCache!;
    
    final db = await _db.database;
    final maps = await db.query('medicine_groups');
    _groupsCache = maps.map((m) => MedicineGroup.fromMap(m)).toList();
    return _groupsCache!;
  }

  /// Get group by ID
  Future<MedicineGroup?> getGroupById(String id) async {
    final groups = await getAllGroups();
    try {
      return groups.firstWhere((g) => g.id == id);
    } catch (_) {
      return null;
    }
  }

  // ============ DRUG MONOGRAPHS ============

  /// Get all drug monographs
  Future<List<DrugMonograph>> getAllMonographs() async {
    if (_monographsCache != null) return _monographsCache!;
    
    final db = await _db.database;
    final maps = await db.query('drug_monographs', orderBy: 'activeIngredient ASC');
    _monographsCache = maps.map((m) => DrugMonograph.fromMap(m)).toList();
    return _monographsCache!;
  }

  /// Get monograph by ID
  Future<DrugMonograph?> getMonographById(int id) async {
    final db = await _db.database;
    final maps = await db.query(
      'drug_monographs',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return DrugMonograph.fromMap(maps.first);
  }

  /// Search monographs by ingredient or indication
  Future<List<DrugMonograph>> searchMonographs(String query) async {
    final db = await _db.database;
    final maps = await db.query(
      'drug_monographs',
      where: 'activeIngredient LIKE ? OR indicationsSummary LIKE ? OR tags LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'activeIngredient ASC',
    );
    return maps.map((m) => DrugMonograph.fromMap(m)).toList();
  }

  /// Get monograph by active ingredient
  Future<DrugMonograph?> getMonographByIngredient(String ingredient) async {
    final db = await _db.database;
    final maps = await db.query(
      'drug_monographs',
      where: 'activeIngredient LIKE ?',
      whereArgs: ['%$ingredient%'],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return DrugMonograph.fromMap(maps.first);
  }

  // ============ DRUG INTERACTIONS ============

  /// Get all drug interactions
  Future<List<DrugInteraction>> getAllInteractions() async {
    if (_interactionsCache != null) return _interactionsCache!;
    
    final db = await _db.database;
    final maps = await db.query('drug_interactions');
    _interactionsCache = maps.map((m) => DrugInteraction.fromMap(m)).toList();
    return _interactionsCache!;
  }

  /// Check for interactions between two drugs
  Future<DrugInteraction?> checkInteraction(String drugA, String drugB) async {
    final db = await _db.database;
    final maps = await db.query(
      'drug_interactions',
      where: '(drugA LIKE ? AND drugB LIKE ?) OR (drugA LIKE ? AND drugB LIKE ?)',
      whereArgs: ['%$drugA%', '%$drugB%', '%$drugB%', '%$drugA%'],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return DrugInteraction.fromMap(maps.first);
  }

  /// Get all interactions for a drug
  Future<List<DrugInteraction>> getInteractionsForDrug(String drug) async {
    final db = await _db.database;
    final maps = await db.query(
      'drug_interactions',
      where: 'drugA LIKE ? OR drugB LIKE ?',
      whereArgs: ['%$drug%', '%$drug%'],
    );
    return maps.map((m) => DrugInteraction.fromMap(m)).toList();
  }

  /// Check interactions for a medicine against current cabinet
  Future<List<DrugInteraction>> checkInteractionsWithCabinet(
    String newDrugIngredient,
    List<String> currentIngredients,
  ) async {
    final interactions = <DrugInteraction>[];
    
    for (final current in currentIngredients) {
      final interaction = await checkInteraction(newDrugIngredient, current);
      if (interaction != null) {
        interactions.add(interaction);
      }
    }
    
    return interactions;
  }

  // ============ ESSENTIAL MEDICINE RULES ============

  /// Get all essential medicine rules
  Future<List<EssentialMedicineRule>> getAllRules() async {
    final db = await _db.database;
    final maps = await db.query('essential_medicine_rules');
    return maps.map((m) => EssentialMedicineRule.fromMap(m)).toList();
  }

  /// Get rules matching family conditions
  Future<List<EssentialMedicineRule>> getRelevantRules(
    Map<String, dynamic> familyHealthSummary,
  ) async {
    final allRules = await getAllRules();
    final relevantRules = <EssentialMedicineRule>[];

    for (final rule in allRules) {
      if (_matchesCondition(rule.targetCondition, familyHealthSummary)) {
        relevantRules.add(rule);
      }
    }

    // Sort by priority
    relevantRules.sort((a, b) {
      final priorityOrder = {'HIGH': 0, 'MEDIUM': 1, 'LOW': 2};
      return (priorityOrder[a.priority] ?? 3)
          .compareTo(priorityOrder[b.priority] ?? 3);
    });

    return relevantRules;
  }

  bool _matchesCondition(String condition, Map<String, dynamic> summary) {
    if (condition == 'EVERYONE') return true;
    if (condition == 'HAS_CHILD_UNDER_6') return summary['hasChildUnder6'] == true;
    if (condition == 'HAS_CHILD_UNDER_12') return summary['hasChildUnder12'] == true;
    if (condition == 'HAS_ELDERLY') return summary['hasElderly'] == true;
    if (condition == 'HAS_PREGNANT') return summary['hasPregnant'] == true;
    if (condition == 'HAS_BREASTFEEDING') return summary['hasBreastfeeding'] == true;
    if (condition == 'HAS_LIVER_ISSUE') return summary['hasLiverIssue'] == true;
    if (condition == 'HAS_KIDNEY_ISSUE') return summary['hasKidneyIssue'] == true;
    
    // Check for chronic conditions
    if (condition.startsWith('HAS_CHRONIC:')) {
      final chronicCondition = condition.replaceFirst('HAS_CHRONIC:', '');
      final conditions = summary['chronicConditions'] as List<String>? ?? [];
      return conditions.any((c) => 
        c.toLowerCase().contains(chronicCondition.toLowerCase()));
    }
    
    return false;
  }

  // ============ CACHE MANAGEMENT ============

  /// Clear all caches
  void clearCache() {
    _monographsCache = null;
    _interactionsCache = null;
    _groupsCache = null;
  }

  /// Get monograph count
  Future<int> getMonographCount() async {
    final db = await _db.database;
    final result = await db.rawQuery('SELECT COUNT(*) as cnt FROM drug_monographs');
    return result.first['cnt'] as int? ?? 0;
  }

  /// Get interaction count
  Future<int> getInteractionCount() async {
    final db = await _db.database;
    final result = await db.rawQuery('SELECT COUNT(*) as cnt FROM drug_interactions');
    return result.first['cnt'] as int? ?? 0;
  }
}

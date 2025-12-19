import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'app_database.dart';

/// Seeds the database with initial data from JSON assets
class DatabaseSeeder {
  static Future<void> seedDatabase(Database db) async {
    await _seedMedicineGroups(db);
    await _seedDrugMonographs(db);
    await _seedDrugInteractions(db);
    await _seedEssentialMedicineRules(db);
  }

  /// Seed medicine groups from JSON
  static Future<void> _seedMedicineGroups(Database db) async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/medicine_groups.json');
      final List<dynamic> groups = json.decode(jsonString);
      
      for (final group in groups) {
        await db.insert(
          'medicine_groups',
          {
            'id': group['id'],
            'label': group['label'],
            'iconKey': group['iconKey'] ?? 'pill',
            'colorKey': group['colorKey'] ?? 'blue',
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    } catch (e) {
      // Log error but don't crash - data can be added later
      print('Error seeding medicine groups: $e');
    }
  }

  /// Seed drug monographs from JSON
  static Future<void> _seedDrugMonographs(Database db) async {
    try {
      // Check if already seeded to prevent duplicates
      final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM drug_monographs'));
      if (count != null && count > 0) {
        return; // Already seeded
      }
      
      final jsonString = await rootBundle.loadString('assets/data/drug_monographs.json');
      final List<dynamic> monographs = json.decode(jsonString);
      
      for (final m in monographs) {
        await db.insert(
          'drug_monographs',
          {
            'activeIngredient': m['activeIngredient'] ?? m['active_ingredient'],
            'therapeuticClass': m['therapeuticClass'] ?? m['therapeutic_class'] ?? '',
            'indicationsSummary': m['indicationsSummary'] ?? m['indications_summary'] ?? '',
            'safetySummary': m['safetySummary'] ?? m['safety_summary'] ?? '',
            'commonSideEffects': m['commonSideEffects'] ?? m['common_side_effects'],
            'specialWarnings': m['specialWarnings'] ?? m['special_warnings'],
            'tags': m['tags'],
            'maxSingleDoseMg': m['maxSingleDoseMg'] ?? m['max_single_dose_mg'],
            'maxDailyDoseMg': m['maxDailyDoseMg'] ?? m['max_daily_dose_mg'],
            'minIntervalHours': m['minIntervalHours'] ?? m['min_interval_hours'],
            'childMaxMgPerKg': m['childMaxMgPerKg'] ?? m['child_max_mg_per_kg'],
            'childMaxDailyMgPerKg': m['childMaxDailyMgPerKg'] ?? m['child_max_daily_mg_per_kg'],
            'elderlyMaxDailyMg': m['elderlyMaxDailyMg'] ?? m['elderly_max_daily_mg'],
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    } catch (e) {
      print('Error seeding drug monographs: $e');
    }
  }

  /// Seed drug interactions from JSON
  static Future<void> _seedDrugInteractions(Database db) async {
    try {
      // Check if already seeded
      final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM drug_interactions'));
      if (count != null && count > 0) return;
      
      final jsonString = await rootBundle.loadString('assets/data/drug_interactions.json');
      final List<dynamic> interactions = json.decode(jsonString);
      
      for (final i in interactions) {
        await db.insert(
          'drug_interactions',
          {
            'drugA': i['drugA'] ?? i['drug_a'],
            'drugB': i['drugB'] ?? i['drug_b'],
            'severity': i['severity'] ?? 'LOW',
            'description': i['description'] ?? '',
            'recommendation': i['recommendation'] ?? '',
            'source': i['source'] ?? 'DrugBank/FDA',
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    } catch (e) {
      print('Error seeding drug interactions: $e');
    }
  }

  /// Seed essential medicine rules from JSON
  static Future<void> _seedEssentialMedicineRules(Database db) async {
    try {
      // Check if already seeded
      final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM essential_medicine_rules'));
      if (count != null && count > 0) return;
      
      final jsonString = await rootBundle.loadString('assets/data/essential_medicine_rules.json');
      final List<dynamic> rules = json.decode(jsonString);
      
      for (final r in rules) {
        await db.insert(
          'essential_medicine_rules',
          {
            'ruleId': r['ruleId'] ?? r['rule_id'],
            'targetCondition': r['targetCondition'] ?? r['target_condition'],
            'recommendedIngredients': r['recommendedIngredients'] ?? r['recommended_ingredients'],
            'priority': r['priority'],
            'reason': r['reason'],
            'categoryHint': r['categoryHint'] ?? r['category_hint'],
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    } catch (e) {
      print('Error seeding essential medicine rules: $e');
    }
  }

  /// Initialize database with seed data - call after database is created
  static Future<void> initializeIfNeeded() async {
    final db = await AppDatabase.instance.database;
    
    // Check if medicine_groups is empty
    final groups = await db.query('medicine_groups', limit: 1);
    if (groups.isEmpty) {
      await seedDatabase(db);
    }
  }
}

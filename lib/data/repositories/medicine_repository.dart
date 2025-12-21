import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';
import '../models/models.dart';


/// Repository for Medicine and Inventory operations
class MedicineRepository {
  final AppDatabase _db;

  MedicineRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  /// Expose database for advanced operations like transactions
  Future<Database> getDatabase() => _db.database;


  // ============ MEDICINE OPERATIONS ============

  /// Get all medicines
  Future<List<Medicine>> getAllMedicines() async {
    final db = await _db.database;
    final maps = await db.query('medicines', orderBy: 'name ASC');
    return maps.map((m) => Medicine.fromMap(m)).toList();
  }

  /// Get medicine by ID
  Future<Medicine?> getMedicineById(int id) async {
    final db = await _db.database;
    final maps = await db.query(
      'medicines',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Medicine.fromMap(maps.first);
  }

  /// Get medicines by group
  Future<List<Medicine>> getMedicinesByGroup(String groupId) async {
    final db = await _db.database;
    final maps = await db.query(
      'medicines',
      where: 'groupId = ?',
      whereArgs: [groupId],
      orderBy: 'name ASC',
    );
    return maps.map((m) => Medicine.fromMap(m)).toList();
  }

  /// Search medicines by name
  Future<List<Medicine>> searchMedicines(String query) async {
    final db = await _db.database;
    final maps = await db.query(
      'medicines',
      where: 'name LIKE ? OR brandName LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'name ASC',
    );
    return maps.map((m) => Medicine.fromMap(m)).toList();
  }

  /// Insert a medicine
  Future<int> insertMedicine(Medicine medicine) async {
    final db = await _db.database;
    return db.insert('medicines', medicine.toMap()..remove('id'));
  }

  /// Update a medicine
  Future<int> updateMedicine(Medicine medicine) async {
    final db = await _db.database;
    return db.update(
      'medicines',
      medicine.toMap(),
      where: 'id = ?',
      whereArgs: [medicine.id],
    );
  }

  /// Delete a medicine
  Future<int> deleteMedicine(int id) async {
    final db = await _db.database;
    return db.delete('medicines', where: 'id = ?', whereArgs: [id]);
  }

  // ============ INVENTORY OPERATIONS ============

  /// Get all inventory items for a cabinet
  Future<List<InventoryItem>> getInventoryByCabinet(int cabinetId) async {
    final db = await _db.database;
    final maps = await db.query(
      'inventory_items',
      where: 'cabinetId = ?',
      whereArgs: [cabinetId],
    );
    return maps.map((m) => InventoryItem.fromMap(m)).toList();
  }

  /// Get inventory item by ID
  Future<InventoryItem?> getInventoryById(int id) async {
    final db = await _db.database;
    final maps = await db.query(
      'inventory_items',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return InventoryItem.fromMap(maps.first);
  }

  /// Get inventory items for a medicine
  Future<List<InventoryItem>> getInventoryByMedicine(int medicineId) async {
    final db = await _db.database;
    final maps = await db.query(
      'inventory_items',
      where: 'medicineId = ?',
      whereArgs: [medicineId],
    );
    return maps.map((m) => InventoryItem.fromMap(m)).toList();
  }

  /// Insert inventory item
  Future<int> insertInventory(InventoryItem item) async {
    final db = await _db.database;
    return db.insert('inventory_items', item.toMap()..remove('id'));
  }

  /// Update inventory item
  Future<int> updateInventory(InventoryItem item) async {
    final db = await _db.database;
    return db.update(
      'inventory_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// Update inventory quantity
  Future<int> updateQuantity(int id, double newQuantity) async {
    final db = await _db.database;
    return db.update(
      'inventory_items',
      {'quantity': newQuantity},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete inventory item
  Future<int> deleteInventory(int id) async {
    final db = await _db.database;
    return db.delete('inventory_items', where: 'id = ?', whereArgs: [id]);
  }

  // ============ COMBINED OPERATIONS ============

  /// Get medicines with inventory for a cabinet
  Future<List<MedicineWithInventory>> getMedicinesWithInventory(int cabinetId) async {
    final db = await _db.database;
    final maps = await db.rawQuery('''
      SELECT m.*, i.id as invId, i.cabinetId, i.ownerMemberId, i.quantity, 
             i.unit, i.expiryDate, i.locationNote
      FROM medicines m
      INNER JOIN inventory_items i ON m.id = i.medicineId
      WHERE i.cabinetId = ?
      ORDER BY m.name ASC
    ''', [cabinetId]);

    return maps.map((m) {
      final medicine = Medicine.fromMap(m);
      
      // FIX: Robust date parsing to prevent crashes on corrupted entries
      DateTime? expiryDate;
      try {
        if (m['expiryDate'] != null) {
          expiryDate = DateTime.parse(m['expiryDate'] as String);
        }
      } catch (e) {
        debugPrint('Invalid expiry date format for medicine ID ${medicine.id}: ${m['expiryDate']}');
      }

      final inventory = InventoryItem(
        id: m['invId'] as int,
        medicineId: medicine.id,
        cabinetId: m['cabinetId'] as int,
        ownerMemberId: m['ownerMemberId'] as int?,
        quantity: (m['quantity'] as num).toDouble(),
        unit: m['unit'] as String,
        expiryDate: expiryDate,
        locationNote: m['locationNote'] as String?,
      );
      return MedicineWithInventory(medicine: medicine, inventory: inventory);
    }).toList();
  }

  /// Get medicines with inventory by group
  Future<List<MedicineWithInventory>> getMedicinesWithInventoryByGroup(
    int cabinetId,
    String groupId,
  ) async {
    final db = await _db.database;
    final maps = await db.rawQuery('''
      SELECT m.*, i.id as invId, i.cabinetId, i.ownerMemberId, i.quantity, 
             i.unit, i.expiryDate, i.locationNote
      FROM medicines m
      INNER JOIN inventory_items i ON m.id = i.medicineId
      WHERE i.cabinetId = ? AND m.groupId = ?
      ORDER BY m.name ASC
    ''', [cabinetId, groupId]);

    return maps.map((m) {
      final medicine = Medicine.fromMap(m);
      final inventory = InventoryItem(
        id: m['invId'] as int,
        medicineId: medicine.id,
        cabinetId: m['cabinetId'] as int,
        ownerMemberId: m['ownerMemberId'] as int?,
        quantity: (m['quantity'] as num).toDouble(),
        unit: m['unit'] as String,
        expiryDate: m['expiryDate'] != null
            ? DateTime.parse(m['expiryDate'] as String)
            : null,
        locationNote: m['locationNote'] as String?,
      );
      return MedicineWithInventory(medicine: medicine, inventory: inventory);
    }).toList();
  }

  /// Get expiring medicines (within N days)
  Future<List<MedicineWithInventory>> getExpiringMedicines(int cabinetId, int days) async {
    final db = await _db.database;
    final now = DateTime.now();
    final future = now.add(Duration(days: days));
    final maps = await db.rawQuery('''
      SELECT m.*, i.id as invId, i.cabinetId, i.ownerMemberId, i.quantity, 
             i.unit, i.expiryDate, i.locationNote
      FROM medicines m
      INNER JOIN inventory_items i ON m.id = i.medicineId
      WHERE i.cabinetId = ? 
        AND i.expiryDate IS NOT NULL 
        AND i.expiryDate <= ?
        AND i.expiryDate >= ?
      ORDER BY i.expiryDate ASC
    ''', [cabinetId, future.toIso8601String(), now.toIso8601String()]);

    return maps.map((m) {
      final medicine = Medicine.fromMap(m);
      final inventory = InventoryItem(
        id: m['invId'] as int,
        medicineId: medicine.id,
        cabinetId: m['cabinetId'] as int,
        ownerMemberId: m['ownerMemberId'] as int?,
        quantity: (m['quantity'] as num).toDouble(),
        unit: m['unit'] as String,
        expiryDate: DateTime.parse(m['expiryDate'] as String),
        locationNote: m['locationNote'] as String?,
      );
      return MedicineWithInventory(medicine: medicine, inventory: inventory);
    }).toList();
  }

  /// Get expired medicines
  Future<List<MedicineWithInventory>> getExpiredMedicines(int cabinetId) async {
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();
    final maps = await db.rawQuery('''
      SELECT m.*, i.id as invId, i.cabinetId, i.ownerMemberId, i.quantity, 
             i.unit, i.expiryDate, i.locationNote
      FROM medicines m
      INNER JOIN inventory_items i ON m.id = i.medicineId
      WHERE i.cabinetId = ? 
        AND i.expiryDate IS NOT NULL 
        AND i.expiryDate < ?
      ORDER BY i.expiryDate ASC
    ''', [cabinetId, now]);

    return maps.map((m) {
      final medicine = Medicine.fromMap(m);
      final inventory = InventoryItem(
        id: m['invId'] as int,
        medicineId: medicine.id,
        cabinetId: m['cabinetId'] as int,
        ownerMemberId: m['ownerMemberId'] as int?,
        quantity: (m['quantity'] as num).toDouble(),
        unit: m['unit'] as String,
        expiryDate: DateTime.parse(m['expiryDate'] as String),
        locationNote: m['locationNote'] as String?,
      );
      return MedicineWithInventory(medicine: medicine, inventory: inventory);
    }).toList();
  }

  /// Add medicine with inventory (combined operation)
  /// Prevents duplication if medicine already exists
  Future<int> addMedicineWithInventory({
    required Medicine medicine,
    required int cabinetId,
    required double quantity,
    required String unit,
    DateTime? expiryDate,
    String? locationNote,
    int? ownerMemberId,
  }) async {
    final db = await _db.database;
    return db.transaction((txn) async {
      // Check if medicine already exists (name + form + strength)
      final existing = await txn.query(
        'medicines',
        where: 'name = ? AND form = ? AND strength = ?',
        whereArgs: [medicine.name, medicine.form, medicine.strength],
        limit: 1,
      );

      int medicineId;
      if (existing.isNotEmpty) {
        medicineId = existing.first['id'] as int;
      } else {
        // Insert new medicine
        medicineId = await txn.insert('medicines', medicine.toMap()..remove('id'));
      }
      
      // Insert inventory item
      await txn.insert('inventory_items', {
        'medicineId': medicineId,
        'cabinetId': cabinetId,
        'ownerMemberId': ownerMemberId,
        'quantity': quantity,
        'unit': unit,
        'expiryDate': expiryDate?.toIso8601String(),
        'locationNote': locationNote,
      });

      return medicineId;
    });
  }
}

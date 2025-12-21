import '../database/app_database.dart';
import '../models/models.dart';
import '../services/drug_matcher.dart';

/// Repository for Emergency Kit operations
class EmergencyKitRepository {
  final AppDatabase _db;

  EmergencyKitRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  // ============ KIT OPERATIONS ============

  /// Get all emergency kits
  Future<List<EmergencyKit>> getAllKits() async {
    final db = await _db.database;
    final maps = await db.query('emergency_kits', orderBy: 'createdAt DESC');
    return maps.map((m) => EmergencyKit.fromMap(m)).toList();
  }

  /// Get kit by ID
  Future<EmergencyKit?> getKitById(int id) async {
    final db = await _db.database;
    final maps = await db.query(
      'emergency_kits',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return EmergencyKit.fromMap(maps.first);
  }

  /// Get kits by type
  Future<List<EmergencyKit>> getKitsByType(KitType type) async {
    final db = await _db.database;
    final maps = await db.query(
      'emergency_kits',
      where: 'type = ?',
      whereArgs: [type.name],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => EmergencyKit.fromMap(m)).toList();
  }

  /// Insert a kit
  Future<int> insertKit(EmergencyKit kit) async {
    final db = await _db.database;
    return db.insert('emergency_kits', kit.toMap()..remove('id'));
  }

  /// Update a kit
  Future<int> updateKit(EmergencyKit kit) async {
    final db = await _db.database;
    return db.update(
      'emergency_kits',
      kit.toMap(),
      where: 'id = ?',
      whereArgs: [kit.id],
    );
  }

  /// Mark kit as checked
  Future<int> markKitChecked(int id) async {
    final db = await _db.database;
    return db.update(
      'emergency_kits',
      {'lastCheckedAt': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete a kit
  Future<int> deleteKit(int id) async {
    final db = await _db.database;
    return db.delete('emergency_kits', where: 'id = ?', whereArgs: [id]);
  }

  // ============ KIT ITEM OPERATIONS ============

  /// Get items for a kit with real stock status
  Future<List<KitItem>> getItemsByKit(int kitId) async {
    final db = await _db.database;
    
    // Join with inventory_items to check real stock
    final maps = await db.rawQuery('''
      SELECT ki.*, 
             (SELECT SUM(quantity) FROM inventory_items WHERE medicineId = ki.medicineId) as totalQty,
             (SELECT MIN(expiryDate) FROM inventory_items WHERE medicineId = ki.medicineId) as minExpiry
      FROM kit_items ki
      WHERE ki.kitId = ?
    ''', [kitId]);
    
    final now = DateTime.now();
    
    return maps.map((m) {
      final baseItem = KitItem.fromMap(m);
      
      if (baseItem.medicineId == null) return baseItem;
      
      final totalQty = (m['totalQty'] as num?)?.toDouble() ?? 0.0;
      final minExpiryStr = m['minExpiry'] as String?;
      final isExpired = minExpiryStr != null && DateTime.parse(minExpiryStr).isBefore(now);
      
      return baseItem.copyWith(
        isInStock: totalQty >= baseItem.requiredQuantity,
        isExpired: isExpired,
      );
    }).toList();
  }

  /// Get item by ID
  Future<KitItem?> getItemById(int id) async {
    final db = await _db.database;
    final maps = await db.query(
      'kit_items',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return KitItem.fromMap(maps.first);
  }

  /// Insert a kit item
  Future<int> insertItem(KitItem item) async {
    final db = await _db.database;
    return db.insert('kit_items', item.toMap()..remove('id'));
  }

  /// Update a kit item
  Future<int> updateItem(KitItem item) async {
    final db = await _db.database;
    return db.update(
      'kit_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// Toggle item checked status
  Future<int> toggleItemChecked(int id) async {
    final item = await getItemById(id);
    if (item == null) return 0;
    
    final db = await _db.database;
    return db.update(
      'kit_items',
      {'isChecked': item.isChecked ? 0 : 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete a kit item
  Future<int> deleteItem(int id) async {
    final db = await _db.database;
    return db.delete('kit_items', where: 'id = ?', whereArgs: [id]);
  }

  // ============ COMBINED OPERATIONS ============

  /// Get kit with items
  Future<EmergencyKitWithItems?> getKitWithItems(int kitId) async {
    final kit = await getKitById(kitId);
    if (kit == null) return null;
    
    final items = await getItemsByKit(kitId);
    return EmergencyKitWithItems(kit: kit, items: items);
  }

  /// Get all kits with items
  Future<List<EmergencyKitWithItems>> getAllKitsWithItems() async {
    final kits = await getAllKits();
    final result = <EmergencyKitWithItems>[];
    
    for (final kit in kits) {
      final items = await getItemsByKit(kit.id);
      result.add(EmergencyKitWithItems(kit: kit, items: items));
    }
    
    return result;
  }

  /// Create kit with preset items
  Future<int> createKitWithPresetItems(
    String name,
    KitType type,
    List<String> presetItems,
  ) async {
    final db = await _db.database;
    
    return db.transaction((txn) async {
      // Insert kit
      final kitId = await txn.insert('emergency_kits', {
        'name': name,
        'type': type.name,
        'iconEmoji': _getKitEmoji(type),
        'createdAt': DateTime.now().toIso8601String(),
      });
      
      // Insert preset items
      for (final itemLabel in presetItems) {
        await txn.insert('kit_items', {
          'kitId': kitId,
          'categoryLabel': itemLabel,
          'isChecked': 0,
          'requiredQuantity': 1,
        });
      }
      
      return kitId;
    });
  }

  String _getKitEmoji(KitType type) {
    switch (type) {
      case KitType.travel:
        return '✈️';
      case KitType.car:
        return '🚗';
      case KitType.kids:
        return '👶';
      case KitType.elderly:
        return '👴';
      case KitType.custom:
        return '🎒';
    }
  }

  // ============ KIT INTELLIGENCE ============

  /// Sync kit items with cabinet inventory by matching labels to medicine names/ingredients
  Future<int> syncKitWithCabinet(int kitId) async {
    final db = await _db.database;
    
    // 1. Get all medicines in the cabinet (name and ID)
    final medMaps = await db.query('medicines', columns: ['id', 'name']);
    if (medMaps.isEmpty) return 0;
    
    final medNames = medMaps.map((m) => m['name'] as String).toList();
    final medIdMap = {for (var m in medMaps) m['name'] as String: m['id'] as int};
    
    // 2. Get all items in this kit
    final items = await getItemsByKit(kitId);
    if (items.isEmpty) return 0;
    
    final matcher = DrugMatcher();
    int syncCount = 0;
    
    for (final item in items) {
      // Find best match for the categoryLabel (e.g., "Paracetamol") in our cabinet
      final match = matcher.findBestMatch(item.categoryLabel, medNames, minConfidence: 0.7);
      
      if (match != null) {
        final matchedId = medIdMap[match.matchedName];
        if (matchedId != null && matchedId != item.medicineId) {
          await db.update(
            'kit_items',
            {'medicineId': matchedId},
            where: 'id = ?',
            whereArgs: [item.id],
          );
          syncCount++;
        }
      }
    }
    
    return syncCount;
  }
}

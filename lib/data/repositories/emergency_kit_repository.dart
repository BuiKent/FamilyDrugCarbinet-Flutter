import '../database/app_database.dart';
import '../models/models.dart';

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

  /// Get items for a kit
  Future<List<KitItem>> getItemsByKit(int kitId) async {
    final db = await _db.database;
    final maps = await db.query(
      'kit_items',
      where: 'kitId = ?',
      whereArgs: [kitId],
    );
    return maps.map((m) => KitItem.fromMap(m)).toList();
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
}

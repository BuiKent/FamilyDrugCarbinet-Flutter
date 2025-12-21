import 'enums.dart';

/// Emergency Kit - a collection of medicines for specific purposes
class EmergencyKit {
  final int id;
  final String name; // "Kit du lịch"
  final KitType type;
  final String iconEmoji; // Display emoji
  final DateTime createdAt;
  final DateTime? lastCheckedAt;
  final String? notes;

  const EmergencyKit({
    this.id = 0,
    required this.name,
    required this.type,
    this.iconEmoji = '🎒',
    required this.createdAt,
    this.lastCheckedAt,
    this.notes,
  });

  EmergencyKit copyWith({
    int? id,
    String? name,
    KitType? type,
    String? iconEmoji,
    DateTime? createdAt,
    DateTime? lastCheckedAt,
    String? notes,
  }) {
    return EmergencyKit(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      iconEmoji: iconEmoji ?? this.iconEmoji,
      createdAt: createdAt ?? this.createdAt,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'iconEmoji': iconEmoji,
      'createdAt': createdAt.toIso8601String(),
      'lastCheckedAt': lastCheckedAt?.toIso8601String(),
      'notes': notes,
    };
  }

  factory EmergencyKit.fromMap(Map<String, dynamic> map) {
    return EmergencyKit(
      id: map['id'] as int,
      name: map['name'] as String,
      type: KitTypeExtension.fromString(map['type'] as String),
      iconEmoji: map['iconEmoji'] as String? ?? '🎒',
      createdAt: DateTime.parse(map['createdAt'] as String),
      lastCheckedAt: map['lastCheckedAt'] != null
          ? DateTime.parse(map['lastCheckedAt'] as String)
          : null,
      notes: map['notes'] as String?,
    );
  }
}

/// Item in an emergency kit
class KitItem {
  final int id;
  final int kitId;
  final String categoryLabel; // "Hạ sốt", "Bù nước", "Băng gạc"
  final int? medicineId; // Link to actual medicine if assigned
  final bool isChecked; // Packed/ready status
  final int requiredQuantity;
  final String? notes;
  
  // Dynamic status (not in DB)
  final bool isInStock;
  final bool isExpired;

  const KitItem({
    this.id = 0,
    required this.kitId,
    required this.categoryLabel,
    this.medicineId,
    this.isChecked = false,
    this.requiredQuantity = 1,
    this.notes,
    this.isInStock = true,
    this.isExpired = false,
  });

  KitItem copyWith({
    int? id,
    int? kitId,
    String? categoryLabel,
    int? medicineId,
    bool? isChecked,
    int? requiredQuantity,
    String? notes,
    bool? isInStock,
    bool? isExpired,
  }) {
    return KitItem(
      id: id ?? this.id,
      kitId: kitId ?? this.kitId,
      categoryLabel: categoryLabel ?? this.categoryLabel,
      medicineId: medicineId ?? this.medicineId,
      isChecked: isChecked ?? this.isChecked,
      requiredQuantity: requiredQuantity ?? this.requiredQuantity,
      notes: notes ?? this.notes,
      isInStock: isInStock ?? this.isInStock,
      isExpired: isExpired ?? this.isExpired,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kitId': kitId,
      'categoryLabel': categoryLabel,
      'medicineId': medicineId,
      'isChecked': isChecked ? 1 : 0,
      'requiredQuantity': requiredQuantity,
      'notes': notes,
    };
  }

  factory KitItem.fromMap(Map<String, dynamic> map) {
    return KitItem(
      id: map['id'] as int,
      kitId: map['kitId'] as int,
      categoryLabel: map['categoryLabel'] as String,
      medicineId: map['medicineId'] as int?,
      isChecked: (map['isChecked'] as int?) == 1,
      requiredQuantity: map['requiredQuantity'] as int? ?? 1,
      notes: map['notes'] as String?,
    );
  }
}

/// Emergency kit with its items
class EmergencyKitWithItems {
  final EmergencyKit kit;
  final List<KitItem> items;

  const EmergencyKitWithItems({
    required this.kit,
    required this.items,
  });

  int get id => kit.id;
  String get name => kit.name;
  KitType get type => kit.type;
  String get iconEmoji => kit.iconEmoji;

  /// Get progress percentage (0.0 - 1.0)
  double get progress {
    if (items.isEmpty) return 0.0;
    final checked = items.where((i) => i.isChecked).length;
    return checked / items.length;
  }

  /// Get number of checked items
  int get checkedCount => items.where((i) => i.isChecked).length;

  /// Get total items count
  int get totalCount => items.length;
}

/// Individual medicine item (Paracetamol 500mg, Oresol...)
class Medicine {
  final int id;
  final String name; // "Paracetamol 500mg"
  final String? brandName; // Commercial name
  final String form; // "Viên nén", "Siro"
  final String? strength; // "500mg"
  final String groupId; // FK -> MedicineGroup.id
  final int? monographId; // FK -> DrugMonograph.id
  final bool isPrescription;
  final bool isForChildren;
  final String? notes;

  const Medicine({
    this.id = 0,
    required this.name,
    this.brandName,
    required this.form,
    this.strength,
    required this.groupId,
    this.monographId,
    this.isPrescription = false,
    this.isForChildren = false,
    this.notes,
  });

  Medicine copyWith({
    int? id,
    String? name,
    String? brandName,
    String? form,
    String? strength,
    String? groupId,
    int? monographId,
    bool? isPrescription,
    bool? isForChildren,
    String? notes,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      brandName: brandName ?? this.brandName,
      form: form ?? this.form,
      strength: strength ?? this.strength,
      groupId: groupId ?? this.groupId,
      monographId: monographId ?? this.monographId,
      isPrescription: isPrescription ?? this.isPrescription,
      isForChildren: isForChildren ?? this.isForChildren,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'brandName': brandName,
      'form': form,
      'strength': strength,
      'groupId': groupId,
      'monographId': monographId,
      'isPrescription': isPrescription ? 1 : 0,
      'isForChildren': isForChildren ? 1 : 0,
      'notes': notes,
    };
  }

  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      id: map['id'] as int,
      name: map['name'] as String,
      brandName: map['brandName'] as String?,
      form: map['form'] as String,
      strength: map['strength'] as String?,
      groupId: map['groupId'] as String,
      monographId: map['monographId'] as int?,
      isPrescription: (map['isPrescription'] as int?) == 1,
      isForChildren: (map['isForChildren'] as int?) == 1,
      notes: map['notes'] as String?,
    );
  }
}

/// Inventory item - specific stock of a medicine in a cabinet
class InventoryItem {
  final int id;
  final int medicineId;
  final int cabinetId;
  final int? ownerMemberId; // Thuốc riêng của 1 người
  final double quantity; // 16
  final String unit; // "viên", "gói", "ml"
  final DateTime? expiryDate;
  final String? locationNote; // "Ngăn trên", "Hộc trái"...

  const InventoryItem({
    this.id = 0,
    required this.medicineId,
    required this.cabinetId,
    this.ownerMemberId,
    required this.quantity,
    required this.unit,
    this.expiryDate,
    this.locationNote,
  });

  /// Check if item is expired
  bool get isExpired {
    if (expiryDate == null) return false;
    return expiryDate!.isBefore(DateTime.now());
  }

  /// Check if item is expiring soon (within 30 days)
  bool get isExpiringSoon {
    if (expiryDate == null) return false;
    final now = DateTime.now();
    final thirtyDaysLater = now.add(const Duration(days: 30));
    return expiryDate!.isAfter(now) && expiryDate!.isBefore(thirtyDaysLater);
  }

  /// Days until expiry
  int? get daysUntilExpiry {
    if (expiryDate == null) return null;
    return expiryDate!.difference(DateTime.now()).inDays;
  }

  InventoryItem copyWith({
    int? id,
    int? medicineId,
    int? cabinetId,
    int? ownerMemberId,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    String? locationNote,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      cabinetId: cabinetId ?? this.cabinetId,
      ownerMemberId: ownerMemberId ?? this.ownerMemberId,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      expiryDate: expiryDate ?? this.expiryDate,
      locationNote: locationNote ?? this.locationNote,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicineId': medicineId,
      'cabinetId': cabinetId,
      'ownerMemberId': ownerMemberId,
      'quantity': quantity,
      'unit': unit,
      'expiryDate': expiryDate?.toIso8601String(),
      'locationNote': locationNote,
    };
  }

  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      id: map['id'] as int,
      medicineId: map['medicineId'] as int,
      cabinetId: map['cabinetId'] as int,
      ownerMemberId: map['ownerMemberId'] as int?,
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] as String,
      expiryDate: map['expiryDate'] != null
          ? DateTime.parse(map['expiryDate'] as String)
          : null,
      locationNote: map['locationNote'] as String?,
    );
  }
}

/// Combined Medicine with Inventory info for display
class MedicineWithInventory {
  final Medicine medicine;
  final InventoryItem inventory;

  const MedicineWithInventory({
    required this.medicine,
    required this.inventory,
  });

  int get id => medicine.id;
  String get name => medicine.name;
  String get form => medicine.form;
  String? get strength => medicine.strength;
  double get quantity => inventory.quantity;
  String get unit => inventory.unit;
  DateTime? get expiryDate => inventory.expiryDate;
  bool get isExpired => inventory.isExpired;
  bool get isExpiringSoon => inventory.isExpiringSoon;
  int? get daysUntilExpiry => inventory.daysUntilExpiry;
  bool get isPrescription => medicine.isPrescription;
  bool get isForChildren => medicine.isForChildren;
}

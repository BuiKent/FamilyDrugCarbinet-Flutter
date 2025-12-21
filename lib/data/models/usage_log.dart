import 'enums.dart';

/// Log of medicine usage and inventory changes
class UsageLog {
  final int id;
  final int medicineId;
  final int? memberId;
  final UsageActionType actionType;
  final double? amount; // +10, -2...
  final String? unit; // "viên"
  final DateTime at;
  final String? notes;

  const UsageLog({
    this.id = 0,
    required this.medicineId,
    this.memberId,
    required this.actionType,
    this.amount,
    this.unit,
    required this.at,
    this.notes,
  });

  UsageLog copyWith({
    int? id,
    int? medicineId,
    int? memberId,
    UsageActionType? actionType,
    double? amount,
    String? unit,
    DateTime? at,
    String? notes,
  }) {
    return UsageLog(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      memberId: memberId ?? this.memberId,
      actionType: actionType ?? this.actionType,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
      at: at ?? this.at,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicineId': medicineId,
      'memberId': memberId,
      'actionType': actionType.name,
      'amount': amount,
      'unit': unit,
      'at': at.toIso8601String(),
      'notes': notes,
    };
  }

  factory UsageLog.fromMap(Map<String, dynamic> map) {
    return UsageLog(
      id: map['id'] as int,
      medicineId: map['medicineId'] as int,
      memberId: map['memberId'] as int?,
      actionType: UsageActionTypeExtension.fromString(map['actionType'] as String),
      amount: (map['amount'] as num?)?.toDouble(),
      unit: map['unit'] as String?,
      at: DateTime.parse(map['at'] as String),
      notes: map['notes'] as String?,
    );
  }
}

/// Usage log with medicine name for display
class UsageLogWithMedicine {
  final UsageLog log;
  final String medicineName;
  final String? memberName;

  const UsageLogWithMedicine({
    required this.log,
    required this.medicineName,
    this.memberName,
  });

  int get id => log.id;
  UsageActionType get actionType => log.actionType;
  double? get amount => log.amount;
  String? get unit => log.unit;
  DateTime get at => log.at;
  String? get notes => log.notes;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medicineName': medicineName,
      'memberName': memberName,
      'actionType': actionType.name,
      'amount': amount,
      'unit': unit,
      'at': at.toIso8601String(),
      'notes': notes,
    };
  }
}

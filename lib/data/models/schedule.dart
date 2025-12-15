import 'enums.dart';

/// Medication schedule for reminders
class MedicationSchedule {
  final int id;
  final int medicineId;
  final int? memberId; // For whom (null = family)
  final double dosage; // 1, 2, 0.5...
  final String dosageUnit; // "viên", "ml"
  final int timesPerDay; // 1, 2, 3...
  final String reminderTimes; // JSON: ["07:00", "19:00"]
  final DateTime startDate;
  final DateTime? endDate; // null = ongoing
  final ScheduleStatus status;
  final String? notes;
  final DateTime createdAt;
  final bool subtractFromInventory; // Auto-deduct inventory

  const MedicationSchedule({
    this.id = 0,
    required this.medicineId,
    this.memberId,
    required this.dosage,
    required this.dosageUnit,
    required this.timesPerDay,
    required this.reminderTimes,
    required this.startDate,
    this.endDate,
    this.status = ScheduleStatus.active,
    this.notes,
    required this.createdAt,
    this.subtractFromInventory = true,
  });

  /// Parse reminder times from JSON string
  List<String> get reminderTimesList {
    // Simple parsing of JSON array string
    final trimmed = reminderTimes.replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
    if (trimmed.isEmpty) return [];
    return trimmed.split(',').map((e) => e.trim()).toList();
  }

  /// Check if schedule is ongoing (no end date)
  bool get isOngoing => endDate == null;

  /// Get days remaining
  int? get daysRemaining {
    if (endDate == null) return null;
    return endDate!.difference(DateTime.now()).inDays;
  }

  /// Get current day number
  int get currentDay {
    return DateTime.now().difference(startDate).inDays + 1;
  }

  /// Get total days (if limited)
  int? get totalDays {
    if (endDate == null) return null;
    return endDate!.difference(startDate).inDays + 1;
  }

  MedicationSchedule copyWith({
    int? id,
    int? medicineId,
    int? memberId,
    double? dosage,
    String? dosageUnit,
    int? timesPerDay,
    String? reminderTimes,
    DateTime? startDate,
    DateTime? endDate,
    ScheduleStatus? status,
    String? notes,
    DateTime? createdAt,
    bool? subtractFromInventory,
  }) {
    return MedicationSchedule(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      memberId: memberId ?? this.memberId,
      dosage: dosage ?? this.dosage,
      dosageUnit: dosageUnit ?? this.dosageUnit,
      timesPerDay: timesPerDay ?? this.timesPerDay,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      subtractFromInventory: subtractFromInventory ?? this.subtractFromInventory,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicineId': medicineId,
      'memberId': memberId,
      'dosage': dosage,
      'dosageUnit': dosageUnit,
      'timesPerDay': timesPerDay,
      'reminderTimes': reminderTimes,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'status': status.name,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'subtractFromInventory': subtractFromInventory ? 1 : 0,
    };
  }

  factory MedicationSchedule.fromMap(Map<String, dynamic> map) {
    return MedicationSchedule(
      id: map['id'] as int,
      medicineId: map['medicineId'] as int,
      memberId: map['memberId'] as int?,
      dosage: (map['dosage'] as num).toDouble(),
      dosageUnit: map['dosageUnit'] as String,
      timesPerDay: map['timesPerDay'] as int,
      reminderTimes: map['reminderTimes'] as String,
      startDate: DateTime.parse(map['startDate'] as String),
      endDate: map['endDate'] != null
          ? DateTime.parse(map['endDate'] as String)
          : null,
      status: ScheduleStatusExtension.fromString(map['status'] as String),
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      subtractFromInventory: (map['subtractFromInventory'] as int?) == 1,
    );
  }
}

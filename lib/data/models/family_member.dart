/// Family member with health information
class FamilyMember {
  final int id;
  final String name;
  final int? yearOfBirth;
  final double? weightKg;
  final String? notes;
  final bool hasLiverIssue;
  final bool hasKidneyIssue;
  final String? allergies; // Comma-separated
  final String? chronicConditions; // Comma-separated
  final bool isPregnant;
  final bool isBreastfeeding;

  const FamilyMember({
    this.id = 0,
    required this.name,
    this.yearOfBirth,
    this.weightKg,
    this.notes,
    this.hasLiverIssue = false,
    this.hasKidneyIssue = false,
    this.allergies,
    this.chronicConditions,
    this.isPregnant = false,
    this.isBreastfeeding = false,
  });

  /// Get age from year of birth
  int? get age {
    if (yearOfBirth == null) return null;
    return DateTime.now().year - yearOfBirth!;
  }

  /// Get list of allergies
  List<String> get allergyList {
    if (allergies == null || allergies!.isEmpty) return [];
    return allergies!.split(',').map((e) => e.trim()).toList();
  }

  /// Get list of chronic conditions
  List<String> get conditionList {
    if (chronicConditions == null || chronicConditions!.isEmpty) return [];
    return chronicConditions!.split(',').map((e) => e.trim()).toList();
  }

  /// Check if member is elderly (>60 years old)
  bool get isElderly => age != null && age! > 60;

  /// Check if member is a child (<12 years old)
  bool get isChild => age != null && age! < 12;

  FamilyMember copyWith({
    int? id,
    String? name,
    int? yearOfBirth,
    double? weightKg,
    String? notes,
    bool? hasLiverIssue,
    bool? hasKidneyIssue,
    String? allergies,
    String? chronicConditions,
    bool? isPregnant,
    bool? isBreastfeeding,
  }) {
    return FamilyMember(
      id: id ?? this.id,
      name: name ?? this.name,
      yearOfBirth: yearOfBirth ?? this.yearOfBirth,
      weightKg: weightKg ?? this.weightKg,
      notes: notes ?? this.notes,
      hasLiverIssue: hasLiverIssue ?? this.hasLiverIssue,
      hasKidneyIssue: hasKidneyIssue ?? this.hasKidneyIssue,
      allergies: allergies ?? this.allergies,
      chronicConditions: chronicConditions ?? this.chronicConditions,
      isPregnant: isPregnant ?? this.isPregnant,
      isBreastfeeding: isBreastfeeding ?? this.isBreastfeeding,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'yearOfBirth': yearOfBirth,
      'weightKg': weightKg,
      'notes': notes,
      'hasLiverIssue': hasLiverIssue ? 1 : 0,
      'hasKidneyIssue': hasKidneyIssue ? 1 : 0,
      'allergies': allergies,
      'chronicConditions': chronicConditions,
      'isPregnant': isPregnant ? 1 : 0,
      'isBreastfeeding': isBreastfeeding ? 1 : 0,
    };
  }

  factory FamilyMember.fromMap(Map<String, dynamic> map) {
    return FamilyMember(
      id: map['id'] as int,
      name: map['name'] as String,
      yearOfBirth: map['yearOfBirth'] as int?,
      weightKg: (map['weightKg'] as num?)?.toDouble(),
      notes: map['notes'] as String?,
      hasLiverIssue: (map['hasLiverIssue'] as int?) == 1,
      hasKidneyIssue: (map['hasKidneyIssue'] as int?) == 1,
      allergies: map['allergies'] as String?,
      chronicConditions: map['chronicConditions'] as String?,
      isPregnant: (map['isPregnant'] as int?) == 1,
      isBreastfeeding: (map['isBreastfeeding'] as int?) == 1,
    );
  }
}

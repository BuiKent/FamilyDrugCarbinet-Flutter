/// Drug reference/monograph information for active ingredients
class DrugMonograph {
  final int id;
  final String activeIngredient; // "Paracetamol"
  final String therapeuticClass; // "Giảm đau – hạ sốt"
  final String indicationsSummary; // Short description
  final String safetySummary; // General notes
  final String? commonSideEffects;
  final String? specialWarnings; // Pregnancy, liver, kidney...
  final String? tags; // "Sốt;Đau đầu;Đau cơ"

  // Safety dosing rules (for Rule-based Safety Check)
  final double? maxSingleDoseMg; // Max mg per single dose (adults)
  final double? maxDailyDoseMg; // Max mg per day (adults)
  final double? minIntervalHours; // Min hours between doses
  final double? childMaxMgPerKg; // Max mg/kg for children (<12y)
  final double? childMaxDailyMgPerKg; // Max daily mg/kg for children
  final double? elderlyMaxDailyMg; // Reduced max for elderly (>65y)

  const DrugMonograph({
    this.id = 0,
    required this.activeIngredient,
    required this.therapeuticClass,
    required this.indicationsSummary,
    required this.safetySummary,
    this.commonSideEffects,
    this.specialWarnings,
    this.tags,
    this.maxSingleDoseMg,
    this.maxDailyDoseMg,
    this.minIntervalHours,
    this.childMaxMgPerKg,
    this.childMaxDailyMgPerKg,
    this.elderlyMaxDailyMg,
  });

  /// Get list of tags
  List<String> get tagList {
    if (tags == null || tags!.isEmpty) return [];
    return tags!.split(';').map((e) => e.trim()).toList();
  }

  DrugMonograph copyWith({
    int? id,
    String? activeIngredient,
    String? therapeuticClass,
    String? indicationsSummary,
    String? safetySummary,
    String? commonSideEffects,
    String? specialWarnings,
    String? tags,
    double? maxSingleDoseMg,
    double? maxDailyDoseMg,
    double? minIntervalHours,
    double? childMaxMgPerKg,
    double? childMaxDailyMgPerKg,
    double? elderlyMaxDailyMg,
  }) {
    return DrugMonograph(
      id: id ?? this.id,
      activeIngredient: activeIngredient ?? this.activeIngredient,
      therapeuticClass: therapeuticClass ?? this.therapeuticClass,
      indicationsSummary: indicationsSummary ?? this.indicationsSummary,
      safetySummary: safetySummary ?? this.safetySummary,
      commonSideEffects: commonSideEffects ?? this.commonSideEffects,
      specialWarnings: specialWarnings ?? this.specialWarnings,
      tags: tags ?? this.tags,
      maxSingleDoseMg: maxSingleDoseMg ?? this.maxSingleDoseMg,
      maxDailyDoseMg: maxDailyDoseMg ?? this.maxDailyDoseMg,
      minIntervalHours: minIntervalHours ?? this.minIntervalHours,
      childMaxMgPerKg: childMaxMgPerKg ?? this.childMaxMgPerKg,
      childMaxDailyMgPerKg: childMaxDailyMgPerKg ?? this.childMaxDailyMgPerKg,
      elderlyMaxDailyMg: elderlyMaxDailyMg ?? this.elderlyMaxDailyMg,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'activeIngredient': activeIngredient,
      'therapeuticClass': therapeuticClass,
      'indicationsSummary': indicationsSummary,
      'safetySummary': safetySummary,
      'commonSideEffects': commonSideEffects,
      'specialWarnings': specialWarnings,
      'tags': tags,
      'maxSingleDoseMg': maxSingleDoseMg,
      'maxDailyDoseMg': maxDailyDoseMg,
      'minIntervalHours': minIntervalHours,
      'childMaxMgPerKg': childMaxMgPerKg,
      'childMaxDailyMgPerKg': childMaxDailyMgPerKg,
      'elderlyMaxDailyMg': elderlyMaxDailyMg,
    };
  }

  factory DrugMonograph.fromMap(Map<String, dynamic> map) {
    return DrugMonograph(
      id: map['id'] as int? ?? 0,
      activeIngredient: map['activeIngredient'] as String,
      therapeuticClass: map['therapeuticClass'] as String,
      indicationsSummary: map['indicationsSummary'] as String,
      safetySummary: map['safetySummary'] as String,
      commonSideEffects: map['commonSideEffects'] as String?,
      specialWarnings: map['specialWarnings'] as String?,
      tags: map['tags'] as String?,
      maxSingleDoseMg: (map['maxSingleDoseMg'] as num?)?.toDouble(),
      maxDailyDoseMg: (map['maxDailyDoseMg'] as num?)?.toDouble(),
      minIntervalHours: (map['minIntervalHours'] as num?)?.toDouble(),
      childMaxMgPerKg: (map['childMaxMgPerKg'] as num?)?.toDouble(),
      childMaxDailyMgPerKg: (map['childMaxDailyMgPerKg'] as num?)?.toDouble(),
      elderlyMaxDailyMg: (map['elderlyMaxDailyMg'] as num?)?.toDouble(),
    );
  }

  factory DrugMonograph.fromJson(Map<String, dynamic> json) {
    return DrugMonograph(
      id: json['id'] as int? ?? 0,
      activeIngredient: json['activeIngredient'] as String? ?? json['active_ingredient'] as String,
      therapeuticClass: json['therapeuticClass'] as String? ?? json['therapeutic_class'] as String? ?? '',
      indicationsSummary: json['indicationsSummary'] as String? ?? json['indications_summary'] as String? ?? '',
      safetySummary: json['safetySummary'] as String? ?? json['safety_summary'] as String? ?? '',
      commonSideEffects: json['commonSideEffects'] as String? ?? json['common_side_effects'] as String?,
      specialWarnings: json['specialWarnings'] as String? ?? json['special_warnings'] as String?,
      tags: json['tags'] as String?,
      maxSingleDoseMg: (json['maxSingleDoseMg'] ?? json['max_single_dose_mg'] as num?)?.toDouble(),
      maxDailyDoseMg: (json['maxDailyDoseMg'] ?? json['max_daily_dose_mg'] as num?)?.toDouble(),
      minIntervalHours: (json['minIntervalHours'] ?? json['min_interval_hours'] as num?)?.toDouble(),
      childMaxMgPerKg: (json['childMaxMgPerKg'] ?? json['child_max_mg_per_kg'] as num?)?.toDouble(),
      childMaxDailyMgPerKg: (json['childMaxDailyMgPerKg'] ?? json['child_max_daily_mg_per_kg'] as num?)?.toDouble(),
      elderlyMaxDailyMg: (json['elderlyMaxDailyMg'] ?? json['elderly_max_daily_mg'] as num?)?.toDouble(),
    );
  }
}

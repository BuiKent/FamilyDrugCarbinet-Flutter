/// Essential medicine rules for Health Twin feature
/// Recommends medicines based on family member profiles
class EssentialMedicineRule {
  final String ruleId; // "child_fever", "elderly_bp"
  final String targetCondition; // "HAS_CHILD_UNDER_12", "HAS_CHRONIC:Cao huyết áp"
  final String recommendedIngredients; // Comma-separated: "Paracetamol,Ibuprofen"
  final String priority; // "HIGH", "MEDIUM", "LOW"
  final String reason; // Explanation for the recommendation
  final String? categoryHint; // Optional group hint: "pain_fever"

  const EssentialMedicineRule({
    required this.ruleId,
    required this.targetCondition,
    required this.recommendedIngredients,
    required this.priority,
    required this.reason,
    this.categoryHint,
  });

  /// Get list of recommended ingredients
  List<String> get ingredientList {
    return recommendedIngredients.split(',').map((e) => e.trim()).toList();
  }

  /// Check if this is a high priority rule
  bool get isHighPriority => priority == 'HIGH';

  /// Check if this is a medium priority rule
  bool get isMediumPriority => priority == 'MEDIUM';

  /// Check if this is a low priority rule
  bool get isLowPriority => priority == 'LOW';

  Map<String, dynamic> toMap() {
    return {
      'ruleId': ruleId,
      'targetCondition': targetCondition,
      'recommendedIngredients': recommendedIngredients,
      'priority': priority,
      'reason': reason,
      'categoryHint': categoryHint,
    };
  }

  factory EssentialMedicineRule.fromMap(Map<String, dynamic> map) {
    return EssentialMedicineRule(
      ruleId: map['ruleId'] as String,
      targetCondition: map['targetCondition'] as String,
      recommendedIngredients: map['recommendedIngredients'] as String,
      priority: map['priority'] as String,
      reason: map['reason'] as String,
      categoryHint: map['categoryHint'] as String?,
    );
  }

  factory EssentialMedicineRule.fromJson(Map<String, dynamic> json) {
    return EssentialMedicineRule(
      ruleId: json['ruleId'] as String? ?? json['rule_id'] as String,
      targetCondition: json['targetCondition'] as String? ?? json['target_condition'] as String,
      recommendedIngredients: json['recommendedIngredients'] as String? ?? json['recommended_ingredients'] as String,
      priority: json['priority'] as String,
      reason: json['reason'] as String,
      categoryHint: json['categoryHint'] as String? ?? json['category_hint'] as String?,
    );
  }
}

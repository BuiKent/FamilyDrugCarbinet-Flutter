import '../data/models/models.dart';

/// Priority levels for medicine recommendations
enum RecommendationPriority {
  high,
  medium,
  low,
}

/// Status of a medicine recommendation
enum RecommendationStatus {
  fulfilled,  // All recommended medicines are in cabinet
  partial,    // Some medicines are available
  missing,    // No recommended medicines found
}

/// Essential medicine rule for HealthTwin analysis
class EssentialMedicineRule {
  final String ruleId;
  final String targetCondition; // EVERYONE, HAS_CHILD_UNDER_6, HAS_ELDERLY_OVER_60, etc.
  final String recommendedIngredients; // Comma-separated
  final String priority; // HIGH, MEDIUM, LOW
  final String reason;
  final String? categoryHint;

  const EssentialMedicineRule({
    required this.ruleId,
    required this.targetCondition,
    required this.recommendedIngredients,
    required this.priority,
    required this.reason,
    this.categoryHint,
  });

  List<String> get ingredientList =>
      recommendedIngredients.split(',').map((e) => e.trim()).toList();
}

/// Medicine recommendation result
class MedicineRecommendation {
  final String ruleId;
  final List<String> recommendedIngredients;
  final String reason;
  final RecommendationPriority priority;
  final String targetCondition;
  final List<String> matchedMemberNames;
  final RecommendationStatus status;
  final List<String> existingMedicines;
  final List<String> missingMedicines;
  final String? categoryHint;

  const MedicineRecommendation({
    required this.ruleId,
    required this.recommendedIngredients,
    required this.reason,
    required this.priority,
    required this.targetCondition,
    required this.matchedMemberNames,
    required this.status,
    this.existingMedicines = const [],
    this.missingMedicines = const [],
    this.categoryHint,
  });
}

/// Health Twin analysis result
class HealthTwinAnalysis {
  final List<MedicineRecommendation> recommendations;
  final int fulfilledCount;
  final int partialCount;
  final int missingCount;
  final int overallScore; // 0-100

  const HealthTwinAnalysis({
    required this.recommendations,
    required this.fulfilledCount,
    required this.partialCount,
    required this.missingCount,
    required this.overallScore,
  });

  int get totalRecommendations => recommendations.length;

  List<MedicineRecommendation> get criticalMissing => recommendations
      .where((r) =>
          r.status == RecommendationStatus.missing &&
          r.priority == RecommendationPriority.high)
      .toList();
}

/// Health Twin Helper - Analyzes medicine cabinet completeness
class HealthTwinHelper {
  /// Default medicine rules for Vietnamese households
  static List<EssentialMedicineRule> getDefaultRules() {
    return const [
      // For everyone
      EssentialMedicineRule(
        ruleId: 'fever_pain',
        targetCondition: 'EVERYONE',
        recommendedIngredients: 'Paracetamol,Ibuprofen',
        priority: 'HIGH',
        reason: 'Thuốc hạ sốt, giảm đau cơ bản',
        categoryHint: 'Hạ sốt - Giảm đau',
      ),
      EssentialMedicineRule(
        ruleId: 'wound_care',
        targetCondition: 'EVERYONE',
        recommendedIngredients: 'Povidone-iodine,Chlorhexidine',
        priority: 'HIGH',
        reason: 'Sát trùng vết thương',
        categoryHint: 'Sát trùng',
      ),
      EssentialMedicineRule(
        ruleId: 'allergy',
        targetCondition: 'EVERYONE',
        recommendedIngredients: 'Loratadine,Cetirizine',
        priority: 'MEDIUM',
        reason: 'Thuốc chống dị ứng',
        categoryHint: 'Dị ứng',
      ),
      EssentialMedicineRule(
        ruleId: 'digestive',
        targetCondition: 'EVERYONE',
        recommendedIngredients: 'Smecta,ORS,Omeprazole',
        priority: 'MEDIUM',
        reason: 'Thuốc tiêu hóa cơ bản',
        categoryHint: 'Tiêu hóa',
      ),
      // Children specific
      EssentialMedicineRule(
        ruleId: 'child_fever',
        targetCondition: 'HAS_CHILD_UNDER_12',
        recommendedIngredients: 'Paracetamol siro,Ibuprofen siro',
        priority: 'HIGH',
        reason: 'Thuốc hạ sốt dạng siro cho trẻ',
        categoryHint: 'Trẻ em',
      ),
      EssentialMedicineRule(
        ruleId: 'child_ors',
        targetCondition: 'HAS_CHILD_UNDER_6',
        recommendedIngredients: 'ORS,Oresol',
        priority: 'HIGH',
        reason: 'Bù nước cho trẻ tiêu chảy',
        categoryHint: 'Trẻ em',
      ),
      // Elderly specific
      EssentialMedicineRule(
        ruleId: 'elderly_bp',
        targetCondition: 'HAS_ELDERLY_OVER_60',
        recommendedIngredients: 'Máy đo huyết áp',
        priority: 'MEDIUM',
        reason: 'Theo dõi huyết áp người cao tuổi',
        categoryHint: 'Người cao tuổi',
      ),
    ];
  }

  /// Analyze family medicine cabinet completeness
  static HealthTwinAnalysis analyzeFamily({
    required List<FamilyMember> members,
    required List<MedicineWithInventory> currentInventory,
    List<EssentialMedicineRule>? rules,
  }) {
    final effectiveRules = rules ?? getDefaultRules();
    final recommendations = <MedicineRecommendation>[];

    // Get all active ingredients currently in cabinet
    final cabinetIngredients = currentInventory
        .map((item) => item.medicine.name.toLowerCase().trim())
        .toSet();

    // Check each rule
    for (final rule in effectiveRules) {
      final matchedMembers = _getMatchingMembers(rule.targetCondition, members);

      if (matchedMembers.isNotEmpty) {
        final recommendedList = rule.ingredientList;

        final existing = recommendedList.where((ingredient) {
          final ingredientLower = ingredient.toLowerCase();
          return cabinetIngredients.any((cabinet) =>
              cabinet.contains(ingredientLower) ||
              ingredientLower.contains(cabinet));
        }).toList();

        final missing = recommendedList
            .where((i) => !existing.contains(i))
            .toList();

        final status = missing.isEmpty
            ? RecommendationStatus.fulfilled
            : existing.isNotEmpty
                ? RecommendationStatus.partial
                : RecommendationStatus.missing;

        recommendations.add(MedicineRecommendation(
          ruleId: rule.ruleId,
          recommendedIngredients: recommendedList,
          reason: rule.reason,
          priority: _parsePriority(rule.priority),
          targetCondition: rule.targetCondition,
          matchedMemberNames: matchedMembers.map((m) => m.name).toList(),
          status: status,
          existingMedicines: existing,
          missingMedicines: missing,
          categoryHint: rule.categoryHint,
        ));
      }
    }

    // Sort by priority and status
    recommendations.sort((a, b) {
      // Missing/Partial first
      if (a.status == RecommendationStatus.fulfilled &&
          b.status != RecommendationStatus.fulfilled) {
        return 1;
      }
      if (a.status != RecommendationStatus.fulfilled &&
          b.status == RecommendationStatus.fulfilled) {
        return -1;
      }
      // Higher priority first
      return a.priority.index.compareTo(b.priority.index);
    });

    final fulfilledCount = recommendations
        .where((r) => r.status == RecommendationStatus.fulfilled)
        .length;
    final partialCount = recommendations
        .where((r) => r.status == RecommendationStatus.partial)
        .length;
    final missingCount = recommendations
        .where((r) => r.status == RecommendationStatus.missing)
        .length;

    // Calculate overall score
    final totalWeight = recommendations.fold<int>(
        0, (sum, r) => sum + _getPriorityWeight(r.priority));
    final fulfilledWeight = recommendations
        .where((r) => r.status == RecommendationStatus.fulfilled)
        .fold<int>(0, (sum, r) => sum + _getPriorityWeight(r.priority));
    final partialWeight = recommendations
        .where((r) => r.status == RecommendationStatus.partial)
        .fold<int>(0, (sum, r) => sum + _getPriorityWeight(r.priority) ~/ 2);

    final overallScore = totalWeight > 0
        ? ((fulfilledWeight + partialWeight) * 100 ~/ totalWeight).clamp(0, 100)
        : 100;

    return HealthTwinAnalysis(
      recommendations: recommendations,
      fulfilledCount: fulfilledCount,
      partialCount: partialCount,
      missingCount: missingCount,
      overallScore: overallScore,
    );
  }

  static List<FamilyMember> _getMatchingMembers(
    String condition,
    List<FamilyMember> members,
  ) {
    switch (condition) {
      case 'EVERYONE':
        return members;
      case 'HAS_CHILD_UNDER_6':
        return members.where((m) {
          final age = m.age;
          return age != null && age < 6;
        }).toList();
      case 'HAS_CHILD_UNDER_12':
        return members.where((m) {
          final age = m.age;
          return age != null && age < 12;
        }).toList();
      case 'HAS_ELDERLY_OVER_60':
        return members.where((m) {
          final age = m.age;
          return age != null && age >= 60;
        }).toList();
      case 'HAS_PREGNANT_MEMBER':
        return members.where((m) => m.isPregnant).toList();
      case 'HAS_BREASTFEEDING_MEMBER':
        return members.where((m) => m.isBreastfeeding).toList();
      case 'HAS_LIVER_ISSUE':
        return members.where((m) => m.hasLiverIssue).toList();
      case 'HAS_KIDNEY_ISSUE':
        return members.where((m) => m.hasKidneyIssue).toList();
      default:
        if (condition.startsWith('HAS_CHRONIC:')) {
          final targetCondition = condition.substring('HAS_CHRONIC:'.length);
          return members.where((m) {
            final chronic = m.chronicConditions?.toLowerCase() ?? '';
            return chronic.contains(targetCondition.toLowerCase());
          }).toList();
        }
        return [];
    }
  }

  static RecommendationPriority _parsePriority(String priority) {
    switch (priority.toUpperCase()) {
      case 'HIGH':
        return RecommendationPriority.high;
      case 'MEDIUM':
        return RecommendationPriority.medium;
      case 'LOW':
        return RecommendationPriority.low;
      default:
        return RecommendationPriority.medium;
    }
  }

  static int _getPriorityWeight(RecommendationPriority priority) {
    switch (priority) {
      case RecommendationPriority.high:
        return 3;
      case RecommendationPriority.medium:
        return 2;
      case RecommendationPriority.low:
        return 1;
    }
  }
}

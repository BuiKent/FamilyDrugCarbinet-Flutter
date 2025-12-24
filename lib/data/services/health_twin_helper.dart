import '../models/models.dart';
import '../../core/ocr/prescription_dictionary.dart';

/// Priority levels for recommendations
enum Priority { high, medium, low }

/// Status of a recommendation
enum RecommendationStatus {
  fulfilled,  // All recommended medicines in cabinet
  partial,    // Some medicines available
  missing,    // No recommended medicines found
}

/// Single medicine recommendation
class MedicineRecommendation {
  final String ruleId;
  final List<String> recommendedIngredients;
  final String reason;
  final Priority priority;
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

/// Result of health twin analysis
class HealthTwinAnalysis {
  final List<MedicineRecommendation> recommendations;
  final int fulfilledCount;
  final int partialCount;
  final int missingCount;
  final int healthScore; // 0-100

  const HealthTwinAnalysis({
    required this.recommendations,
    required this.fulfilledCount,
    required this.partialCount,
    required this.missingCount,
    required this.healthScore,
  });

  int get totalRecommendations => recommendations.length;

  List<MedicineRecommendation> get criticalMissing => recommendations
      .where((r) => r.status == RecommendationStatus.missing && r.priority == Priority.high)
      .toList();
}

/// Helper for Health Twin analysis
/// Analyzes family members against essential medicine rules
class HealthTwinHelper {
  
  /// Analyze family medicine needs
  HealthTwinAnalysis analyzeFamily({
    required List<FamilyMember> members,
    required List<MedicineWithInventory> currentInventory,
    required List<EssentialMedicineRule> rules,
  }) {
    final recommendations = <MedicineRecommendation>[];

    // Get all active ingredients currently in cabinet
    final cabinetIngredients = currentInventory
        .map((m) => m.medicine.name.toLowerCase().trim())
        .toSet();

    // Check each rule
    for (final rule in rules) {
      final matchedMembers = _getMatchingMembers(rule.targetCondition, members);

      if (matchedMembers.isNotEmpty) {
        final recommendedList = rule.recommendedIngredients
            .split(',')
            .map((i) => i.trim())
            .where((i) => i.isNotEmpty)
            .toList();

        final existing = recommendedList.where((ingredient) {
          final targetIng = ingredient.toLowerCase().trim();
          return currentInventory.any((item) {
            final medName = item.medicine.name.toLowerCase().trim();
            // 1. Direct match or contains
            if (medName.contains(targetIng)) return true;
            
            // 2. Brand name match (get ingredient from brand)
            final brandIngredient = PrescriptionDictionary.getIngredientFromBrand(medName);
            if (brandIngredient != null && brandIngredient.contains(targetIng)) return true;
            
            return false;
          });
        }).toList();

        final missing = recommendedList.where((i) => !existing.contains(i)).toList();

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

    // Sort by status (missing/partial first) then by priority (HIGH first)
    recommendations.sort((a, b) {
      final statusOrder = {
        RecommendationStatus.missing: 0,
        RecommendationStatus.partial: 1,
        RecommendationStatus.fulfilled: 2,
      };
      final priorityOrder = {
        Priority.high: 0,
        Priority.medium: 1,
        Priority.low: 2,
      };
      
      final statusCompare = statusOrder[a.status]!.compareTo(statusOrder[b.status]!);
      if (statusCompare != 0) return statusCompare;
      return priorityOrder[a.priority]!.compareTo(priorityOrder[b.priority]!);
    });

    final fulfilledCount = recommendations.where((r) => r.status == RecommendationStatus.fulfilled).length;
    final partialCount = recommendations.where((r) => r.status == RecommendationStatus.partial).length;
    final missingCount = recommendations.where((r) => r.status == RecommendationStatus.missing).length;

    // Calculate weighted score
    final totalWeight = recommendations.fold<int>(0, (sum, r) => sum + _getPriorityWeight(r.priority));
    final fulfilledWeight = recommendations
        .where((r) => r.status == RecommendationStatus.fulfilled)
        .fold<int>(0, (sum, r) => sum + _getPriorityWeight(r.priority));
    final partialWeight = recommendations
        .where((r) => r.status == RecommendationStatus.partial)
        .fold<int>(0, (sum, r) => sum + _getPriorityWeight(r.priority) ~/ 2);

    final healthScore = totalWeight > 0
        ? ((fulfilledWeight + partialWeight) * 100 ~/ totalWeight).clamp(0, 100)
        : 100;

    return HealthTwinAnalysis(
      recommendations: recommendations,
      fulfilledCount: fulfilledCount,
      partialCount: partialCount,
      missingCount: missingCount,
      healthScore: healthScore,
    );
  }

  /// Get members matching a condition
  List<FamilyMember> _getMatchingMembers(String condition, List<FamilyMember> members) {
    switch (condition) {
      case 'EVERYONE':
        return members;
      case 'HAS_CHILD_UNDER_6':
        return members.where((m) {
          final age = _getAge(m);
          return age != null && age < 6;
        }).toList();
      case 'HAS_CHILD_UNDER_12':
        return members.where((m) {
          final age = _getAge(m);
          return age != null && age < 12;
        }).toList();
      case 'HAS_ELDERLY_OVER_60':
        return members.where((m) {
          final age = _getAge(m);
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
            final conditions = m.chronicConditions?.split(',').map((c) => c.trim().toLowerCase()) ?? [];
            return conditions.any((c) => c == targetCondition.toLowerCase());
          }).toList();
        }
        return [];
    }
  }

  int? _getAge(FamilyMember member) {
    final yearOfBirth = member.yearOfBirth;
    if (yearOfBirth == null) return null;
    return DateTime.now().year - yearOfBirth;
  }

  Priority _parsePriority(String priority) {
    switch (priority.toUpperCase()) {
      case 'HIGH':
        return Priority.high;
      case 'MEDIUM':
        return Priority.medium;
      case 'LOW':
      default:
        return Priority.low;
    }
  }

  int _getPriorityWeight(Priority priority) {
    switch (priority) {
      case Priority.high:
        return 3;
      case Priority.medium:
        return 2;
      case Priority.low:
        return 1;
    }
  }
}

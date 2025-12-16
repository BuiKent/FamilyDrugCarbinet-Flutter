import '../data/models/models.dart';

/// Warning types for allergy/safety checking
enum WarningType {
  allergy,
  pregnancy,
  breastfeeding,
  liverIssue,
  kidneyIssue,
  chronicCondition,
  general,
}

/// Warning severity levels
enum WarningSeverity {
  low,
  medium,
  high,
}

/// Safety warning with type, args, and severity
class SafetyWarning {
  final WarningType type;
  final List<String> args;
  final WarningSeverity severity;

  const SafetyWarning({
    required this.type,
    this.args = const [],
    this.severity = WarningSeverity.medium,
  });
}

/// Allergy and safety warning checker
class AllergyWarningChecker {
  /// Check for allergy and health condition warnings
  static List<SafetyWarning> checkSafetyWarnings({
    FamilyMember? member,
    DrugMonograph? monograph,
    String? activeIngredient,
  }) {
    if (member == null) return [];

    final warnings = <SafetyWarning>[];

    // 1. Check allergies
    if (member.allergies != null && 
        member.allergies!.isNotEmpty && 
        activeIngredient != null && 
        activeIngredient.isNotEmpty) {
      final memberAllergies = member.allergies!
          .split(RegExp(r'[,;]'))
          .map((e) => e.trim().toLowerCase())
          .where((e) => e.isNotEmpty)
          .toList();
      final ingredientLower = activeIngredient.toLowerCase();

      final hasAllergy = memberAllergies.any((allergen) =>
          ingredientLower.contains(allergen) || allergen.contains(ingredientLower));

      if (hasAllergy) {
        warnings.add(SafetyWarning(
          type: WarningType.allergy,
          args: [member.name, activeIngredient],
          severity: WarningSeverity.high,
        ));
      }
    }

    // 2. Check pregnancy
    if (member.isPregnant && monograph != null) {
      final hasPregnancyWarning = monograph.specialWarnings != null &&
          (monograph.specialWarnings!.toLowerCase().contains('thai') ||
           monograph.specialWarnings!.toLowerCase().contains('mang thai') ||
           monograph.specialWarnings!.toLowerCase().contains('pregnant'));

      if (hasPregnancyWarning) {
        warnings.add(const SafetyWarning(
          type: WarningType.pregnancy,
          severity: WarningSeverity.high,
        ));
      }
    }

    // 3. Check breastfeeding
    if (member.isBreastfeeding && monograph != null) {
      final hasBreastfeedingWarning = monograph.specialWarnings != null &&
          (monograph.specialWarnings!.toLowerCase().contains('cho con bú') ||
           monograph.specialWarnings!.toLowerCase().contains('nuôi con bằng sữa mẹ') ||
           monograph.specialWarnings!.toLowerCase().contains('breastfeed'));

      if (hasBreastfeedingWarning) {
        warnings.add(const SafetyWarning(
          type: WarningType.breastfeeding,
          severity: WarningSeverity.high,
        ));
      }
    }

    // 4. Check liver issues
    if (member.hasLiverIssue && monograph != null) {
      final hasLiverWarning = monograph.specialWarnings != null &&
          (monograph.specialWarnings!.toLowerCase().contains('gan') ||
           monograph.specialWarnings!.toLowerCase().contains('liver'));

      if (hasLiverWarning) {
        warnings.add(SafetyWarning(
          type: WarningType.liverIssue,
          args: [member.name],
          severity: WarningSeverity.medium,
        ));
      }
    }

    // 5. Check kidney issues
    if (member.hasKidneyIssue && monograph != null) {
      final hasKidneyWarning = monograph.specialWarnings != null &&
          (monograph.specialWarnings!.toLowerCase().contains('thận') ||
           monograph.specialWarnings!.toLowerCase().contains('kidney'));

      if (hasKidneyWarning) {
        warnings.add(SafetyWarning(
          type: WarningType.kidneyIssue,
          args: [member.name],
          severity: WarningSeverity.medium,
        ));
      }
    }

    // 6. Check chronic conditions overlap
    if (member.chronicConditions != null &&
        member.chronicConditions!.isNotEmpty &&
        monograph?.specialWarnings != null) {
      final conditions = member.chronicConditions!
          .split(RegExp(r'[,;]'))
          .map((e) => e.trim().toLowerCase())
          .where((e) => e.length > 3)
          .toList();
      final warningsLower = monograph!.specialWarnings!.toLowerCase();

      for (final condition in conditions) {
        if (warningsLower.contains(condition)) {
          warnings.add(SafetyWarning(
            type: WarningType.chronicCondition,
            args: [member.name, condition],
            severity: WarningSeverity.medium,
          ));
          break; // Only show one condition warning
        }
      }
    }

    return warnings;
  }

  /// Get the highest severity from a list of warnings
  static WarningSeverity? getHighestSeverity(List<SafetyWarning> warnings) {
    if (warnings.isEmpty) return null;
    return warnings
        .map((w) => w.severity)
        .reduce((a, b) => a.index > b.index ? a : b);
  }

  /// Check if any warning has HIGH severity
  static bool hasHighSeverityWarning(List<SafetyWarning> warnings) {
    return warnings.any((w) => w.severity == WarningSeverity.high);
  }
}

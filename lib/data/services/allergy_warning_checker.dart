import '../models/models.dart';

/// Warning types for safety checks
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
enum WarningSeverity { low, medium, high }

/// Safety warning with type, args for i18n, and severity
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

/// Checks for allergy and health condition warnings
class AllergyWarningChecker {

  /// Check all safety warnings for a member taking a medicine
  List<SafetyWarning> checkSafetyWarnings({
    FamilyMember? member,
    DrugMonograph? monograph,
    String? activeIngredient,
  }) {
    if (member == null) return [];

    final warnings = <SafetyWarning>[];

    // 1. Check allergies - CRITICAL: Use word-boundary matching to prevent
    // false positives like allergen "Ace" matching drug "Paracetamol"
    if (member.allergies != null && 
        member.allergies!.isNotEmpty && 
        activeIngredient != null && 
        activeIngredient.isNotEmpty) {
      
      final memberAllergies = member.allergies!
          .split(RegExp(r'[,;]'))
          .map((a) => a.trim().toLowerCase())
          .where((a) => a.length >= 3) // Minimum 3 chars to be meaningful
          .toList();
      
      // Tokenize the ingredient into words for precise matching
      final ingredientWords = activeIngredient.toLowerCase()
          .split(RegExp(r'[\s\-_/]+'))
          .where((w) => w.length >= 3)
          .toSet();

      for (final allergen in memberAllergies) {
        // Strategy 1: Exact word match (e.g., "penicillin" == "penicillin")
        if (ingredientWords.contains(allergen)) {
          warnings.add(SafetyWarning(
            type: WarningType.allergy,
            args: [member.name, activeIngredient],
            severity: WarningSeverity.high,
          ));
          break;
        }
        
        // Strategy 2: Word-start match for drug families
        // e.g., allergen "penicil" matches "penicillin", "penicillamine"
        final hasWordStartMatch = ingredientWords.any((word) => 
          word.startsWith(allergen) || allergen.startsWith(word));
        
        if (hasWordStartMatch && allergen.length >= 5) {
          warnings.add(SafetyWarning(
            type: WarningType.allergy,
            args: [member.name, activeIngredient],
            severity: WarningSeverity.high,
          ));
          break;
        }
      }
    }


    // 2. Check pregnancy
    if (member.isPregnant && monograph != null) {
      final hasPregnancyWarning = _checkForKeywords(
        monograph.specialWarnings,
        ['thai', 'mang thai', 'pregnant', 'pregnancy'],
      );

      if (hasPregnancyWarning) {
        warnings.add(const SafetyWarning(
          type: WarningType.pregnancy,
          severity: WarningSeverity.high,
        ));
      }
    }

    // 3. Check breastfeeding
    if (member.isBreastfeeding && monograph != null) {
      final hasBreastfeedingWarning = _checkForKeywords(
        monograph.specialWarnings,
        ['cho con bú', 'nuôi con bằng sữa mẹ', 'breastfeed', 'lactation'],
      );

      if (hasBreastfeedingWarning) {
        warnings.add(const SafetyWarning(
          type: WarningType.breastfeeding,
          severity: WarningSeverity.high,
        ));
      }
    }

    // 4. Check liver issues
    if (member.hasLiverIssue && monograph != null) {
      final hasLiverWarning = _checkForKeywords(
        monograph.specialWarnings,
        ['gan', 'liver', 'hepatic'],
      );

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
      final hasKidneyWarning = _checkForKeywords(
        monograph.specialWarnings,
        ['thận', 'kidney', 'renal'],
      );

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
          .map((c) => c.trim().toLowerCase())
          .where((c) => c.isNotEmpty)
          .toList();
      
      final warningsLower = monograph!.specialWarnings!.toLowerCase();

      for (final condition in conditions) {
        if (condition.length > 3 && warningsLower.contains(condition)) {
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

  /// Check if text contains any of the keywords
  bool _checkForKeywords(String? text, List<String> keywords) {
    if (text == null || text.isEmpty) return false;
    final textLower = text.toLowerCase();
    return keywords.any((keyword) => textLower.contains(keyword.toLowerCase()));
  }

  /// Get highest severity from warnings list
  WarningSeverity? getHighestSeverity(List<SafetyWarning> warnings) {
    if (warnings.isEmpty) return null;
    return warnings
        .map((w) => w.severity)
        .reduce((a, b) => a.index > b.index ? a : b);
  }

  /// Check if any warning has HIGH severity
  bool hasHighSeverityWarning(List<SafetyWarning> warnings) {
    return warnings.any((w) => w.severity == WarningSeverity.high);
  }
}

import '../models/models.dart';

/// Safety message types for dose checking
enum SafetyMessageType {
  exceedsSingleDose,
  exceedsDailyDose,
  intervalTooShort,
  exceedsChildDose,
  exceedsElderlyDose,
  missingWeight,
  generalWarning,
  noMonograph,
}

/// Safety message with type and args for i18n
class SafetyMessage {
  final SafetyMessageType type;
  final List<String> args;
  final List<String> detailArgs;

  const SafetyMessage({
    required this.type,
    this.args = const [],
    this.detailArgs = const [],
  });
}

/// Result of dose safety check
class SafetyCheckResult {
  final bool isAllowed;
  final List<SafetyMessage> warnings;
  final List<SafetyMessage> errors;

  const SafetyCheckResult({
    required this.isAllowed,
    required this.warnings,
    required this.errors,
  });

  bool get hasErrors => errors.isNotEmpty;
  bool get hasWarnings => warnings.isNotEmpty;
}

/// Comprehensive dose safety checker
/// Checks single dose, daily dose, interval, child/elderly limits
class DoseSafetyChecker {
  
  /// Check if a proposed dose is safe
  SafetyCheckResult checkDoseSafety({
    FamilyMember? member,
    DrugMonograph? monograph,
    required double proposedDoseMg,
    required List<UsageLog> recentLogs,
  }) {
    final warnings = <SafetyMessage>[];
    final errors = <SafetyMessage>[];

    if (monograph == null) {
      warnings.add(const SafetyMessage(type: SafetyMessageType.noMonograph));
      return SafetyCheckResult(isAllowed: true, warnings: warnings, errors: errors);
    }

    final isChild = member != null && _isChildMember(member);
    final isElderly = member != null && _isElderlyMember(member);

    // 1. Check single dose limit
    _checkSingleDoseLimit(monograph, proposedDoseMg, isChild, member, errors, warnings);

    // 2. Check 24h daily dose limit
    _checkDailyDoseLimit(monograph, proposedDoseMg, recentLogs, isChild, isElderly, member, errors);

    // 3. Check minimum interval
    _checkMinimumInterval(monograph, recentLogs, warnings);

    // 4. Check child weight-based dose
    if (member != null && isChild) {
      _checkChildWeightBasedDose(monograph, proposedDoseMg, member, errors, warnings);
    }

    // 5. Check elderly dose
    if (isElderly) {
      _checkElderlyDose(monograph, proposedDoseMg, recentLogs, warnings);
    }

    return SafetyCheckResult(
      isAllowed: errors.isEmpty,
      warnings: warnings,
      errors: errors,
    );
  }

  void _checkSingleDoseLimit(
    DrugMonograph monograph,
    double proposedDoseMg,
    bool isChild,
    FamilyMember? member,
    List<SafetyMessage> errors,
    List<SafetyMessage> warnings,
  ) {
    double? maxSingleDose;
    
    if (isChild && member?.weightKg != null && monograph.childMaxMgPerKg != null) {
      maxSingleDose = monograph.childMaxMgPerKg! * member!.weightKg!;
    } else {
      maxSingleDose = monograph.maxSingleDoseMg;
    }

    // Use epsilon tolerance to handle floating point precision issues
    // e.g., 500.00001 should NOT be treated as exceeding 500mg limit
    const epsilon = 0.01; // 0.01mg tolerance
    if (maxSingleDose != null && proposedDoseMg > (maxSingleDose + epsilon)) {
      errors.add(SafetyMessage(
        type: SafetyMessageType.exceedsSingleDose,
        args: [maxSingleDose.toStringAsFixed(0)],
        detailArgs: [proposedDoseMg.toStringAsFixed(0), maxSingleDose.toStringAsFixed(0)],
      ));
    }
  }

  void _checkDailyDoseLimit(
    DrugMonograph monograph,
    double proposedDoseMg,
    List<UsageLog> recentLogs,
    bool isChild,
    bool isElderly,
    FamilyMember? member,
    List<SafetyMessage> errors,
  ) {
    // Sum doses from last 24 hours
    final now = DateTime.now();
    final last24hTotal = recentLogs
        .where((log) => now.difference(log.at).inHours < 24)
        .fold<double>(0, (sum, log) => sum + (log.amount?.abs() ?? 0));

    double? maxDailyDose;
    
    if (isChild && member?.weightKg != null && monograph.childMaxDailyMgPerKg != null) {
      maxDailyDose = monograph.childMaxDailyMgPerKg! * member!.weightKg!;
    } else if (isElderly && monograph.elderlyMaxDailyMg != null) {
      maxDailyDose = monograph.elderlyMaxDailyMg;
    } else {
      maxDailyDose = monograph.maxDailyDoseMg;
    }

    if (maxDailyDose != null) {
      final totalAfterDose = last24hTotal + proposedDoseMg;
      // Use epsilon tolerance to handle floating point precision issues
      const epsilon = 0.01; // 0.01mg tolerance
      if (totalAfterDose > (maxDailyDose + epsilon)) {
        errors.add(SafetyMessage(
          type: SafetyMessageType.exceedsDailyDose,
          args: [maxDailyDose.toStringAsFixed(0)],
          detailArgs: [
            last24hTotal.toStringAsFixed(0),
            proposedDoseMg.toStringAsFixed(0),
            maxDailyDose.toStringAsFixed(0),
          ],
        ));
      }
    }
  }

  void _checkMinimumInterval(
    DrugMonograph monograph,
    List<UsageLog> recentLogs,
    List<SafetyMessage> warnings,
  ) {
    final minInterval = monograph.minIntervalHours;
    if (minInterval == null) return;

    // Find last dose
    final lastDose = recentLogs.isNotEmpty
        ? recentLogs.reduce((a, b) => a.at.isAfter(b.at) ? a : b)
        : null;

    if (lastDose != null) {
      final now = DateTime.now();
      final diffInMinutes = now.difference(lastDose.at).inMinutes;
      final hoursSinceLast = diffInMinutes / 60.0;

      if (hoursSinceLast < minInterval) {
        final remainingMinutes = ((minInterval - hoursSinceLast) * 60).toInt();
        final remainingHours = remainingMinutes ~/ 60;
        final remainingMins = remainingMinutes % 60;

        warnings.add(SafetyMessage(
          type: SafetyMessageType.intervalTooShort,
          args: [hoursSinceLast.toInt().toString(), (diffInMinutes % 60).toString()],
          detailArgs: [remainingHours.toString(), remainingMins.toString(), minInterval.toStringAsFixed(0)],
        ));
      }
    }
  }

  void _checkChildWeightBasedDose(
    DrugMonograph monograph,
    double proposedDoseMg,
    FamilyMember member,
    List<SafetyMessage> errors,
    List<SafetyMessage> warnings,
  ) {
    final weightKg = member.weightKg;
    if (weightKg == null) {
      warnings.add(SafetyMessage(
        type: SafetyMessageType.missingWeight,
        args: [member.name],
      ));
      return;
    }

    final maxForWeight = monograph.childMaxMgPerKg != null
        ? monograph.childMaxMgPerKg! * weightKg
        : null;

    if (maxForWeight != null && proposedDoseMg > maxForWeight) {
      errors.add(SafetyMessage(
        type: SafetyMessageType.exceedsChildDose,
        args: [
          proposedDoseMg.toStringAsFixed(0),
          maxForWeight.toStringAsFixed(0),
          weightKg.toStringAsFixed(0),
        ],
        detailArgs: [
          monograph.childMaxMgPerKg?.toStringAsFixed(0) ?? '0',
          weightKg.toStringAsFixed(0),
          maxForWeight.toStringAsFixed(0),
        ],
      ));
    }
  }

  void _checkElderlyDose(
    DrugMonograph monograph,
    double proposedDoseMg,
    List<UsageLog> recentLogs,
    List<SafetyMessage> warnings,
  ) {
    final elderlyMax = monograph.elderlyMaxDailyMg;
    final regularMax = monograph.maxDailyDoseMg;
    if (elderlyMax == null || regularMax == null) return;

    if (elderlyMax < regularMax) {
      final now = DateTime.now();
      final last24hTotal = recentLogs
          .where((log) => now.difference(log.at).inHours < 24)
          .fold<double>(0, (sum, log) => sum + (log.amount?.abs() ?? 0));

      final totalAfterDose = last24hTotal + proposedDoseMg;
      if (totalAfterDose > elderlyMax * 0.8) {
        warnings.add(SafetyMessage(
          type: SafetyMessageType.exceedsElderlyDose,
          detailArgs: [elderlyMax.toStringAsFixed(0)],
        ));
      }
    }
  }

  /// Check if member is a child (under 12)
  /// NOTE: Using yearOfBirth only. For more precision, add birthDate field.
  /// Current logic: If born in current year - 12 or later, they're a child.
  /// Edge case: A child born on Dec 31 could be incorrectly classified
  /// for a few hours on Jan 1 when the year changes.
  bool _isChildMember(FamilyMember member) {
    final yearOfBirth = member.yearOfBirth;
    if (yearOfBirth == null) return false;
    final now = DateTime.now();
    // Conservative: Consider 11-year-olds as children even late in year
    final approximateAge = now.year - yearOfBirth;
    return approximateAge < 12;
  }

  /// Check if member is elderly (65 or older)
  /// Using same yearOfBirth-based logic with documented limitations
  bool _isElderlyMember(FamilyMember member) {
    final yearOfBirth = member.yearOfBirth;
    if (yearOfBirth == null) return false;
    final now = DateTime.now();
    final approximateAge = now.year - yearOfBirth;
    return approximateAge >= 65;
  }
}

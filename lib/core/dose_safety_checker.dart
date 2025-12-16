import '../data/models/models.dart';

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

/// Safety message with localization support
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
    this.warnings = const [],
    this.errors = const [],
  });

  bool get hasErrors => errors.isNotEmpty;
  bool get hasWarnings => warnings.isNotEmpty;
}

/// Dose safety checker - validates proposed doses against drug monograph limits
class DoseSafetyChecker {
  /// Check if a proposed dose is safe for a member
  static SafetyCheckResult checkDoseSafety({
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

    // Check single dose limit
    _checkSingleDoseLimit(monograph, proposedDoseMg, isChild, member, errors, warnings);
    
    // Check daily dose limit
    _checkDailyDoseLimit(monograph, proposedDoseMg, recentLogs, isChild, isElderly, member, errors);
    
    // Check minimum interval
    _checkMinimumInterval(monograph, recentLogs, warnings);

    // Check child weight-based dose
    if (member != null && isChild) {
      _checkChildWeightBasedDose(monograph, proposedDoseMg, member, errors, warnings);
    }

    // Check elderly dose
    if (isElderly) {
      _checkElderlyDose(monograph, proposedDoseMg, recentLogs, warnings);
    }

    return SafetyCheckResult(
      isAllowed: errors.isEmpty,
      warnings: warnings,
      errors: errors,
    );
  }

  static void _checkSingleDoseLimit(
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

    if (maxSingleDose != null && proposedDoseMg > maxSingleDose) {
      errors.add(SafetyMessage(
        type: SafetyMessageType.exceedsSingleDose,
        args: [maxSingleDose.toInt().toString()],
        detailArgs: [proposedDoseMg.toInt().toString(), maxSingleDose.toInt().toString()],
      ));
    }
  }

  static void _checkDailyDoseLimit(
    DrugMonograph monograph,
    double proposedDoseMg,
    List<UsageLog> recentLogs,
    bool isChild,
    bool isElderly,
    FamilyMember? member,
    List<SafetyMessage> errors,
  ) {
    // Calculate total in last 24h
    final last24hTotal = recentLogs
        .where((log) => _isWithin24Hours(log.at))
        .fold<double>(0.0, (sum, log) => sum + (log.amount?.abs() ?? 0.0));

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
      if (totalAfterDose > maxDailyDose) {
        errors.add(SafetyMessage(
          type: SafetyMessageType.exceedsDailyDose,
          args: [maxDailyDose.toInt().toString()],
          detailArgs: [
            last24hTotal.toInt().toString(),
            proposedDoseMg.toInt().toString(),
            maxDailyDose.toInt().toString(),
          ],
        ));
      }
    }
  }

  static void _checkMinimumInterval(
    DrugMonograph monograph,
    List<UsageLog> recentLogs,
    List<SafetyMessage> warnings,
  ) {
    final minInterval = monograph.minIntervalHours;
    if (minInterval == null) return;

    // Find last dose
    final sortedLogs = List<UsageLog>.from(recentLogs)
      ..sort((a, b) => b.at.compareTo(a.at));
    
    if (sortedLogs.isEmpty) return;
    
    final lastDose = sortedLogs.first;
    final now = DateTime.now();
    final diffInMinutes = now.difference(lastDose.at).inMinutes;
    final hoursSinceLast = diffInMinutes / 60.0;

    if (hoursSinceLast < minInterval) {
      final remainingMinutesTotal = ((minInterval - hoursSinceLast) * 60).toInt();
      final remainingHours = remainingMinutesTotal ~/ 60;
      final remainingMinutes = remainingMinutesTotal % 60;
      
      final hoursPart = hoursSinceLast.toInt();
      final minutesPart = diffInMinutes % 60;
      
      warnings.add(SafetyMessage(
        type: SafetyMessageType.intervalTooShort,
        args: [hoursPart.toString(), minutesPart.toString()],
        detailArgs: [
          remainingHours.toString(),
          remainingMinutes.toString(),
          minInterval.toInt().toString(),
        ],
      ));
    }
  }

  static void _checkChildWeightBasedDose(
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
      final maxMgPerKg = monograph.childMaxMgPerKg ?? 0;
      errors.add(SafetyMessage(
        type: SafetyMessageType.exceedsChildDose,
        args: [
          proposedDoseMg.toInt().toString(),
          maxForWeight.toInt().toString(),
          weightKg.toInt().toString(),
        ],
        detailArgs: [
          maxMgPerKg.toInt().toString(),
          weightKg.toInt().toString(),
          maxForWeight.toInt().toString(),
        ],
      ));
    }
  }

  static void _checkElderlyDose(
    DrugMonograph monograph,
    double proposedDoseMg,
    List<UsageLog> recentLogs,
    List<SafetyMessage> warnings,
  ) {
    final elderlyMax = monograph.elderlyMaxDailyMg;
    final regularMax = monograph.maxDailyDoseMg;
    if (elderlyMax == null || regularMax == null) return;

    if (elderlyMax < regularMax) {
      final last24hTotal = recentLogs
          .where((log) => _isWithin24Hours(log.at))
          .fold<double>(0.0, (sum, log) => sum + (log.amount?.abs() ?? 0.0));

      final totalAfterDose = last24hTotal + proposedDoseMg;
      if (totalAfterDose > elderlyMax * 0.8) {
        warnings.add(SafetyMessage(
          type: SafetyMessageType.exceedsElderlyDose,
          detailArgs: [elderlyMax.toInt().toString()],
        ));
      }
    }
  }

  static bool _isChildMember(FamilyMember member) {
    final age = member.age;
    return age != null && age < 12;
  }

  static bool _isElderlyMember(FamilyMember member) {
    final age = member.age;
    return age != null && age >= 65;
  }

  static bool _isWithin24Hours(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime).inHours;
    return diff < 24;
  }
}

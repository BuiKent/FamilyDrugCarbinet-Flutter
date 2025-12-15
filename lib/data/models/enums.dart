/// Enums and types for the Family Drug Cabinet app

/// Types of usage actions logged for medicines
enum UsageActionType {
  tookDose,      // User took a dose of medicine
  addedStock,    // Added new stock to inventory
  removedExpired,// Removed expired medicine
  editedInfo     // Edited medicine information
}

/// Status of a medication schedule
enum ScheduleStatus {
  active,     // Currently running
  paused,     // Temporarily paused
  completed,  // Finished (end date reached)
  cancelled   // User cancelled
}

/// Kit type presets
enum KitType {
  travel,   // Du lịch
  car,      // Xe hơi
  kids,     // Trẻ nhỏ
  elderly,  // Người già
  custom    // Tùy chỉnh
}

/// Severity levels for drug interactions
enum InteractionSeverity {
  high,     // Tránh phối hợp - Nguy hiểm
  moderate, // Cần thận trọng - Theo dõi
  low       // Tương tác nhẹ - Có thể xảy ra
}

extension UsageActionTypeExtension on UsageActionType {
  String get name {
    switch (this) {
      case UsageActionType.tookDose:
        return 'TOOK_DOSE';
      case UsageActionType.addedStock:
        return 'ADDED_STOCK';
      case UsageActionType.removedExpired:
        return 'REMOVED_EXPIRED';
      case UsageActionType.editedInfo:
        return 'EDITED_INFO';
    }
  }

  static UsageActionType fromString(String value) {
    switch (value) {
      case 'TOOK_DOSE':
        return UsageActionType.tookDose;
      case 'ADDED_STOCK':
        return UsageActionType.addedStock;
      case 'REMOVED_EXPIRED':
        return UsageActionType.removedExpired;
      case 'EDITED_INFO':
        return UsageActionType.editedInfo;
      default:
        return UsageActionType.tookDose;
    }
  }
}

extension ScheduleStatusExtension on ScheduleStatus {
  String get name {
    switch (this) {
      case ScheduleStatus.active:
        return 'ACTIVE';
      case ScheduleStatus.paused:
        return 'PAUSED';
      case ScheduleStatus.completed:
        return 'COMPLETED';
      case ScheduleStatus.cancelled:
        return 'CANCELLED';
    }
  }

  static ScheduleStatus fromString(String value) {
    switch (value) {
      case 'ACTIVE':
        return ScheduleStatus.active;
      case 'PAUSED':
        return ScheduleStatus.paused;
      case 'COMPLETED':
        return ScheduleStatus.completed;
      case 'CANCELLED':
        return ScheduleStatus.cancelled;
      default:
        return ScheduleStatus.active;
    }
  }
}

extension KitTypeExtension on KitType {
  String get name {
    switch (this) {
      case KitType.travel:
        return 'TRAVEL';
      case KitType.car:
        return 'CAR';
      case KitType.kids:
        return 'KIDS';
      case KitType.elderly:
        return 'ELDERLY';
      case KitType.custom:
        return 'CUSTOM';
    }
  }

  static KitType fromString(String value) {
    switch (value) {
      case 'TRAVEL':
        return KitType.travel;
      case 'CAR':
        return KitType.car;
      case 'KIDS':
        return KitType.kids;
      case 'ELDERLY':
        return KitType.elderly;
      case 'CUSTOM':
        return KitType.custom;
      default:
        return KitType.custom;
    }
  }
}

extension InteractionSeverityExtension on InteractionSeverity {
  String get name {
    switch (this) {
      case InteractionSeverity.high:
        return 'HIGH';
      case InteractionSeverity.moderate:
        return 'MODERATE';
      case InteractionSeverity.low:
        return 'LOW';
    }
  }

  static InteractionSeverity fromString(String value) {
    switch (value) {
      case 'HIGH':
        return InteractionSeverity.high;
      case 'MODERATE':
        return InteractionSeverity.moderate;
      case 'LOW':
        return InteractionSeverity.low;
      default:
        return InteractionSeverity.low;
    }
  }
}

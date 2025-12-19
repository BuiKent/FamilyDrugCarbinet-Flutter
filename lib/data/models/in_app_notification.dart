import 'package:flutter/material.dart';

/// Types of in-app notifications
enum NotificationType {
  expiringMedicine,    // Medicine expiring soon
  lowStock,            // Low stock warning
  scheduledDose,       // Upcoming scheduled dose
  interactionWarning,  // Drug interaction detected
  refillReminder,      // Time to refill
}

/// Single notification item
class InAppNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final String? relatedId; // medicineId, scheduleId, etc.

  const InAppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.relatedId,
  });

  InAppNotification copyWith({bool? isRead}) {
    return InAppNotification(
      id: id,
      type: type,
      title: title,
      message: message,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      relatedId: relatedId,
    );
  }

  IconData get icon {
    switch (type) {
      case NotificationType.expiringMedicine:
        return Icons.schedule;
      case NotificationType.lowStock:
        return Icons.inventory_2_outlined;
      case NotificationType.scheduledDose:
        return Icons.alarm;
      case NotificationType.interactionWarning:
        return Icons.warning_amber_rounded;
      case NotificationType.refillReminder:
        return Icons.shopping_cart_outlined;
    }
  }

  Color get color {
    switch (type) {
      case NotificationType.expiringMedicine:
        return Colors.orange;
      case NotificationType.lowStock:
        return Colors.amber;
      case NotificationType.scheduledDose:
        return Colors.blue;
      case NotificationType.interactionWarning:
        return Colors.red;
      case NotificationType.refillReminder:
        return Colors.green;
    }
  }
}

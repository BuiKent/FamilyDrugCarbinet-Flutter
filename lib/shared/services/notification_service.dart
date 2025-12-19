import 'package:flutter/foundation.dart';
import '../../data/models/in_app_notification.dart';
import '../../data/database/app_database.dart';

/// Service to manage in-app notifications
class NotificationService extends ChangeNotifier {
  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;
  
  NotificationService._();
  
  final List<InAppNotification> _notifications = [];
  
  List<InAppNotification> get notifications => List.unmodifiable(_notifications);
  List<InAppNotification> get unreadNotifications => 
      _notifications.where((n) => !n.isRead).toList();
  int get unreadCount => unreadNotifications.length;
  bool get hasUnread => unreadCount > 0;
  
  /// Initialize and generate notifications from database
  Future<void> initialize() async {
    _notifications.clear();
    await _generateExpiringMedicineNotifications();
    await _generateLowStockNotifications();
    notifyListeners();
  }
  
  /// Generate notifications for medicines expiring soon (within 30 days)
  Future<void> _generateExpiringMedicineNotifications() async {
    try {
      final db = await AppDatabase.instance.database;
      final now = DateTime.now();
      final thirtyDaysLater = now.add(const Duration(days: 30));
      
      final medicines = await db.query(
        'medicines',
        where: 'expirationDate IS NOT NULL AND expirationDate != ""',
      );
      
      for (final m in medicines) {
        final expDateStr = m['expirationDate'] as String?;
        if (expDateStr == null || expDateStr.isEmpty) continue;
        
        try {
          final expDate = DateTime.parse(expDateStr);
          if (expDate.isAfter(now) && expDate.isBefore(thirtyDaysLater)) {
            final daysLeft = expDate.difference(now).inDays;
            _notifications.add(InAppNotification(
              id: 'exp_${m['id']}',
              type: NotificationType.expiringMedicine,
              title: m['name'] as String? ?? 'Medicine',
              message: 'Hết hạn sau $daysLeft ngày',
              createdAt: now,
              relatedId: m['id']?.toString(),
            ));
          }
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('Error generating expiring notifications: $e');
    }
  }
  
  /// Generate notifications for low stock medicines
  Future<void> _generateLowStockNotifications() async {
    try {
      final db = await AppDatabase.instance.database;
      final now = DateTime.now();
      
      final medicines = await db.query(
        'medicines',
        where: 'quantity IS NOT NULL AND quantity <= 5 AND quantity > 0',
      );
      
      for (final m in medicines) {
        final qty = m['quantity'] as num? ?? 0;
        _notifications.add(InAppNotification(
          id: 'low_${m['id']}',
          type: NotificationType.lowStock,
          title: m['name'] as String? ?? 'Medicine',
          message: 'Còn $qty ${m['unit'] ?? 'viên'}',
          createdAt: now,
          relatedId: m['id']?.toString(),
        ));
      }
    } catch (e) {
      debugPrint('Error generating low stock notifications: $e');
    }
  }
  
  /// Mark single notification as read
  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }
  
  /// Mark all notifications as read
  void markAllAsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
    notifyListeners();
  }
  
  /// Delete single notification
  void delete(String id) {
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }
  
  /// Clear all notifications
  void clearAll() {
    _notifications.clear();
    notifyListeners();
  }
  
  /// Refresh notifications from database
  Future<void> refresh() async {
    await initialize();
  }
}

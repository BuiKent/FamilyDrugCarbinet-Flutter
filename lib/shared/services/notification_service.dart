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
      
      // JOIN inventory_items with medicines to get expiry dates
      final items = await db.rawQuery('''
        SELECT m.id, m.name, i.expiryDate 
        FROM inventory_items i
        INNER JOIN medicines m ON i.medicineId = m.id
        WHERE i.expiryDate IS NOT NULL AND i.expiryDate != ""
      ''');
      
      for (final item in items) {
        final expDateStr = item['expiryDate'] as String?;
        if (expDateStr == null || expDateStr.isEmpty) continue;
        
        try {
          final expDate = DateTime.parse(expDateStr);
          if (expDate.isAfter(now) && expDate.isBefore(thirtyDaysLater)) {
            final daysLeft = expDate.difference(now).inDays;
            _notifications.add(InAppNotification(
              id: 'exp_${item['id']}',
              type: NotificationType.expiringMedicine,
              title: item['name'] as String? ?? 'Medicine',
              message: 'Hết hạn sau $daysLeft ngày',
              createdAt: now,
              relatedId: item['id']?.toString(),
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
      
      // JOIN inventory_items with medicines to get quantity
      final items = await db.rawQuery('''
        SELECT m.id, m.name, i.quantity, i.unit 
        FROM inventory_items i
        INNER JOIN medicines m ON i.medicineId = m.id
        WHERE i.quantity IS NOT NULL AND i.quantity <= 5 AND i.quantity > 0
      ''');
      
      for (final item in items) {
        final qty = item['quantity'] as num? ?? 0;
        _notifications.add(InAppNotification(
          id: 'low_${item['id']}',
          type: NotificationType.lowStock,
          title: item['name'] as String? ?? 'Medicine',
          message: 'Còn $qty ${item['unit'] ?? 'viên'}',
          createdAt: now,
          relatedId: item['id']?.toString(),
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

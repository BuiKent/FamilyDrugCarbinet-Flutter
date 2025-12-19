import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../data/models/in_app_notification.dart';
import '../../shared/services/notification_service.dart';
import '../../theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

/// Notification bell icon with badge and dropdown
class NotificationBell extends StatefulWidget {
  final Color? iconColor;
  
  const NotificationBell({super.key, this.iconColor});
  
  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  final _service = NotificationService.instance;
  OverlayEntry? _overlayEntry;
  final _layerLink = LayerLink();
  
  @override
  void initState() {
    super.initState();
    _service.addListener(_onNotificationsChanged);
    // Initialize on first load
    _service.initialize();
  }
  
  @override
  void dispose() {
    _service.removeListener(_onNotificationsChanged);
    _removeOverlay();
    super.dispose();
  }
  
  void _onNotificationsChanged() {
    if (mounted) setState(() {});
  }
  
  void _toggleDropdown() {
    if (_overlayEntry != null) {
      _removeOverlay();
    } else {
      _showOverlay();
    }
  }
  
  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
  
  void _showOverlay() {
    final overlay = Overlay.of(context);
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    
    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // Backdrop to close
          Positioned.fill(
            child: GestureDetector(
              onTap: _removeOverlay,
              behavior: HitTestBehavior.opaque,
              child: Container(color: Colors.transparent),
            ),
          ),
          // Dropdown
          Positioned(
            width: 320,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(-280 + size.width, size.height + 8),
              child: _NotificationDropdown(
                notifications: _service.notifications,
                onMarkAllRead: () {
                  _service.markAllAsRead();
                  _removeOverlay();
                },
                onDelete: (id) {
                  _service.delete(id);
                },
                onTap: (notification) {
                  _service.markAsRead(notification.id);
                  _removeOverlay();
                  // TODO: Navigate to related screen
                },
                onClose: _removeOverlay,
              ),
            ),
          ),
        ],
      ),
    );
    
    overlay.insert(_overlayEntry!);
  }
  
  @override
  Widget build(BuildContext context) {
    final hasUnread = _service.hasUnread;
    final unreadCount = _service.unreadCount;
    
    return CompositedTransformTarget(
      link: _layerLink,
      child: Badge(
        isLabelVisible: hasUnread,
        label: unreadCount > 9 ? const Text('9+') : Text('$unreadCount'),
        backgroundColor: Colors.red,
        child: IconButton(
          icon: Icon(
            hasUnread ? Icons.notifications_active : Icons.notifications_outlined,
            color: widget.iconColor,
          ),
          onPressed: _toggleDropdown,
          tooltip: 'Notifications',
        ),
      ),
    );
  }
}

/// Dropdown content showing notifications list
class _NotificationDropdown extends StatelessWidget {
  final List<InAppNotification> notifications;
  final VoidCallback onMarkAllRead;
  final void Function(String id) onDelete;
  final void Function(InAppNotification) onTap;
  final VoidCallback onClose;
  
  const _NotificationDropdown({
    required this.notifications,
    required this.onMarkAllRead,
    required this.onDelete,
    required this.onTap,
    required this.onClose,
  });
  
  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(12),
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      child: Container(
        constraints: const BoxConstraints(maxHeight: 400),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.1),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.1),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    copy.notificationsTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (notifications.isNotEmpty)
                    TextButton(
                      onPressed: onMarkAllRead,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        copy.notificationsMarkAllRead,
                        style: TextStyle(fontSize: 12, color: theme.colorScheme.primary),
                      ),
                    ),
                ],
              ),
            ),
            
            // List
            if (notifications.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.notifications_off_outlined,
                      size: 48,
                      color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      copy.notificationsEmpty,
                      style: TextStyle(
                        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notification = notifications[index];
                    return _NotificationTile(
                      notification: notification,
                      onTap: () => onTap(notification),
                      onDelete: () => onDelete(notification.id),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Single notification tile
class _NotificationTile extends StatelessWidget {
  final InAppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  
  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: notification.isRead 
                ? Colors.transparent 
                : notification.color.withValues(alpha: 0.08),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: notification.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  notification.icon,
                  color: notification.color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontWeight: notification.isRead 
                                  ? FontWeight.normal 
                                  : FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      notification.message,
                      style: TextStyle(
                        fontSize: 12,
                        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeago.format(notification.createdAt, locale: 'vi'),
                      style: TextStyle(
                        fontSize: 11,
                        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

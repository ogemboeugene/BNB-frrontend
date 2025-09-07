import '../../../../core/utils/base_provider.dart';
import '../../data/models/notification_models.dart';

/// Provider for managing notification state
class NotificationProvider extends BaseProvider {
  final NotificationService _notificationService;

  NotificationProvider(this._notificationService);

  List<AppNotification> _notifications = [];
  List<AppNotification> get notifications => _notifications;

  NotificationCount? _count;
  int get unreadCount => _count?.unread ?? 0;

  bool? _readFilter;
  bool? get readFilter => _readFilter;

  NotificationType? _typeFilter;
  NotificationType? get typeFilter => _typeFilter;

  int _currentPage = 1;
  bool _hasMorePages = true;
  bool get hasMorePages => _hasMorePages;

  /// Load notifications with optional filters
  Future<void> loadNotifications({
    bool refresh = false,
    bool? isRead,
    NotificationType? type,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _notifications.clear();
    }

    setLoading(true);
    try {
      // Simulated API call - replace with actual service call
      await Future.delayed(const Duration(milliseconds: 500));
      
      final mockNotifications = <AppNotification>[
        AppNotification(
          id: 1,
          title: 'New Booking',
          body: 'You have a new booking for Room 101',
          type: NotificationType.booking,
          isRead: false,
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
        AppNotification(
          id: 2,
          title: 'Payment Received',
          body: 'Payment received for booking #123',
          type: NotificationType.payment,
          isRead: true,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          readAt: DateTime.now().subtract(const Duration(hours: 12)),
        ),
      ];

      if (refresh) {
        _notifications = mockNotifications;
      } else {
        _notifications.addAll(mockNotifications);
      }

      _hasMorePages = false; // No more pages for demo
      clearError();
    } catch (e) {
      setError('Failed to load notifications: $e');
    } finally {
      setLoading(false);
    }
  }

  /// Load notification count
  Future<void> loadCount() async {
    try {
      // Simulated API call
      await Future.delayed(const Duration(milliseconds: 200));
      _count = const NotificationCount(total: 5, unread: 2);
      notifyListeners();
    } catch (e) {
      setError('Failed to load notification count: $e');
    }
  }

  /// Mark notification as read
  Future<void> markAsRead(int id) async {
    try {
      // Find and update notification
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1 && !_notifications[index].isRead) {
        _notifications[index] = _notifications[index].copyWith(
          isRead: true,
          readAt: DateTime.now(),
        );
        
        // Update count
        if (_count != null) {
          _count = NotificationCount(
            total: _count!.total,
            unread: _count!.unread - 1,
          );
        }
        
        notifyListeners();
      }
    } catch (e) {
      setError('Failed to mark notification as read: $e');
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      for (int i = 0; i < _notifications.length; i++) {
        if (!_notifications[i].isRead) {
          _notifications[i] = _notifications[i].copyWith(
            isRead: true,
            readAt: DateTime.now(),
          );
        }
      }
      
      // Update count
      if (_count != null) {
        _count = NotificationCount(
          total: _count!.total,
          unread: 0,
        );
      }
      
      notifyListeners();
    } catch (e) {
      setError('Failed to mark all notifications as read: $e');
    }
  }

  /// Delete notification
  Future<void> deleteNotification(int id) async {
    try {
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        final notification = _notifications[index];
        _notifications.removeAt(index);
        
        // Update count
        if (_count != null) {
          _count = NotificationCount(
            total: _count!.total - 1,
            unread: notification.isRead ? _count!.unread : _count!.unread - 1,
          );
        }
        
        notifyListeners();
      }
    } catch (e) {
      setError('Failed to delete notification: $e');
    }
  }

  /// Filter notifications by read status
  void filterByReadStatus(bool? isRead) {
    _readFilter = isRead;
    notifyListeners();
  }

  /// Filter notifications by type
  void filterByType(NotificationType? type) {
    _typeFilter = type;
    notifyListeners();
  }

  /// Clear all filters
  void clearFilters() {
    _readFilter = null;
    _typeFilter = null;
    notifyListeners();
  }
}

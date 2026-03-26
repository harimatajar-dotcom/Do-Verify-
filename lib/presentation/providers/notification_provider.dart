import 'package:flutter/foundation.dart';
import '../../data/repositories/notification_repository.dart';
import '../../domain/entities/notification_entity.dart';

/// Notification state
enum NotificationState { initial, loading, loaded, error }

/// Provider for notification state management
class NotificationProvider extends ChangeNotifier {
  final NotificationRepository _repository;

  NotificationState _state = NotificationState.initial;
  List<NotificationEntity> _notifications = [];
  int _unreadCount = 0;
  String? _error;

  NotificationProvider({NotificationRepository? repository})
      : _repository = repository ?? NotificationRepository();

  NotificationState get state => _state;
  List<NotificationEntity> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  String? get error => _error;
  bool get isLoading => _state == NotificationState.loading;

  List<NotificationEntity> get unreadNotifications =>
      _notifications.where((n) => !n.isRead).toList();

  List<NotificationEntity> get readNotifications =>
      _notifications.where((n) => n.isRead).toList();

  /// Fetch all notifications
  Future<void> fetchNotifications({bool updateUnreadCount = false}) async {
    _state = NotificationState.loading;
    _error = null;
    notifyListeners();

    try {
      final allNotifications = await _repository.getNotifications();
      // Filter out duplicates by ID
      final seenIds = <String>{};
      _notifications = allNotifications.where((n) {
        if (seenIds.contains(n.id)) {
          return false; // Duplicate, skip it
        }
        seenIds.add(n.id);
        return true;
      }).toList();
      // Only update unread count from local data if explicitly requested
      // or if API count hasn't been fetched yet
      if (updateUnreadCount) {
        _unreadCount = _notifications.where((n) => !n.isRead).length;
      }
      _state = NotificationState.loaded;
    } catch (e) {
      debugPrint('Notification fetch error: $e');
      _error = e.toString();
      // Keep empty list on error - no sample data
      _notifications = [];
      if (updateUnreadCount) {
        _unreadCount = 0;
      }
      _state = NotificationState.loaded;
    }
    notifyListeners();
  }

  /// Fetch unread count
  Future<void> fetchUnreadCount() async {
    try {
      _unreadCount = await _repository.getUnreadCount();
      notifyListeners();
    } catch (e) {
      debugPrint('Unread count fetch error: $e');
      // Set to 0 on error
      _unreadCount = 0;
    }
  }

  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _repository.markAsRead(notificationId);

      // Update local state
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
        _unreadCount = _notifications.where((n) => !n.isRead).length;
        notifyListeners();
      }
    } catch (e) {
      // Update locally even if API fails
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
        _unreadCount = _notifications.where((n) => !n.isRead).length;
        notifyListeners();
      }
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      await _repository.markAllAsRead();

      // Update local state
      _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
      _unreadCount = 0;
      notifyListeners();
    } catch (e) {
      // Update locally even if API fails
      _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
      _unreadCount = 0;
      notifyListeners();
    }
  }

  /// Delete notification
  Future<void> deleteNotification(String notificationId) async {
    final originalNotifications = List<NotificationEntity>.from(_notifications);

    // Optimistic update
    _notifications.removeWhere((n) => n.id == notificationId);
    _unreadCount = _notifications.where((n) => !n.isRead).length;
    notifyListeners();

    try {
      await _repository.deleteNotification(notificationId);
    } catch (e) {
      // Revert on error
      _notifications = originalNotifications;
      _unreadCount = _notifications.where((n) => !n.isRead).length;
      notifyListeners();
    }
  }

  /// Initialize with sample data (for demo/offline)
  void loadSampleData() {
    _notifications = NotificationEntity.sampleData();
    _unreadCount = _notifications.where((n) => !n.isRead).length;
    _state = NotificationState.loaded;
    notifyListeners();
  }

  /// Clear all notifications
  void clearAll() {
    _notifications = [];
    _unreadCount = 0;
    _state = NotificationState.initial;
    notifyListeners();
  }
}

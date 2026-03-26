import 'package:flutter/foundation.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../domain/entities/notification_entity.dart';
import '../services/auth_service.dart';

// ANSI color codes for console
const String _green = '\x1B[32m';
const String _red = '\x1B[31m';
const String _reset = '\x1B[0m';

/// Repository for notification operations
class NotificationRepository {
  final ApiClient _apiClient;
  final AuthService _authService;

  NotificationRepository({
    ApiClient? apiClient,
    AuthService? authService,
  })  : _apiClient = apiClient ?? ApiClient(),
        _authService = authService ?? AuthService();

  /// Get auth headers
  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await _authService.getToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  /// Get all notifications
  Future<List<NotificationEntity>> getNotifications() async {
    final headers = await _getAuthHeaders();

    try {
      final response = await _apiClient.get(
        ApiEndpoints.notifications,
        headers: headers,
      );

      List<dynamic> data;
      if (response is List) {
        data = response;
      } else {
        data = response['notifications'] ?? response['data'] ?? [];
      }

      debugPrint('$_green========== NOTIFICATIONS FETCHED ==========$_reset');
      debugPrint('$_green Count: ${data.length} $_reset');
      debugPrint('$_green============================================$_reset');

      return data.map((json) => NotificationEntity.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('$_red========== NOTIFICATIONS FETCH FAILED ==========$_reset');
      debugPrint('$_red Error: $e $_reset');
      debugPrint('$_red=================================================$_reset');
      rethrow;
    }
  }

  /// Get unread notification count
  Future<int> getUnreadCount() async {
    final headers = await _getAuthHeaders();

    try {
      final response = await _apiClient.get(
        ApiEndpoints.notificationsUnreadCount,
        headers: headers,
      );

      final count = response['count'] ?? response['unreadCount'] ?? 0;

      debugPrint('$_green========== UNREAD COUNT FETCHED ==========$_reset');
      debugPrint('$_green Count: $count $_reset');
      debugPrint('$_green===========================================$_reset');

      return count;
    } catch (e) {
      debugPrint('$_red========== UNREAD COUNT FETCH FAILED ==========$_reset');
      debugPrint('$_red Error: $e $_reset');
      debugPrint('$_red================================================$_reset');
      rethrow;
    }
  }

  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    final headers = await _getAuthHeaders();
    await _apiClient.patch(
      ApiEndpoints.notificationMarkRead(notificationId),
      headers: headers,
    );
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    final headers = await _getAuthHeaders();
    await _apiClient.patch(
      ApiEndpoints.notificationsReadAll,
      headers: headers,
    );
  }

  /// Delete notification
  Future<void> deleteNotification(String notificationId) async {
    final headers = await _getAuthHeaders();
    await _apiClient.delete(
      ApiEndpoints.notificationById(notificationId),
      headers: headers,
    );
  }
}

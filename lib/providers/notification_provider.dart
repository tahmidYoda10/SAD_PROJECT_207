import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationService _notificationService = NotificationService();

  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;

  // Getters
  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  bool get hasUnread => _unreadCount > 0;

  // ============ INITIALIZE ============
  Future<void> initialize() async {
    await _notificationService.initialize();
  }

  // ============ LOAD NOTIFICATIONS ============
  void loadNotifications(String userId) {
    _notificationService.getNotifications(userId).listen((notifications) {
      _notifications = notifications;
      notifyListeners();
    });

    // Load unread count
    _notificationService.getUnreadCount(userId).listen((count) {
      _unreadCount = count;
      notifyListeners();
    });
  }

  // ============ MARK AS READ ============
  Future<bool> markAsRead(String notificationId) async {
    final success = await _notificationService.markAsRead(notificationId);

    if (success) {
      // Update local list
      final index = _notifications.indexWhere(
              (n) => n.notificationId == notificationId
      );

      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
        notifyListeners();
      }
    }

    return success;
  }

  // ============ MARK ALL AS READ ============
  Future<bool> markAllAsRead(String userId) async {
    _isLoading = true;
    notifyListeners();

    final success = await _notificationService.markAllAsRead(userId);

    if (success) {
      // Update local list
      _notifications = _notifications.map((n) {
        return n.copyWith(isRead: true);
      }).toList();
    }

    _isLoading = false;
    notifyListeners();

    return success;
  }

  // ============ DELETE NOTIFICATION ============
  Future<bool> deleteNotification(String notificationId) async {
    final success = await _notificationService.deleteNotification(notificationId);

    if (success) {
      _notifications.removeWhere((n) => n.notificationId == notificationId);
      notifyListeners();
    }

    return success;
  }

  // ============ CLEAR ALL NOTIFICATIONS ============
  Future<bool> clearAll(String userId) async {
    _isLoading = true;
    notifyListeners();

    final success = await _notificationService.clearAllNotifications(userId);

    if (success) {
      _notifications.clear();
    }

    _isLoading = false;
    notifyListeners();

    return success;
  }

  // Clear all data (for logout)
  void clear() {
    _notifications.clear();
    _unreadCount = 0;
    _isLoading = false;
    notifyListeners();
  }
}
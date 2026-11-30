import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/notification_models.dart';
import '../data/mock_notifications_api.dart';

/// Notifications Cubit
class NotificationsCubit extends Cubit<NotificationsState> {
  final MockNotificationsApi _api = MockNotificationsApi();

  NotificationsCubit() : super(NotificationsLoading()) {
    _loadNotifications();
  }

  /// Load notifications (from Mock API)
  Future<void> _loadNotifications() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      // Load from Mock API
      final notifications = await _api.getUserNotifications('current_user');

      emit(
        NotificationsLoaded(
          notifications: notifications,
          filter: NotificationFilter.all,
        ),
      );
    } catch (e) {
      emit(NotificationsError(message: e.toString()));
    }
  }

  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    final currentState = state;
    if (currentState is! NotificationsLoaded) return;

    try {
      // Update in Mock API
      await _api.markAsRead(notificationId);

      final updatedNotifications = currentState.notifications
          .map(
            (notification) => notification.id == notificationId
                ? notification.copyWith(isRead: true)
                : notification,
          )
          .toList();

      emit(currentState.copyWith(notifications: updatedNotifications));
    } catch (e) {
      // Handle error silently
    }
  }

  /// Mark all as read
  Future<void> markAllAsRead() async {
    final currentState = state;
    if (currentState is! NotificationsLoaded) return;

    try {
      // Update all in Mock API
      await _api.markAllAsRead('current_user');

      final updatedNotifications = currentState.notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();

      emit(currentState.copyWith(notifications: updatedNotifications));
    } catch (e) {
      // Handle error silently
    }
  }

  /// Delete notification
  Future<void> deleteNotification(String notificationId) async {
    final currentState = state;
    if (currentState is! NotificationsLoaded) return;

    try {
      // Delete from Mock API
      await _api.deleteNotification(notificationId);

      final updatedNotifications = currentState.notifications
          .where((n) => n.id != notificationId)
          .toList();

      emit(currentState.copyWith(notifications: updatedNotifications));
    } catch (e) {
      // Handle error silently
    }
  }

  /// Clear all notifications
  Future<void> clearAll() async {
    final currentState = state;
    if (currentState is! NotificationsLoaded) return;

    try {
      // Clear all in Mock API
      await _api.deleteAllUserNotifications('current_user');

      emit(currentState.copyWith(notifications: []));
    } catch (e) {
      // Handle error silently
    }
  }

  /// Apply filter
  void applyFilter(NotificationFilter filter) {
    final currentState = state;
    if (currentState is! NotificationsLoaded) return;

    emit(currentState.copyWith(filter: filter));
  }

  /// Get filtered notifications
  List<AppNotification> getFilteredNotifications() {
    final currentState = state;
    if (currentState is! NotificationsLoaded) return [];

    switch (currentState.filter) {
      case NotificationFilter.all:
        return currentState.notifications;
      case NotificationFilter.unread:
        return currentState.notifications.where((n) => !n.isRead).toList();
      case NotificationFilter.approvals:
        return currentState.notifications
            .where(
              (n) =>
                  n.type == NotificationType.approvalRequest ||
                  n.type == NotificationType.approvalResponse,
            )
            .toList();
      case NotificationFilter.sales:
        return currentState.notifications
            .where((n) => n.type == NotificationType.saleCompleted)
            .toList();
      case NotificationFilter.installments:
        return currentState.notifications
            .where(
              (n) =>
                  n.type == NotificationType.installmentDue ||
                  n.type == NotificationType.installmentCollected,
            )
            .toList();
      case NotificationFilter.system:
        return currentState.notifications
            .where(
              (n) =>
                  n.type == NotificationType.systemAlert ||
                  n.type == NotificationType.priceUpdate ||
                  n.type == NotificationType.branchAlert,
            )
            .toList();
    }
  }

  /// Get unread count
  int getUnreadCount() {
    final currentState = state;
    if (currentState is! NotificationsLoaded) return 0;

    return currentState.notifications.where((n) => !n.isRead).length;
  }

  /// Refresh notifications
  Future<void> refreshNotifications() async {
    await _loadNotifications();
  }
}

/// Notifications State
abstract class NotificationsState {}

class NotificationsLoading extends NotificationsState {}

class NotificationsLoaded extends NotificationsState {
  final List<AppNotification> notifications;
  final NotificationFilter filter;
  NotificationsLoaded({required this.notifications, required this.filter});

  NotificationsLoaded copyWith({
    List<AppNotification>? notifications,
    NotificationFilter? filter,
  }) {
    return NotificationsLoaded(
      notifications: notifications ?? this.notifications,
      filter: filter ?? this.filter,
    );
  }
}

class NotificationsError extends NotificationsState {
  final String message;
  NotificationsError({required this.message});
}

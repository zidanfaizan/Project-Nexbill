import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../data/models/notification_model.dart';

class NotificationsState {
  final List<NotificationModel> notifications;
  final bool isLoading;
  final String? errorMessage;

  const NotificationsState({
    this.notifications = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  NotificationsState copyWith({
    List<NotificationModel>? notifications,
    bool? isLoading,
    String? errorMessage,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class NotificationsNotifier extends StateNotifier<NotificationsState> {
  final ApiClient _apiClient = ApiClient();

  NotificationsNotifier() : super(const NotificationsState()) {
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _apiClient.dio.get('/v1/notifications');

      if (response.statusCode == 200 && response.data['success'] == true) {
        final rawList = response.data['data'] as List? ?? [];
        final list = rawList.map((e) => NotificationModel.fromJson(e)).toList();
        state = state.copyWith(notifications: list, isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiClient.extractErrorMessage(e),
      );
    }
  }

  Future<void> markAsRead(int notificationId) async {
    try {
      final response = await _apiClient.dio.patch('/v1/notifications/$notificationId/read');
      if (response.statusCode == 200) {
        state = state.copyWith(
          notifications: state.notifications.map((n) {
            if (n.id == notificationId) {
              return NotificationModel(
                id: n.id,
                subscriptionId: n.subscriptionId,
                subscriptionName: n.subscriptionName,
                subscriptionCost: n.subscriptionCost,
                subscriptionDueDate: n.subscriptionDueDate,
                remindAt: n.remindAt,
                status: n.status,
                sentAt: n.sentAt,
                readAt: DateTime.now().toIso8601String(),
                isRead: true,
              );
            }
            return n;
          }).toList(),
        );
      }
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    try {
      final response = await _apiClient.dio.patch('/v1/notifications/read-all');
      if (response.statusCode == 200) {
        state = state.copyWith(
          notifications: state.notifications.map((n) {
            return NotificationModel(
              id: n.id,
              subscriptionId: n.subscriptionId,
              subscriptionName: n.subscriptionName,
              subscriptionCost: n.subscriptionCost,
              subscriptionDueDate: n.subscriptionDueDate,
              remindAt: n.remindAt,
              status: n.status,
              sentAt: n.sentAt,
              readAt: DateTime.now().toIso8601String(),
              isRead: true,
            );
          }).toList(),
        );
      }
    } catch (_) {}
  }
}

final notificationsProvider = StateNotifierProvider<NotificationsNotifier, NotificationsState>((ref) {
  return NotificationsNotifier();
});

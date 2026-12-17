import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/app_notification.dart';
import 'package:sumeya_hotel_app/data/repositories/notifications_repository.dart';

class NotificationsState {
  final List<AppNotification> notifications;
  final NotificationCategory? filter;

  const NotificationsState({required this.notifications, this.filter});

  int get unreadCount =>
      notifications.where((notification) => !notification.isRead).length;

  List<AppNotification> get filteredNotifications {
    if (filter == null) return notifications;
    return notifications
        .where((notification) => notification.category == filter)
        .toList();
  }

  NotificationsState copyWith({
    List<AppNotification>? notifications,
    NotificationCategory? filter,
    bool clearFilter = false,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      filter: clearFilter ? null : filter ?? this.filter,
    );
  }
}

class NotificationsNotifier extends Notifier<NotificationsState> {
  @override
  NotificationsState build() {
    final repository = ref.watch(notificationsRepositoryProvider);
    return NotificationsState(notifications: repository.notifications);
  }

  void setFilter(NotificationCategory? category) {
    state = state.copyWith(filter: category, clearFilter: category == null);
  }

  void markRead(String id) {
    final repository = ref.read(notificationsRepositoryProvider);
    repository.markRead(id);
    state = state.copyWith(notifications: repository.notifications);
  }

  void markAllRead() {
    final repository = ref.read(notificationsRepositoryProvider);
    repository.markAllRead();
    state = state.copyWith(notifications: repository.notifications);
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, NotificationsState>(
      NotificationsNotifier.new,
    );

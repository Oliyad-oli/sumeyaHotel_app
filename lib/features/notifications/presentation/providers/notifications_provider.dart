import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/app_notification.dart';
import 'package:sumeya_hotel_app/data/repositories/notifications_repository.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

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
    if (SupabaseService.isInitialized) {
      Future.microtask(loadRemoteNotifications);
    }
    return NotificationsState(notifications: repository.notifications);
  }

  Future<void> loadRemoteNotifications() async {
    if (!SupabaseService.isInitialized) return;
    try {
      final remote = await ref
          .read(notificationsRepositoryProvider)
          .fetchRemoteNotifications();
      state = state.copyWith(notifications: remote);
    } catch (_) {
      // Retain current state if network is unavailable.
    }
  }

  void setFilter(NotificationCategory? category) {
    state = state.copyWith(filter: category, clearFilter: category == null);
  }

  void markRead(String id) {
    final repository = ref.read(notificationsRepositoryProvider);
    repository.markRead(id);
    state = state.copyWith(notifications: repository.notifications);
    if (SupabaseService.isInitialized) {
      Future.microtask(() async {
        try {
          await repository.markReadRemote(id);
        } catch (_) {}
      });
    }
  }

  void markAllRead() {
    final repository = ref.read(notificationsRepositoryProvider);
    repository.markAllRead();
    state = state.copyWith(notifications: repository.notifications);
    if (SupabaseService.isInitialized) {
      Future.microtask(() async {
        try {
          await repository.markAllReadRemote();
        } catch (_) {}
      });
    }
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, NotificationsState>(
      NotificationsNotifier.new,
    );

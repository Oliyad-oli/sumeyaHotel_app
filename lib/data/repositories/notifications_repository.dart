import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/mock_data/notifications_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/app_notification.dart';

class NotificationsRepository {
  late List<AppNotification> _notifications;

  NotificationsRepository() {
    _notifications = NotificationsMockData.notifications();
  }

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  void markRead(String id) {
    final index = _notifications.indexWhere((item) => item.id == id);
    if (index == -1) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
  }

  void markAllRead() {
    _notifications = _notifications
        .map((notification) => notification.copyWith(isRead: true))
        .toList();
  }
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(),
);

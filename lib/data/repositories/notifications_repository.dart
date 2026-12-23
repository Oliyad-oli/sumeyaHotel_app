import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/mock_data/notifications_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/app_notification.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

class NotificationsRepository {
  late List<AppNotification> _notifications;

  NotificationsRepository() {
    _notifications = NotificationsMockData.notifications();
  }

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  Future<List<AppNotification>> fetchRemoteNotifications() async {
    if (!SupabaseService.isInitialized) return notifications;
    final client = SupabaseService.client;
    if (client.auth.currentUser == null) return const [];

    final rows = await client
        .from('notifications')
        .select('id, type, title, body, is_read, created_at')
        .order('created_at', ascending: false)
        .limit(50);

    final mapped = (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      return AppNotification(
        id: row['id'] as String,
        title: (row['title'] as String?) ?? '',
        message: (row['body'] as String?) ?? '',
        category: _parseCategory((row['type'] as String?) ?? 'system'),
        createdAt: DateTime.parse(row['created_at'] as String),
        isRead: (row['is_read'] as bool?) ?? false,
      );
    }).toList();

    _notifications = mapped;
    return notifications;
  }

  Future<void> markReadRemote(String id) async {
    if (!SupabaseService.isInitialized) return;
    final client = SupabaseService.client;
    if (client.auth.currentUser == null) return;
    await client
        .from('notifications')
        .update({
          'is_read': true,
          'read_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id);
  }

  Future<void> markAllReadRemote() async {
    if (!SupabaseService.isInitialized) return;
    final client = SupabaseService.client;
    final user = client.auth.currentUser;
    if (user == null) return;
    await client
        .from('notifications')
        .update({
          'is_read': true,
          'read_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('user_id', user.id)
        .eq('is_read', false);
  }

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

  static NotificationCategory _parseCategory(String value) {
    switch (value.toLowerCase()) {
      case 'booking':
        return NotificationCategory.booking;
      case 'payment':
        return NotificationCategory.payment;
      case 'service':
        return NotificationCategory.service;
      default:
        return NotificationCategory.system;
    }
  }
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(),
);

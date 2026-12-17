import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/data/models/app_notification.dart';
import 'package:sumeya_hotel_app/data/repositories/notifications_repository.dart';
import 'package:sumeya_hotel_app/features/notifications/presentation/providers/notifications_provider.dart';

void main() {
  test('notification repository provides booking, payment, service, and system alerts', () {
    final repository = NotificationsRepository();

    expect(repository.notifications, hasLength(4));
    expect(
      repository.notifications.map((item) => item.category),
      containsAll([
        NotificationCategory.booking,
        NotificationCategory.payment,
        NotificationCategory.service,
        NotificationCategory.system,
      ]),
    );
  });

  test('provider marks individual and all notifications read', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(notificationsProvider.notifier);

    expect(container.read(notificationsProvider).unreadCount, 2);
    notifier.markRead('ntf-1');
    expect(container.read(notificationsProvider).unreadCount, 1);

    notifier.markAllRead();
    expect(container.read(notificationsProvider).unreadCount, 0);
  });

  test('provider filters notifications by category', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(notificationsProvider.notifier);

    notifier.setFilter(NotificationCategory.payment);
    expect(
      container.read(notificationsProvider).filteredNotifications,
      hasLength(1),
    );
    expect(
      container
          .read(notificationsProvider)
          .filteredNotifications
          .first
          .category,
      NotificationCategory.payment,
    );
  });
}

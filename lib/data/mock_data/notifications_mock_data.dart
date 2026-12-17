import 'package:sumeya_hotel_app/data/models/app_notification.dart';

class NotificationsMockData {
  NotificationsMockData._();

  static List<AppNotification> notifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'ntf-1',
        title: 'Reservation Confirmed',
        message: 'Your stay at Sumeya Hotel is confirmed. Save your booking reference for self-service.',
        category: NotificationCategory.booking,
        createdAt: now.subtract(const Duration(hours: 1)),
        isRead: false,
      ),
      AppNotification(
        id: 'ntf-2',
        title: 'Payment Reminder',
        message: 'A balance is due before check-out. Please visit reception for payment details.',
        category: NotificationCategory.payment,
        createdAt: now.subtract(const Duration(hours: 5)),
        isRead: false,
      ),
      AppNotification(
        id: 'ntf-3',
        title: 'Room Service Delivered',
        message: 'Your room service order has been delivered. Enjoy your stay at Sumeya Hotel.',
        category: NotificationCategory.service,
        createdAt: now.subtract(const Duration(hours: 12)),
        isRead: true,
      ),
      AppNotification(
        id: 'ntf-4',
        title: 'Welcome to Sumeya Hotel',
        message: 'Your guest account is ready. Explore rooms, dining, and hotel services from the app.',
        category: NotificationCategory.system,
        createdAt: now.subtract(const Duration(days: 2)),
        isRead: true,
      ),
    ];
  }
}

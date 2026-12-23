import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/models/restaurant_order.dart';
import 'package:sumeya_hotel_app/data/models/service_request.dart';
import 'package:sumeya_hotel_app/data/repositories/bookings_repository.dart';
import 'package:sumeya_hotel_app/data/repositories/contact_repository.dart';
import 'package:sumeya_hotel_app/data/repositories/home_repository.dart';
import 'package:sumeya_hotel_app/data/repositories/notifications_repository.dart';
import 'package:sumeya_hotel_app/data/repositories/restaurant_repository.dart';
import 'package:sumeya_hotel_app/data/repositories/rooms_repository.dart';
import 'package:sumeya_hotel_app/data/repositories/services_repository.dart';
import 'package:sumeya_hotel_app/data/services/supabase_error_mapper.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/providers/bookings_provider.dart';
import 'package:sumeya_hotel_app/features/home/presentation/providers/home_provider.dart';
import 'package:sumeya_hotel_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:sumeya_hotel_app/features/restaurant/presentation/providers/restaurant_provider.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/providers/rooms_provider.dart';
import 'package:sumeya_hotel_app/features/services/presentation/providers/services_provider.dart';

void main() {
  group('Phase 5: Customer Modules Integration Tests', () {
    test('SupabaseErrorMapper converts Postgrest & Auth exceptions safely', () {
      expect(
        SupabaseErrorMapper.toUserMessage(
          const PostgrestException(message: 'permission denied for table bookings', code: '42501'),
        ),
        contains('do not have permission'),
      );

      expect(
        SupabaseErrorMapper.toUserMessage(
          const PostgrestException(message: 'No rooms available for the selected category and dates.', code: '23P01'),
        ),
        contains('No rooms are available'),
      );

      expect(
        SupabaseErrorMapper.toUserMessage(
          const AuthException('Invalid login credentials'),
        ),
        'Invalid email or password.',
      );
    });

    test('Module 2 (Home): Provider builds with default & fallback catalog data', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(homeProvider);
      expect(state.hotelInfo.name, contains('Sumeya'));
      expect(state.featuredRooms, isNotEmpty);
      expect(state.popularServices, isNotEmpty);
      expect(state.restaurantPreview, isNotEmpty);
    });

    test('Module 3 (Rooms): Provider loads categories, units, and applies filters', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(roomsProvider.notifier);
      expect(container.read(roomsProvider).allCategories, isNotEmpty);

      notifier.setSearchQuery('Deluxe');
      expect(container.read(roomsProvider).filteredCategories.every((c) => c.name.toLowerCase().contains('deluxe') || c.description.toLowerCase().contains('deluxe')), isTrue);

      notifier.resetFilters();
      expect(container.read(roomsProvider).searchQuery, isEmpty);
    });

    test('Module 4 (Bookings): Fallback local booking creation and cancellation', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(bookingsProvider.notifier);
      final categories = container.read(roomsProvider).allCategories;
      final category = categories.first;

      final now = DateTime.now();
      final draft = BookingDraft(
        categoryId: category.id,
        checkInDate: now.add(const Duration(days: 10)),
        checkOutDate: now.add(const Duration(days: 12)),
        guests: 1,
        rooms: 1,
        guestName: 'Integration Guest',
        guestEmail: 'guest@example.com',
        guestPhone: '+251911002233',
        nationality: 'Ethiopia',
        specialRequests: 'High floor',
      );

      final result = await notifier.create(draft);
      expect(result.booking, isNotNull);
      expect(result.booking?.status, BookingStatus.confirmed);
      expect(container.read(bookingsProvider).bookings.length, 1);

      final cancelResult = await notifier.cancel(result.booking!.id, 'Change of plans');
      expect(cancelResult.booking?.status, BookingStatus.cancelled);
      expect(container.read(bookingsProvider).bookings.first.status, BookingStatus.cancelled);
    });

    test('Module 7 (Services): Service request draft submission', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(servicesProvider.notifier);
      final services = container.read(servicesProvider).allServices;
      expect(services, isNotEmpty);

      final draft = ServiceRequestDraft(
        serviceId: services.first.id,
        guestName: 'Service Guest',
        phone: '+251911998877',
        roomNumber: '104',
        requestedFor: DateTime.now().add(const Duration(hours: 2)),
        notes: 'Extra pillows',
      );

      final req = await notifier.submitRequestAsync(draft);
      expect(req, isNotNull);
      expect(req?.guestName, 'Service Guest');
      expect(container.read(servicesProvider).requests.isNotEmpty, isTrue);
    });

    test('Module 8 (Restaurant): Restaurant order draft creation', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(restaurantProvider.notifier);
      final menu = container.read(restaurantProvider).menu;
      expect(menu, isNotEmpty);

      notifier.adjustQuantity(menu.first.id, 2);
      expect(container.read(restaurantProvider).orderTotal, menu.first.priceEtb * 2);

      final draft = RestaurantOrderDraft(
        guestName: 'Dining Guest',
        roomNumber: '202',
        deliveryType: RestaurantDeliveryType.roomService,
        quantities: container.read(restaurantProvider).quantities,
        notes: 'Mild spice',
      );

      final order = await notifier.submitOrderAsync(draft);
      expect(order, isNotNull);
      expect(order?.items.length, 1);
      expect(container.read(restaurantProvider).quantities, isEmpty);
    });

    test('Module 9 (Notifications): Unread count and mark read', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(notificationsProvider.notifier);
      final initialUnread = container.read(notificationsProvider).unreadCount;
      expect(initialUnread, greaterThanOrEqualTo(0));

      notifier.markAllRead();
      expect(container.read(notificationsProvider).unreadCount, 0);
    });

    test('Module 13 (Contact): Repository produces inquiry result', () async {
      const repo = ContactRepository();
      final result = await repo.submitInquiry(
        name: 'Contact Test',
        email: 'contact@example.com',
        phone: '+251900000000',
        message: 'Hello, this is a test inquiry message.',
      );
      expect(result.success, isTrue);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/core/routing/app_router.dart';
import 'package:sumeya_hotel_app/data/services/secure_storage_service.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/providers/authentication_provider.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/providers/bookings_provider.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/providers/rooms_provider.dart';

void main() {
  testWidgets('home route renders without authentication loading', (
    tester,
  ) async {
    final container = _createContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.go('/home');
    await tester.pumpAndSettle();

    expect(find.text('Book Your Stay'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('login, register, and profile routes render immediately', (
    tester,
  ) async {
    final container = _createContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    router.go('/login');
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    router.go('/register');
    await tester.pumpAndSettle();
    expect(find.text('Create Guest Account'), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    router.go('/profile');
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('profile route renders the signed-in profile dashboard', (
    tester,
  ) async {
    final container = _createContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await container
        .read(authenticationProvider.notifier)
        .login('guest@sumeyahotel.et', 'Sumeya@2026');
    router.go('/profile');
    await tester.pumpAndSettle();

    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Upcoming Reservations'), findsOneWidget);
    expect(find.text('Account Settings'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('profile booking action navigates to booking history', (
    tester,
  ) async {
    final container = _createContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await container
        .read(authenticationProvider.notifier)
        .login('guest@sumeyahotel.et', 'Sumeya@2026');
    router.go('/profile');
    await tester.pumpAndSettle();

    await tester.tap(find.text('View History'));
    await tester.pumpAndSettle();

    expect(find.text('Booking History'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile edit sheet saves without lifecycle assertion', (
    tester,
  ) async {
    final container = _createContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await container
        .read(authenticationProvider.notifier)
        .login('guest@sumeyahotel.et', 'Sumeya@2026');
    router.go('/profile');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Personal Information'), findsOneWidget);

    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Your profile has been updated.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'booking cancellation dialog closes without lifecycle assertion',
    (tester) async {
      final container = _createContainer();
      addTearDown(container.dispose);
      final router = container.read(appRouterProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      final category = container.read(roomsProvider).allCategories.first;
      final result = await container
          .read(bookingsProvider.notifier)
          .create(
            BookingDraft(
              categoryId: category.id,
              checkInDate: DateTime.now().add(const Duration(days: 10)),
              checkOutDate: DateTime.now().add(const Duration(days: 12)),
              guests: 1,
              rooms: 1,
              guestName: 'Test Guest',
              guestEmail: 'guest@example.com',
              guestPhone: '+251 91 000 0000',
              nationality: 'Ethiopia',
              specialRequests: '',
            ),
          );
      final booking = result.booking!;

      router.go('/bookings/details/${booking.id}');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel Reservation'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Cancelled'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

ProviderContainer _createContainer() {
  return ProviderContainer(
    overrides: [
      secureStorageProvider.overrideWithValue(_FakeSecureStorageService()),
    ],
  );
}

class _FakeSecureStorageService extends SecureStorageService {
  final Map<String, String> _store = {};

  @override
  Future<void> write({required String key, required String value}) async {
    _store[key] = value;
  }

  @override
  Future<String?> read(String key) async => _store[key];

  @override
  Future<void> delete(String key) async {
    _store.remove(key);
  }
}

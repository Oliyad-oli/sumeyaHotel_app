import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/core/routing/app_router.dart';
import 'package:sumeya_hotel_app/data/models/auth_user.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/repositories/authentication_repository.dart';
import 'package:sumeya_hotel_app/data/services/secure_storage_service.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/providers/authentication_provider.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/providers/bookings_provider.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/providers/rooms_provider.dart';

void main() {
  testWidgets('home route renders without authentication loading', (tester) async {
    final container = _createContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: MaterialApp.router(routerConfig: router)));
    router.go('/home');
    await tester.pumpAndSettle();

    expect(find.text('Book Your Stay'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('login, register, and protected profile routes behave safely', (tester) async {
    final container = _createContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: MaterialApp.router(routerConfig: router)));

    router.go('/login');
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);

    router.go('/register');
    await tester.pumpAndSettle();
    expect(find.text('Create Guest Account'), findsWidgets);

    router.go('/profile');
    await tester.pumpAndSettle();
    // Protected route redirects unauthenticated users to auth.
    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('profile route renders the signed-in profile dashboard', (tester) async {
    final container = _createContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: MaterialApp.router(routerConfig: router)));

    await container.read(authenticationProvider.notifier).login('guest@example.com', 'Password123');
    router.go('/profile');
    await tester.pumpAndSettle();

    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Upcoming Reservations'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('staff dashboard routes redirect unauthorized users', (tester) async {
    final container = _createContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: MaterialApp.router(routerConfig: router)));

    router.go('/admin/dashboard');
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);

    await container.read(authenticationProvider.notifier).login('guest@example.com', 'Password123');
    router.go('/admin/dashboard');
    await tester.pumpAndSettle();
    // Guest must not access admin dashboard; redirected to guest/home route.
    expect(find.text('Book Your Stay'), findsOneWidget);
    expect(find.text('Admin Dashboard'), findsNothing);
  });

  testWidgets('booking cancellation dialog closes without lifecycle assertion', (tester) async {
    final container = _createContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: MaterialApp.router(routerConfig: router)));

    final category = container.read(roomsProvider).allCategories.first;
    final result = await container.read(bookingsProvider.notifier).create(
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
  });
}

ProviderContainer _createContainer() {
  return ProviderContainer(
    overrides: [
      secureStorageProvider.overrideWithValue(_FakeSecureStorageService()),
      authenticationRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
    ],
  );
}

class _FakeAuthRepository extends AuthenticationRepository {
  AuthUser? _user;
  final AuthUser _guest = const AuthUser(
    id: 'guest-1',
    name: 'Test Guest',
    email: 'guest@example.com',
    phone: '+251910000000',
    nationality: 'Ethiopia',
    role: AuthRole.guest,
  );

  @override
  Future<AuthResult> login(String email, String password) async {
    _user = _guest;
    return AuthResult(user: _user);
  }

  @override
  Future<AuthResult> register({required String name, required String email, required String phone, required String nationality, required String password}) async {
    _user = _guest;
    return AuthResult(user: _user);
  }

  @override
  Future<AuthResult> resetPassword({required String email}) async {
    return const AuthResult(message: 'Password reset instructions were sent to your email address.');
  }

  @override
  Future<AuthResult> updateProfile({required String userId, required String name, required String phone, required String nationality}) async {
    _user = _guest.copyWith(name: name, phone: phone, nationality: nationality);
    return AuthResult(user: _user);
  }

  @override
  Future<AuthUser?> restoreSession() async => _user;

  @override
  Future<void> logout() async {
    _user = null;
  }
}

class _FakeSecureStorageService extends SecureStorageService {
  final Map<String, String> _store = {};
  @override
  Future<void> write({required String key, required String value}) async { _store[key] = value; }
  @override
  Future<String?> read(String key) async => _store[key];
  @override
  Future<void> delete(String key) async { _store.remove(key); }
}

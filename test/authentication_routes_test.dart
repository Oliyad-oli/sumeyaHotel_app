import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/core/routing/app_router.dart';
import 'package:sumeya_hotel_app/data/services/secure_storage_service.dart';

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

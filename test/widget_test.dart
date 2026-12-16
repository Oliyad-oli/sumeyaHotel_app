import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sumeya_hotel_app/app.dart';
import 'package:sumeya_hotel_app/core/constants/app_strings.dart';
import 'package:sumeya_hotel_app/data/services/secure_storage_service.dart';
import 'package:sumeya_hotel_app/features/splash/presentation/providers/splash_provider.dart';

class _FakeSecureStorageService extends SecureStorageService {
  final Map<String, String> _store = {};

  @override
  Future<void> write({required String key, required String value}) async {
    _store[key] = value;
  }

  @override
  Future<String?> read(String key) async => _store[key];

  @override
  Future<void> delete(String key) async => _store.remove(key);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  List<dynamic> baseOverrides(Duration splashDuration) {
    return [
      splashDurationProvider.overrideWithValue(splashDuration),
      secureStorageProvider.overrideWithValue(_FakeSecureStorageService()),
    ];
  }

  testWidgets(
      'Splash screen displays Sumeya Hotel branding and transitions to onboarding',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          splashDurationProvider.overrideWithValue(
            const Duration(milliseconds: 250),
          ),
          secureStorageProvider.overrideWithValue(_FakeSecureStorageService()),
        ],
        child: const SumeyaHotelApp(),
      ),
    );

    expect(find.text(AppStrings.hotelName), findsOneWidget);
    expect(find.text(AppStrings.splashLoadingLabel), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to\nSumeya Hotel'), findsOneWidget);
    expect(find.text(AppStrings.skip), findsOneWidget);
    expect(find.text(AppStrings.next), findsOneWidget);
  });

  testWidgets(
      'Onboarding navigates through all 4 slides and reaches Module 2 placeholder',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...baseOverrides(const Duration(milliseconds: 100)).cast(),
        ],
        child: const SumeyaHotelApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    expect(find.text('01 / 04'), findsOneWidget);

    await tester.tap(find.text(AppStrings.next));
    await tester.pumpAndSettle();
    expect(find.text('02 / 04'), findsOneWidget);
    expect(find.text('Elegant Rooms &\nExecutive Suites'), findsOneWidget);

    await tester.tap(find.text(AppStrings.next));
    await tester.pumpAndSettle();
    expect(find.text('03 / 04'), findsOneWidget);
    expect(find.text('Fine Dining, Coffee\n& Majlis Lounge'), findsOneWidget);

    await tester.tap(find.text(AppStrings.next));
    await tester.pumpAndSettle();
    expect(find.text('04 / 04'), findsOneWidget);
    expect(find.text('Your Gateway to\nHistoric Harar'), findsOneWidget);
    expect(find.text(AppStrings.getStarted), findsOneWidget);

    await tester.tap(find.text(AppStrings.getStarted));
    await tester.pumpAndSettle();

    expect(find.text('MODULE 1 COMPLETE'), findsOneWidget);
    expect(find.text('Replay Onboarding'), findsOneWidget);
  });

  testWidgets(
      'Onboarding Skip navigates directly to placeholder without overflow on compact screen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          splashDurationProvider.overrideWithValue(
            const Duration(milliseconds: 100),
          ),
          secureStorageProvider.overrideWithValue(_FakeSecureStorageService()),
        ],
        child: const SumeyaHotelApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.skip));
    await tester.pumpAndSettle();

    expect(find.text('MODULE 1 COMPLETE'), findsOneWidget);
  });
}

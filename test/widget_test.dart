import 'package:device_preview/device_preview.dart';
import 'package:flutter/gestures.dart';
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

Widget _buildTestApp({
  Duration splashDuration = const Duration(milliseconds: 100),
  bool enableDevicePreview = false,
}) {
  return DevicePreview(
    enabled: enableDevicePreview,
    builder: (context) => ProviderScope(
      overrides: [
        splashDurationProvider.overrideWithValue(splashDuration),
        secureStorageProvider.overrideWithValue(_FakeSecureStorageService()),
      ],
      child: const SumeyaHotelApp(),
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
      'Splash screen transitions to onboarding and Get Started opens Home Screen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildTestApp(splashDuration: const Duration(milliseconds: 200)),
    );

    expect(find.text(AppStrings.hotelName), findsOneWidget);
    expect(find.text(AppStrings.splashLoadingLabel), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.text('01 / 04'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
    }

    expect(find.text(AppStrings.getStarted), findsOneWidget);
    await tester.tap(find.text(AppStrings.getStarted));
    await tester.pumpAndSettle();

    expect(find.text('Check Room Availability'), findsOneWidget);
    expect(find.text('Featured Rooms & Suites'), findsOneWidget);
  });

  testWidgets(
      'Home Screen renders all sections and interactive controls on mobile phone',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.skip));
    await tester.pumpAndSettle();

    // Header & Hero
    expect(find.text('Welcome · Silase, Harar'), findsOneWidget);
    expect(find.text('Book Your Stay'), findsOneWidget);

    // Search Availability interaction
    await tester.ensureVisible(find.text('Search Availability'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search Availability'));
    await tester.pumpAndSettle();
    expect(find.text('Available Rooms'), findsOneWidget);
    expect(find.text('Close Preview'), findsOneWidget);
    await tester.tap(find.text('Close Preview'));
    await tester.pumpAndSettle();

    // Scroll down to Special Offers, Restaurant, About & Contact
    await tester.scrollUntilVisible(
      find.text('Special Offers & Savings'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Special Offers & Savings'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Contact & Location'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Restaurant Preview'), findsOneWidget);
    expect(find.text('About Sumeya Hotel'), findsOneWidget);
    expect(find.text('Contact & Location'), findsOneWidget);

    // Bottom Navigation: Bookings tab now opens embedded booking history.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Bookings'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No reservations yet'), findsOneWidget);
    expect(find.text('Make a Reservation'), findsOneWidget);

    await tester.tap(find.text('Make a Reservation'));
    await tester.pumpAndSettle();
    expect(find.text('Dates & Occupancy'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Home'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Check Room Availability'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Services'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hotel Facilities & Services'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Profile'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Home'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Check Room Availability'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home Screen adapts cleanly on tablet viewport without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(820, 1180);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.skip));
    await tester.pumpAndSettle();

    expect(find.text('Featured Rooms & Suites'), findsOneWidget);
    expect(find.text('Standard Single Room'), findsOneWidget);
    expect(find.text('Double / Twin Room'), findsOneWidget);
    expect(find.text('King / Executive Suite'), findsOneWidget);
  });

  testWidgets('Mouse drag scrolls Home Screen smoothly via AppScrollBehavior',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.skip));
    await tester.pumpAndSettle();

    final scrollableFinder = find.byType(Scrollable).first;
    final initialPosition =
        tester.state<ScrollableState>(scrollableFinder).position.pixels;

    final gesture = await tester.startGesture(
      const Offset(200, 500),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(0, -300));
    await gesture.up();
    await tester.pumpAndSettle();

    final afterPosition =
        tester.state<ScrollableState>(scrollableFinder).position.pixels;
    expect(afterPosition, greaterThan(initialPosition));
  });

  testWidgets('DevicePreview enabled renders cleanly without ErrorWidget',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp(enableDevicePreview: true));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorWidget), findsNothing);
    expect(find.byType(DevicePreview), findsOneWidget);

    await tester.tap(find.text(AppStrings.skip));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorWidget), findsNothing);
    expect(find.text('Check Room Availability'), findsOneWidget);
  });

  testWidgets(
      'Rooms tab supports search, filter, price sort, and opens RoomDetailsScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.skip));
    await tester.pumpAndSettle();

    // Open Rooms tab
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Rooms'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Rooms & Executive Suites'), findsOneWidget);
    expect(find.text('Standard Single Room'), findsOneWidget);

    // Search for King suite
    await tester.enterText(find.byType(TextField), 'King');
    await tester.pumpAndSettle();

    expect(find.text('King / Executive Suite'), findsOneWidget);
    expect(find.text('Standard Single Room'), findsNothing);

    // Reset filters
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Standard Single Room'), findsOneWidget);

    // Sort by Price: High to Low
    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Price: High to Low'));
    await tester.pumpAndSettle();
    expect(find.text('High → Low'), findsOneWidget);

    // First card is now King / Executive Suite -> open RoomDetailsScreen
    await tester.ensureVisible(find.text('Details').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Details').first);
    await tester.pumpAndSettle();

    expect(find.text('1 / 4'), findsOneWidget);
    expect(find.text('Room Overview'), findsOneWidget);
    expect(find.text('Included Facilities & Amenities'), findsOneWidget);
    expect(find.text('Room Units & Availability Status'), findsOneWidget);

    // Tap Book Now on RoomDetailsScreen
    await tester.tap(find.text('Book Now'));
    await tester.pumpAndSettle();
    expect(find.text('Ready to Reserve'), findsOneWidget);
    expect(find.text('Estimated Room Subtotal'), findsOneWidget);

    await tester.tap(find.text('Continue to Reservation'));
    await tester.pumpAndSettle();
    expect(find.text('Dates & Occupancy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rooms grid adapts cleanly on tablet viewport without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(820, 1180);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.skip));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Rooms'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Standard Single Room'), findsOneWidget);
    expect(find.text('Double / Twin Room'), findsOneWidget);
    expect(find.text('King / Executive Suite'), findsOneWidget);
    expect(find.byType(ErrorWidget), findsNothing);
  });
}

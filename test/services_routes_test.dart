import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/core/routing/app_router.dart';

void main() {
  testWidgets('services route renders catalog without loading spinner', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.go('/services');
    await tester.pumpAndSettle();

    expect(find.text('Hotel Facilities & Services'), findsOneWidget);
    expect(find.text('Free High-Speed Wi-Fi'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('service detail route renders availability and request action', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.go('/services/srv-room-service');
    await tester.pumpAndSettle();

    expect(find.text('Room Service & Fresh Macchiato'), findsWidgets);
    expect(find.text('Request This Service'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('service request sheet submits and confirms a request', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.go('/services/srv-room-service');
    await tester.pumpAndSettle();

    final requestButton = find.text('Request This Service');
    await tester.ensureVisible(requestButton);
    await tester.pumpAndSettle();
    await tester.tap(requestButton);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Guest name'),
      'Test Guest',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '+251 91 000 0000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Room number'),
      '302',
    );
    await tester.tap(find.text('Submit Request'));
    await tester.pumpAndSettle();

    expect(find.text('Request Submitted'), findsOneWidget);
    expect(find.textContaining('SRV-401-'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

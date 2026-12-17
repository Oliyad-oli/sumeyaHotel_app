import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/core/routing/app_router.dart';

void main() {
  testWidgets('restaurant route renders menu and order panel', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.go('/restaurant');
    await tester.pumpAndSettle();

    expect(find.text('Restaurant & Dining'), findsOneWidget);
    expect(find.text('Sumeya Special Beef Tibs'), findsOneWidget);
    expect(find.text('Place Dining / Room Order'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('restaurant order flow creates a kitchen reference', (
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
    router.go('/restaurant');
    await tester.pumpAndSettle();

    final increment = find.byIcon(Icons.add_circle_outline_rounded).first;
    await tester.ensureVisible(increment);
    await tester.pumpAndSettle();
    await tester.tap(increment);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Guest name'),
      'Test Guest',
    );
    final submit = find.text('Submit Kitchen Order');
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.textContaining('DIN-401-'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

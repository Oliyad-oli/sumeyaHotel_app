import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/core/routing/app_router.dart';

void main() {
  testWidgets('notifications route renders list and unread count', (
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
    router.go('/notifications');
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsWidgets);
    expect(find.text('2 unread'), findsOneWidget);
    expect(find.text('Reservation Confirmed'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('notification detail marks item read and closes safely', (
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
    router.go('/notifications');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reservation Confirmed'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Your stay at Sumeya Hotel is confirmed'),
      findsWidgets,
    );

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('1 unread'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

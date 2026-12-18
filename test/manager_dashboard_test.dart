import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/core/theme/app_theme.dart';
import 'package:sumeya_hotel_app/features/manager/presentation/screens/manager_dashboard_screen.dart';

void main() {
  group('ManagerDashboardScreen', () {
    testWidgets('renders overview and navigates manager tabs', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const ManagerDashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Manager Dashboard'), findsOneWidget);
      expect(find.text('Manager Overview'), findsOneWidget);

      Future<void> openTab(String label, String heading) async {
        final chip = find.widgetWithText(ChoiceChip, label);
        await tester.ensureVisible(chip);
        await tester.pumpAndSettle();
        await tester.tap(chip);
        await tester.pumpAndSettle();
        expect(find.text(heading), findsWidgets);
      }

      await openTab('Reports', 'Reports & Analytics');
      await openTab('Staff', 'Staff Management');
      await openTab('Operations', 'Hotel Operations');
    });

    testWidgets('renders cleanly on mobile viewport', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const ManagerDashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Manager Overview'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

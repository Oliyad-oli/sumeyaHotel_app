import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/core/theme/app_theme.dart';
import 'package:sumeya_hotel_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:sumeya_hotel_app/features/settings/presentation/screens/settings_screen.dart';

void main() {
  group('Settings module', () {
    testWidgets('renders settings sections and toggles theme', (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Application Settings'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Security'), findsOneWidget);
      expect(find.text('Change Password'), findsOneWidget);
      expect(find.text('Privacy Information'), findsOneWidget);
      expect(find.text('Terms and Conditions'), findsOneWidget);

      await tester.tap(find.text('Dark mode'));
      await tester.pumpAndSettle();
      expect(container.read(settingsProvider).themeMode, ThemeMode.dark);
    });

    testWidgets('change password dialog validates and requires authenticated session', (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(theme: AppTheme.light(), home: const SettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Change Password'));
      await tester.pumpAndSettle();
      expect(find.text('Update Password'), findsOneWidget);

      await tester.tap(find.text('Update Password'));
      await tester.pumpAndSettle();
      expect(find.text('Required'), findsWidgets);

      await tester.enterText(find.widgetWithText(TextFormField, 'New password'), 'newpass123');
      await tester.enterText(find.widgetWithText(TextFormField, 'Confirm new password'), 'mismatch123');
      await tester.tap(find.text('Update Password'));
      await tester.pumpAndSettle();
      expect(find.text('Passwords do not match'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextFormField, 'New password'), 'Newpass123');
      await tester.enterText(find.widgetWithText(TextFormField, 'Confirm new password'), 'Newpass123');
      await tester.tap(find.text('Update Password'));
      await tester.pumpAndSettle();

      expect(find.text('Supabase is not configured for this build.'), findsOneWidget);
    });
  });
}

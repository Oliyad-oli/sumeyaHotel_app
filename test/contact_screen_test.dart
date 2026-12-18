import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/core/theme/app_theme.dart';
import 'package:sumeya_hotel_app/features/contact/presentation/screens/contact_screen.dart';

void main() {
  group('ContactScreen', () {
    testWidgets('renders contact and hotel information sections', (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const ContactScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Contact & Hotel Info'), findsOneWidget);
      expect(find.text('About Sumeya Hotel'), findsOneWidget);
      expect(find.text('Hotel Facilities'), findsOneWidget);
      expect(find.text('Contact Information'), findsOneWidget);
      expect(find.text('Location & Directions'), findsOneWidget);
      expect(find.text('Send Us a Message'), findsOneWidget);
      expect(find.text('Customer Inquiry'), findsOneWidget);
      expect(find.text('Frequently Asked Questions'), findsOneWidget);
      expect(find.text('Open in Maps'), findsOneWidget);
    });

    testWidgets('submits contact form with validation', (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const ContactScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final sendButton = find.text('Send Message');
      await tester.ensureVisible(sendButton);
      await tester.pumpAndSettle();
      await tester.tap(sendButton);
      await tester.pumpAndSettle();
      expect(find.text('Required'), findsWidgets);

      await tester.enterText(find.widgetWithText(TextFormField, 'Full name').first, 'Test Guest');
      await tester.enterText(find.widgetWithText(TextFormField, 'Email address').first, 'guest@example.com');
      await tester.enterText(find.widgetWithText(TextFormField, 'Your message'), 'Hello Sumeya Hotel');
      await tester.ensureVisible(sendButton);
      await tester.pumpAndSettle();
      await tester.tap(sendButton, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.textContaining('message has been received'), findsOneWidget);
    });
  });
}

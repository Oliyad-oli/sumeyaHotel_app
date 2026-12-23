import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/core/theme/app_theme.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/models/payment_models.dart';
import 'package:sumeya_hotel_app/features/cashier/presentation/providers/cashier_provider.dart';
import 'package:sumeya_hotel_app/features/cashier/presentation/screens/cashier_dashboard_screen.dart';

void main() {
  group('CashierNotifier', () {
    test('updates payment status and records booking payment', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(cashierProvider.notifier);
      final initial = container.read(cashierProvider).payments.first;

      notifier.updatePaymentStatus(initial.id, PaymentStatus.paid);
      final updated = container
          .read(cashierProvider)
          .payments
          .firstWhere((p) => p.id == initial.id);
      expect(updated.status, PaymentStatus.paid);

      final now = DateTime.now();
      final booking = Booking(
        id: 'bk-test',
        reference: 'SH-TEST-0001',
        guestName: 'Test Guest',
        guestEmail: 'test@sumeyahotel.et',
        guestPhone: '+251 91 000 0000',
        nationality: 'Ethiopia',
        categoryId: 'standard',
        roomId: 'room-101',
        roomNumber: '101',
        checkInDate: now,
        checkOutDate: now.add(const Duration(days: 2)),
        nights: 2,
        guests: 2,
        rooms: 1,
        roomRateEtb: 2500,
        roomSubtotalEtb: 5000,
        discountEtb: 0,
        serviceChargeEtb: 500,
        taxEtb: 750,
        totalAmountEtb: 6250,
        status: BookingStatus.confirmed,
        createdAt: now,
      );

      final result = await notifier.recordPaymentForBooking(
        booking: booking,
        method: PaymentMethod.cash,
        note: 'Paid at desk',
      );

      expect(result.error, isNull);
      expect(result.record, isNotNull);
      expect(result.record!.status, PaymentStatus.paid);
      expect(
        container.read(cashierProvider).paymentForBooking('SH-TEST-0001')?.status,
        PaymentStatus.paid,
      );
    });
  });

  group('CashierDashboardScreen', () {
    testWidgets('renders overview and navigates cashier tabs', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const CashierDashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cashier Dashboard'), findsOneWidget);
      expect(find.text('Cashier Overview'), findsOneWidget);

      Future<void> openTab(String label, String heading) async {
        final chip = find.widgetWithText(ChoiceChip, label);
        await tester.ensureVisible(chip);
        await tester.pumpAndSettle();
        await tester.tap(chip);
        await tester.pumpAndSettle();
        expect(find.text(heading), findsWidgets);
      }

      await openTab('Payments', 'Payment Management');
      await openTab('Booking Payments', 'Booking Payments');
      await openTab('Receipts', 'Receipts');
      await openTab('History', 'Transaction History');
    });

    testWidgets('renders cleanly on mobile viewport', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const CashierDashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cashier Overview'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

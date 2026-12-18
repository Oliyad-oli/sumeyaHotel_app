import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/core/theme/app_theme.dart';
import 'package:sumeya_hotel_app/data/models/admin_models.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/models/room_unit.dart';
import 'package:sumeya_hotel_app/data/repositories/admin_repository.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/providers/admin_provider.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/screens/admin_dashboard_screen.dart';

void main() {
  group('AdminNotifier unit tests', () {
    test('manages rooms CRUD and status updates', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(adminProvider.notifier);
      final initialCount = container.read(adminProvider).rooms.length;
      final firstCat = container.read(adminProvider).categories.first.id;

      final error = notifier.addRoom(
        roomNumber: '999',
        floor: 9,
        categoryId: firstCat,
        hasBalcony: true,
      );
      expect(error, isNull);
      expect(container.read(adminProvider).rooms.length, initialCount + 1);

      final duplicate = notifier.addRoom(
        roomNumber: '999',
        floor: 9,
        categoryId: firstCat,
        hasBalcony: false,
      );
      expect(duplicate, isNotNull);

      final added = container
          .read(adminProvider)
          .rooms
          .firstWhere((r) => r.roomNumber == '999');
      notifier.updateRoomStatus(added.id, RoomUnitStatus.maintenance);
      expect(
        container
            .read(adminProvider)
            .rooms
            .firstWhere((r) => r.id == added.id)
            .status,
        RoomUnitStatus.maintenance,
      );

      notifier.deleteRoom(added.id);
      expect(container.read(adminProvider).rooms.length, initialCount);
    });

    test('updates room category pricing locally', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(adminProvider.notifier);
      final cat = container.read(adminProvider).categories.first;
      notifier.updateCategory(
        categoryId: cat.id,
        name: '${cat.name} Plus',
        tagline: 'Updated tagline',
        baseRateEtb: 4999,
        maxGuests: cat.maxGuests + 1,
        sizeSqm: cat.sizeSqm + 5,
        balconyIncluded: true,
      );

      final updated = container.read(adminProvider).categoryFor(cat.id)!;
      expect(updated.baseRateEtb, 4999);
      expect(updated.balconyIncluded, isTrue);
    });

    test('manages customers, employees, services, bookings, and settings', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(adminProvider.notifier);

      // Customer edit & toggle
      final customer = container.read(adminProvider).customers.first;
      notifier.updateCustomer(
        customerId: customer.id,
        name: 'Updated Guest',
        email: customer.email,
        phone: customer.phone,
        nationality: 'Kenya',
      );
      notifier.toggleCustomer(customer.id);
      final updatedCustomer = container
          .read(adminProvider)
          .customers
          .firstWhere((c) => c.id == customer.id);
      expect(updatedCustomer.name, 'Updated Guest');
      expect(updatedCustomer.status, AdminCustomerStatus.inactive);

      // Employee CRUD
      final empError = notifier.addEmployee(
        name: 'Dawit Kebede',
        email: 'dawit@sumeyahotel.et',
        department: 'Housekeeping',
        role: 'Service Staff',
      );
      expect(empError, isNull);
      final emp = container
          .read(adminProvider)
          .employees
          .firstWhere((e) => e.email == 'dawit@sumeyahotel.et');
      notifier.toggleEmployee(emp.id);
      expect(
        container
            .read(adminProvider)
            .employees
            .firstWhere((e) => e.id == emp.id)
            .active,
        isFalse,
      );
      notifier.deleteEmployee(emp.id);

      // Service CRUD
      notifier.addService(
        const HotelService(
          id: 'srv-test',
          name: 'Coffee Ceremony',
          category: 'Dining',
          description: 'Traditional Ethiopian coffee ceremony.',
          schedule: 'Daily · 4 PM',
          priceEtb: 350,
          complimentary: false,
          featured: false,
          imageAsset: defaultServiceImageAsset,
        ),
      );
      notifier.toggleService('srv-test');
      expect(
        container
            .read(adminProvider)
            .services
            .firstWhere((s) => s.id == 'srv-test')
            .available,
        isFalse,
      );
      notifier.deleteService('srv-test');

      // Sample booking status update
      final sampleBooking = container.read(adminProvider).sampleBookings.first;
      notifier.updateSampleBookingStatus(
        sampleBooking.id,
        BookingStatus.checkedIn,
      );
      expect(
        container
            .read(adminProvider)
            .sampleBookings
            .firstWhere((b) => b.id == sampleBooking.id)
            .status,
        BookingStatus.checkedIn,
      );

      // Settings update
      notifier.updateSettings(
        const AdminSettings(
          hotelName: 'Sumeya Hotel Harar',
          receptionPhone: '+251 91 103 8120',
          email: 'reservations@sumeyahotel.et',
          vatPercent: 15,
          serviceChargePercent: 12,
          address: 'Harar, Ethiopia',
        ),
      );
      expect(container.read(adminProvider).settings.serviceChargePercent, 12);
    });
  });

  group('AdminDashboardScreen widget tests', () {
    Widget buildTestApp() {
      return ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const AdminDashboardScreen(),
        ),
      );
    }

    testWidgets('renders Overview and navigates through all 8 admin tabs', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(900, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Admin Dashboard'), findsOneWidget);
      expect(find.text('Hotel Overview'), findsOneWidget);
      expect(find.text('Occupancy Statistics'), findsOneWidget);

      Future<void> openTab(String label, String heading) async {
        final chip = find.text(label);
        await tester.ensureVisible(chip);
        await tester.pumpAndSettle();
        await tester.tap(chip);
        await tester.pumpAndSettle();
        expect(find.text(heading), findsOneWidget);
      }

      await openTab('Rooms', 'Room Management');
      await openTab('Bookings', 'Booking Management');
      await openTab('Customers', 'Customer Management');
      await openTab('Employees', 'Employee Management');
      await openTab('Services', 'Service Management');
      await openTab('Reports', 'Reports & Analytics');
      await openTab('Settings', 'Hotel Settings');
    });

    testWidgets('renders cleanly on narrow mobile phone viewport', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Hotel Overview'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

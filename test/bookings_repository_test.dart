import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/repositories/bookings_repository.dart';
import 'package:sumeya_hotel_app/data/mock_data/rooms_mock_data.dart';

void main() {
  test('booking pricing applies room subtotal, service charge, and VAT', () {
    final repository = BookingsRepository();
    final category = RoomsMockData.categories.first;

    final pricing = repository.calculatePricing(
      category: category,
      nights: 2,
      rooms: 1,
    );

    expect(pricing.roomSubtotalEtb, 6400);
    expect(pricing.serviceChargeEtb, 640);
    expect(pricing.taxEtb, 960);
    expect(pricing.totalAmountEtb, 8000);
  });

  test(
    'created booking can be cancelled and is excluded from availability',
    () {
      final repository = BookingsRepository();
      final category = RoomsMockData.categories.first;
      final room = RoomsMockData.roomUnits.first;
      final checkIn = DateTime(2027, 1, 10);
      final checkOut = DateTime(2027, 1, 12);
      final draft = BookingDraft(
        categoryId: category.id,
        checkInDate: checkIn,
        checkOutDate: checkOut,
        guests: 1,
        rooms: 1,
        guestName: 'Test Guest',
        guestEmail: 'guest@example.com',
        guestPhone: '+251 91 000 0000',
        nationality: 'Ethiopia',
        specialRequests: '',
      );
      final pricing = repository.calculatePricing(
        category: category,
        nights: 2,
        rooms: 1,
      );

      final booking = repository.createBooking(
        draft: draft,
        category: category,
        room: room,
        pricing: pricing,
      );

      expect(booking.reference, startsWith('SMY-1001-'));
      expect(
        repository.findAvailableRoom(
          categoryId: category.id,
          checkIn: checkIn,
          checkOut: checkOut,
        ),
        isNot(room),
      );

      final cancelled = repository.cancelBooking(booking.id, 'Plans changed');
      expect(cancelled.status, BookingStatus.cancelled);
      expect(cancelled.cancellationReason, 'Plans changed');
    },
  );
}

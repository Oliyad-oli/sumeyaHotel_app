import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/data/models/room_unit.dart';
import 'package:sumeya_hotel_app/data/mock_data/rooms_mock_data.dart';

class BookingPricing {
  final double roomSubtotalEtb;
  final double discountEtb;
  final double serviceChargeEtb;
  final double taxEtb;
  final double totalAmountEtb;

  const BookingPricing({
    required this.roomSubtotalEtb,
    required this.discountEtb,
    required this.serviceChargeEtb,
    required this.taxEtb,
    required this.totalAmountEtb,
  });
}

class BookingsRepository {
  final List<Booking> _bookings = [];
  int _sequence = 1001;

  List<Booking> get bookings => List.unmodifiable(_bookings);

  BookingPricing calculatePricing({
    required RoomCategory category,
    required int nights,
    required int rooms,
    double discountPercent = 0,
  }) {
    final subtotal = category.baseRateEtb * nights * rooms;
    final discount = subtotal * discountPercent / 100;
    final taxable = subtotal - discount;
    final serviceCharge = taxable * 0.10;
    final tax = taxable * 0.15;
    return BookingPricing(
      roomSubtotalEtb: subtotal,
      discountEtb: discount,
      serviceChargeEtb: serviceCharge,
      taxEtb: tax,
      totalAmountEtb: taxable + serviceCharge + tax,
    );
  }

  RoomUnit? findAvailableRoom({
    required String categoryId,
    required DateTime checkIn,
    required DateTime checkOut,
  }) {
    final candidates = RoomsMockData.roomUnits.where(
      (unit) =>
          unit.categoryId == categoryId &&
          unit.status == RoomUnitStatus.available,
    );
    for (final unit in candidates) {
      final conflict = _bookings.any(
        (booking) =>
            booking.roomId == unit.id &&
            booking.status != BookingStatus.cancelled &&
            booking.status != BookingStatus.checkedOut &&
            checkIn.isBefore(booking.checkOutDate) &&
            checkOut.isAfter(booking.checkInDate),
      );
      if (!conflict) return unit;
    }
    return null;
  }

  Booking createBooking({
    required BookingDraft draft,
    required RoomCategory category,
    required RoomUnit room,
    required BookingPricing pricing,
  }) {
    final nights = draft.checkOutDate.difference(draft.checkInDate).inDays;
    final booking = Booking(
      id: 'booking-${DateTime.now().microsecondsSinceEpoch}',
      reference: 'SMY-${_sequence++}-${_randomCode()}',
      guestName: draft.guestName.trim(),
      guestEmail: draft.guestEmail.trim(),
      guestPhone: draft.guestPhone.trim(),
      nationality: draft.nationality.trim(),
      categoryId: category.id,
      roomId: room.id,
      roomNumber: room.roomNumber,
      checkInDate: draft.checkInDate,
      checkOutDate: draft.checkOutDate,
      nights: nights,
      guests: draft.guests,
      rooms: draft.rooms,
      specialRequests: draft.specialRequests.trim().isEmpty
          ? null
          : draft.specialRequests.trim(),
      roomRateEtb: category.baseRateEtb,
      roomSubtotalEtb: pricing.roomSubtotalEtb,
      discountEtb: pricing.discountEtb,
      serviceChargeEtb: pricing.serviceChargeEtb,
      taxEtb: pricing.taxEtb,
      totalAmountEtb: pricing.totalAmountEtb,
      status: BookingStatus.confirmed,
      createdAt: DateTime.now(),
    );
    _bookings.insert(0, booking);
    return booking;
  }

  Booking cancelBooking(String bookingId, String reason) {
    final index = _bookings.indexWhere((booking) => booking.id == bookingId);
    if (index == -1) {
      throw StateError('Booking not found.');
    }

    final booking = _bookings[index];
    if (booking.status == BookingStatus.cancelled) {
      throw StateError('Booking is already cancelled.');
    }
    final updated = booking.copyWith(
      status: BookingStatus.cancelled,
      cancellationReason: reason.trim(),
    );
    _bookings[index] = updated;
    return updated;
  }

  void replaceBooking(Booking booking) {
    final index = _bookings.indexWhere((item) => item.id == booking.id);
    if (index != -1) _bookings[index] = booking;
  }

  Booking? lookup(String reference, String email) {
    final normalizedReference = reference.trim().toUpperCase();
    final normalizedEmail = email.trim().toLowerCase();
    for (final booking in _bookings) {
      if (booking.reference == normalizedReference &&
          booking.guestEmail.toLowerCase() == normalizedEmail) {
        return booking;
      }
    }
    return null;
  }

  String _randomCode() {
    const characters = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    final random = Random();
    return List.generate(
      3,
      (_) => characters[random.nextInt(characters.length)],
    ).join();
  }
}

final bookingsRepositoryProvider = Provider<BookingsRepository>(
  (ref) => BookingsRepository(),
);

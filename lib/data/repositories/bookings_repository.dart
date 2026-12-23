import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/mock_data/rooms_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/data/models/room_unit.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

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

  Future<List<Booking>> fetchRemoteBookings() async {
    if (!SupabaseService.isInitialized) return bookings;
    final client = SupabaseService.client;
    if (client.auth.currentUser == null) return const [];

    final rows = await client
        .from('bookings')
        .select('*, rooms(room_number)')
        .order('created_at', ascending: false)
        .limit(50);

    final mapped = (rows as List)
        .map((raw) => _fromRow(raw as Map<String, dynamic>))
        .toList();
    _bookings
      ..clear()
      ..addAll(mapped);
    return bookings;
  }

  Future<Booking> createBookingRemote(BookingDraft draft) async {
    final client = SupabaseService.client;
    final response = await client.rpc(
      'create_booking_secure',
      params: {
        'p_category_id': draft.categoryId,
        'p_check_in_date': _isoDate(draft.checkInDate),
        'p_check_out_date': _isoDate(draft.checkOutDate),
        'p_guest_name': draft.guestName.trim(),
        'p_guest_email': draft.guestEmail.trim().toLowerCase(),
        'p_guest_phone': draft.guestPhone.trim(),
        'p_guests_count': draft.guests,
        'p_rooms_count': draft.rooms,
        'p_nationality': draft.nationality.trim(),
        'p_special_requests': draft.specialRequests.trim().isEmpty
            ? null
            : draft.specialRequests.trim(),
      },
    );

    final created = _fromRow(Map<String, dynamic>.from(response as Map));
    final refreshed = await fetchRemoteBookings();
    return refreshed.where((b) => b.id == created.id).firstOrNull ?? created;
  }

  Future<Booking> cancelBookingRemote(String bookingId, String reason) async {
    final client = SupabaseService.client;
    final response = await client.rpc(
      'cancel_booking_secure',
      params: {
        'p_booking_id': bookingId,
        'p_cancellation_reason': reason.trim().isEmpty
            ? 'Cancelled by guest'
            : reason.trim(),
      },
    );
    final updated = _fromRow(Map<String, dynamic>.from(response as Map));
    final refreshed = await fetchRemoteBookings();
    return refreshed.where((b) => b.id == updated.id).firstOrNull ?? updated;
  }

  Future<Booking> updateBookingStatusRemote({
    required String bookingId,
    required BookingStatus status,
    String? note,
    String? cancellationReason,
  }) async {
    final client = SupabaseService.client;
    final dynamic response;
    if (status == BookingStatus.cancelled) {
      response = await client.rpc(
        'cancel_booking_secure',
        params: {
          'p_booking_id': bookingId,
          'p_cancellation_reason': (cancellationReason == null || cancellationReason.trim().isEmpty)
              ? 'Cancelled by staff'
              : cancellationReason.trim(),
        },
      );
    } else {
      response = await client.rpc(
        'update_booking_status_secure',
        params: {
          'p_booking_id': bookingId,
          'p_new_status': _statusToDb(status),
          'p_note': note,
        },
      );
    }
    final updated = _fromRow(Map<String, dynamic>.from(response as Map));
    final refreshed = await fetchRemoteBookings();
    return refreshed.where((b) => b.id == updated.id).firstOrNull ?? updated;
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

  static Booking _fromRow(Map<String, dynamic> row) {
    final roomMap = row['rooms'] as Map<String, dynamic>?;
    return Booking(
      id: row['id'] as String,
      reference: (row['reference'] as String?) ?? '',
      guestName: (row['guest_name'] as String?) ?? '',
      guestEmail: (row['guest_email'] as String?) ?? '',
      guestPhone: (row['guest_phone'] as String?) ?? '',
      nationality: (row['nationality'] as String?) ?? '',
      categoryId: (row['category_id'] as String?) ?? '',
      roomId: (row['room_id'] as String?) ?? '',
      roomNumber: (roomMap?['room_number'] as String?) ?? 'TBD',
      checkInDate: DateTime.parse(row['check_in_date'] as String),
      checkOutDate: DateTime.parse(row['check_out_date'] as String),
      nights: (row['nights'] as int?) ?? 1,
      guests: (row['guests_count'] as int?) ?? 1,
      rooms: (row['rooms_count'] as int?) ?? 1,
      specialRequests: row['special_requests'] as String?,
      roomRateEtb: (row['room_rate_etb'] as num?)?.toDouble() ?? 0,
      roomSubtotalEtb: (row['room_subtotal_etb'] as num?)?.toDouble() ?? 0,
      discountEtb: (row['discount_etb'] as num?)?.toDouble() ?? 0,
      serviceChargeEtb: (row['service_charge_etb'] as num?)?.toDouble() ?? 0,
      taxEtb: (row['tax_etb'] as num?)?.toDouble() ?? 0,
      totalAmountEtb: (row['total_amount_etb'] as num?)?.toDouble() ?? 0,
      status: _parseStatus((row['status'] as String?) ?? 'confirmed'),
      createdAt: DateTime.parse(row['created_at'] as String),
      cancellationReason: row['cancellation_reason'] as String?,
    );
  }

  static BookingStatus _parseStatus(String value) {
    switch (value.toLowerCase()) {
      case 'cancelled':
        return BookingStatus.cancelled;
      case 'checked_in':
        return BookingStatus.checkedIn;
      case 'checked_out':
        return BookingStatus.checkedOut;
      default:
        return BookingStatus.confirmed;
    }
  }

  static String _statusToDb(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed:
        return 'confirmed';
      case BookingStatus.checkedIn:
        return 'checked_in';
      case BookingStatus.checkedOut:
        return 'checked_out';
      case BookingStatus.cancelled:
        return 'cancelled';
    }
  }

  static String _isoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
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

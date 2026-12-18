import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/repositories/bookings_repository.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/providers/rooms_provider.dart';

class BookingResult {
  final Booking? booking;
  final String? error;

  const BookingResult({this.booking, this.error});
}

class BookingsState {
  final List<Booking> bookings;
  final bool isSubmitting;

  const BookingsState({required this.bookings, this.isSubmitting = false});

  BookingsState copyWith({List<Booking>? bookings, bool? isSubmitting}) {
    return BookingsState(
      bookings: bookings ?? this.bookings,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class BookingsNotifier extends Notifier<BookingsState> {
  @override
  BookingsState build() => const BookingsState(bookings: []);

  Future<BookingResult> create(BookingDraft draft) async {
    state = state.copyWith(isSubmitting: true);
    final repository = ref.read(bookingsRepositoryProvider);
    final categories = ref.read(roomsProvider).allCategories;
    final category = categories
        .where((item) => item.id == draft.categoryId)
        .firstOrNull;
    if (category == null) {
      state = state.copyWith(isSubmitting: false);
      return const BookingResult(
        error: 'The selected room category is unavailable.',
      );
    }
    final nights = draft.checkOutDate.difference(draft.checkInDate).inDays;
    if (nights < 1) {
      state = state.copyWith(isSubmitting: false);
      return const BookingResult(
        error: 'Check-out must be at least one night after check-in.',
      );
    }
    final room = repository.findAvailableRoom(
      categoryId: draft.categoryId,
      checkIn: draft.checkInDate,
      checkOut: draft.checkOutDate,
    );
    if (room == null) {
      state = state.copyWith(isSubmitting: false);
      return const BookingResult(
        error: 'No room is available for these dates.',
      );
    }
    final pricing = repository.calculatePricing(
      category: category,
      nights: nights,
      rooms: draft.rooms,
    );
    final booking = repository.createBooking(
      draft: draft,
      category: category,
      room: room,
      pricing: pricing,
    );
    state = state.copyWith(bookings: repository.bookings, isSubmitting: false);
    return BookingResult(booking: booking);
  }

  void cancel(String bookingId, String reason) {
    final repository = ref.read(bookingsRepositoryProvider);
    repository.cancelBooking(bookingId, reason);
    state = state.copyWith(bookings: repository.bookings);
  }

  void updateStatus(String bookingId, BookingStatus status) {
    final repository = ref.read(bookingsRepositoryProvider);
    final index = repository.bookings.indexWhere(
      (booking) => booking.id == bookingId,
    );
    if (index == -1) return;
    final booking = repository.bookings[index];
    final updated = booking.copyWith(status: status);
    repository.replaceBooking(updated);
    state = state.copyWith(bookings: repository.bookings);
  }

  Booking? lookup(String reference, String email) {
    return ref.read(bookingsRepositoryProvider).lookup(reference, email);
  }
}

final bookingsProvider = NotifierProvider<BookingsNotifier, BookingsState>(
  BookingsNotifier.new,
);

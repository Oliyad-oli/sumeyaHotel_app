import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/repositories/bookings_repository.dart';
import 'package:sumeya_hotel_app/data/services/supabase_error_mapper.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/providers/rooms_provider.dart';

class BookingResult {
  final Booking? booking;
  final String? error;

  const BookingResult({this.booking, this.error});
}

class BookingsState {
  final List<Booking> bookings;
  final bool isSubmitting;
  final bool isLoading;
  final String? error;

  const BookingsState({
    required this.bookings,
    this.isSubmitting = false,
    this.isLoading = false,
    this.error,
  });

  BookingsState copyWith({
    List<Booking>? bookings,
    bool? isSubmitting,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return BookingsState(
      bookings: bookings ?? this.bookings,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class BookingsNotifier extends Notifier<BookingsState> {
  @override
  BookingsState build() {
    if (SupabaseService.isInitialized) {
      Future.microtask(loadRemoteBookings);
    }
    return const BookingsState(bookings: []);
  }

  Future<void> loadRemoteBookings() async {
    if (!SupabaseService.isInitialized) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final list = await ref.read(bookingsRepositoryProvider).fetchRemoteBookings();
      state = state.copyWith(bookings: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: SupabaseErrorMapper.toUserMessage(
          e,
          fallback: 'Unable to load reservations right now.',
        ),
      );
    }
  }

  Future<BookingResult> create(BookingDraft draft) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    final repository = ref.read(bookingsRepositoryProvider);

    if (SupabaseService.isInitialized) {
      if (SupabaseService.client.auth.currentUser == null) {
        state = state.copyWith(isSubmitting: false);
        return const BookingResult(
          error: 'Please sign in to create a reservation.',
        );
      }
      final categoryId = draft.categoryId.trim();
      final isUuid = RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
      ).hasMatch(categoryId);
      if (!isUuid) {
        state = state.copyWith(isSubmitting: false);
        return const BookingResult(
          error:
              'Live room catalog is not synced yet. Please wait for rooms to load from Supabase (or ask admin to seed room categories/rooms), then try again.',
        );
      }
      try {
        final created = await repository.createBookingRemote(draft);
        state = state.copyWith(
          bookings: repository.bookings,
          isSubmitting: false,
        );
        return BookingResult(booking: created);
      } catch (e) {
        final message = SupabaseErrorMapper.toUserMessage(
          e,
          fallback: 'Could not complete the reservation. Please try again.',
        );
        state = state.copyWith(isSubmitting: false, error: message);
        return BookingResult(error: message);
      }
    }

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

  Future<BookingResult> cancel(String bookingId, String reason) async {
    final repository = ref.read(bookingsRepositoryProvider);
    if (SupabaseService.isInitialized) {
      try {
        final updated = await repository.cancelBookingRemote(bookingId, reason);
        state = state.copyWith(bookings: repository.bookings, clearError: true);
        return BookingResult(booking: updated);
      } catch (e) {
        final message = SupabaseErrorMapper.toUserMessage(
          e,
          fallback: 'Unable to cancel reservation right now.',
        );
        state = state.copyWith(error: message);
        return BookingResult(error: message);
      }
    }
    final updated = repository.cancelBooking(bookingId, reason);
    state = state.copyWith(bookings: repository.bookings);
    return BookingResult(booking: updated);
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

  Future<String?> updateStatusSecure(
    String bookingId,
    BookingStatus status, {
    String? note,
    String? cancellationReason,
  }) async {
    final repository = ref.read(bookingsRepositoryProvider);
    if (SupabaseService.isInitialized) {
      try {
        await repository.updateBookingStatusRemote(
          bookingId: bookingId,
          status: status,
          note: note,
          cancellationReason: cancellationReason,
        );
        state = state.copyWith(bookings: repository.bookings, clearError: true);
        return null;
      } catch (e) {
        final message = SupabaseErrorMapper.toUserMessage(
          e,
          fallback: 'Unable to update booking status.',
        );
        state = state.copyWith(error: message);
        return message;
      }
    }
    updateStatus(bookingId, status);
    return null;
  }

  Booking? lookup(String reference, String email) {
    return ref.read(bookingsRepositoryProvider).lookup(reference, email);
  }
}

final bookingsProvider = NotifierProvider<BookingsNotifier, BookingsState>(
  BookingsNotifier.new,
);

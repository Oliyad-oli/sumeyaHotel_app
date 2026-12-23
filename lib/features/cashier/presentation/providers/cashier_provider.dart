import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/models/payment_models.dart';
import 'package:sumeya_hotel_app/data/repositories/cashier_repository.dart';
import 'package:sumeya_hotel_app/data/services/supabase_error_mapper.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

class CashierState {
  final int selectedTab;
  final List<PaymentRecord> payments;
  final bool isLoading;
  final String? error;

  const CashierState({
    this.selectedTab = 0,
    required this.payments,
    this.isLoading = false,
    this.error,
  });

  int get totalTransactions => payments.length;

  double get totalCollected => payments
      .where((p) => p.status == PaymentStatus.paid)
      .fold(0.0, (sum, p) => sum + p.amountEtb);

  double get pendingAmount => payments
      .where((p) => p.status == PaymentStatus.pending)
      .fold(0.0, (sum, p) => sum + p.amountEtb);

  double get refundedAmount => payments
      .where((p) => p.status == PaymentStatus.refunded)
      .fold(0.0, (sum, p) => sum + p.amountEtb);

  int get paidCount =>
      payments.where((p) => p.status == PaymentStatus.paid).length;
  int get pendingCount =>
      payments.where((p) => p.status == PaymentStatus.pending).length;
  int get completedCount => paidCount + payments.where((p) => p.status == PaymentStatus.refunded).length;

  double get todayCollected {
    final now = DateTime.now();
    return payments
        .where(
          (p) =>
              p.status == PaymentStatus.paid &&
              p.paidAt != null &&
              p.paidAt!.year == now.year &&
              p.paidAt!.month == now.month &&
              p.paidAt!.day == now.day,
        )
        .fold(0.0, (sum, p) => sum + p.amountEtb);
  }

  PaymentRecord? paymentForBooking(String bookingReference) {
    for (final payment in payments) {
      if (payment.bookingReference == bookingReference) return payment;
    }
    return null;
  }

  double outstandingForBooking(Booking booking) {
    final record = paymentForBooking(booking.reference);
    if (record == null) return booking.totalAmountEtb;
    if (record.status == PaymentStatus.paid) return 0.0;
    if (record.status == PaymentStatus.refunded) return 0.0;
    return booking.totalAmountEtb;
  }

  CashierState copyWith({
    int? selectedTab,
    List<PaymentRecord>? payments,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return CashierState(
      selectedTab: selectedTab ?? this.selectedTab,
      payments: payments ?? this.payments,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class CashierNotifier extends Notifier<CashierState> {
  @override
  CashierState build() {
    final repo = ref.read(cashierRepositoryProvider);
    if (SupabaseService.isInitialized) {
      Future.microtask(loadRemotePayments);
      return const CashierState(payments: [], isLoading: true);
    }
    return CashierState(payments: repo.payments);
  }

  Future<void> loadRemotePayments() async {
    if (!SupabaseService.isInitialized) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final payments = await ref.read(cashierRepositoryProvider).fetchRemotePayments();
      state = state.copyWith(payments: payments, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Unable to load payments.'),
      );
    }
  }

  void setTab(int index) {
    if (index < 0 || index > 4) return;
    state = state.copyWith(selectedTab: index);
  }

  void _refresh() {
    state = state.copyWith(
      payments: ref.read(cashierRepositoryProvider).payments,
      clearError: true,
    );
  }

  Future<String?> updatePaymentStatus(String paymentId, PaymentStatus status) async {
    final repo = ref.read(cashierRepositoryProvider);
    if (SupabaseService.isInitialized) {
      try {
        await repo.updateStatusSecure(paymentId, status);
        _refresh();
        return null;
      } catch (e) {
        final msg = SupabaseErrorMapper.toUserMessage(e, fallback: 'Unable to update payment status.');
        state = state.copyWith(error: msg);
        return msg;
      }
    }
    repo.updateStatus(paymentId, status);
    _refresh();
    return null;
  }

  Future<String?> updatePaymentMethod(String paymentId, PaymentMethod method) async {
    final repo = ref.read(cashierRepositoryProvider);
    if (SupabaseService.isInitialized) {
      try {
        await repo.updateMethodSecure(paymentId, method);
        _refresh();
        return null;
      } catch (e) {
        final msg = SupabaseErrorMapper.toUserMessage(e, fallback: 'Unable to update payment method.');
        state = state.copyWith(error: msg);
        return msg;
      }
    }
    repo.updateMethod(paymentId, method);
    _refresh();
    return null;
  }

  Future<({PaymentRecord? record, String? error})> recordPaymentForBooking({
    required Booking booking,
    required PaymentMethod method,
    String? note,
  }) async {
    final repo = ref.read(cashierRepositoryProvider);
    if (SupabaseService.isInitialized) {
      try {
        final record = await repo.recordPaymentSecure(
          booking: booking,
          method: method,
          note: note,
          idempotencyKey: 'frontdesk:${booking.id}:${method.name}',
        );
        _refresh();
        return (record: record, error: null);
      } catch (e) {
        final msg = SupabaseErrorMapper.toUserMessage(
          e,
          fallback: 'Unable to record payment. Please try again.',
        );
        state = state.copyWith(error: msg);
        return (record: null, error: msg);
      }
    }

    final existing = state.paymentForBooking(booking.reference);
    if (existing != null) {
      repo.updateStatus(existing.id, PaymentStatus.paid);
      repo.updateMethod(existing.id, method);
      _refresh();
      return (record: state.paymentForBooking(booking.reference), error: null);
    }
    final record = repo.createPayment(
      bookingReference: booking.reference,
      guestName: booking.guestName,
      guestEmail: booking.guestEmail,
      roomNumber: booking.roomNumber,
      amountEtb: booking.totalAmountEtb,
      method: method,
      status: PaymentStatus.paid,
      note: note ?? 'Front desk payment collected.',
    );
    _refresh();
    return (record: record, error: null);
  }

  void removePayment(String paymentId) {
    // No direct delete in Supabase (payments are financial records). Local demo only.
    if (SupabaseService.isInitialized) return;
    ref.read(cashierRepositoryProvider).remove(paymentId);
    _refresh();
  }
}

final cashierProvider = NotifierProvider<CashierNotifier, CashierState>(
  CashierNotifier.new,
);

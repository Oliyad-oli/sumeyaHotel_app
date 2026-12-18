import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/models/payment_models.dart';
import 'package:sumeya_hotel_app/data/repositories/cashier_repository.dart';

class CashierState {
  final int selectedTab;
  final List<PaymentRecord> payments;

  const CashierState({
    this.selectedTab = 0,
    required this.payments,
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

  CashierState copyWith({int? selectedTab, List<PaymentRecord>? payments}) {
    return CashierState(
      selectedTab: selectedTab ?? this.selectedTab,
      payments: payments ?? this.payments,
    );
  }
}

class CashierNotifier extends Notifier<CashierState> {
  @override
  CashierState build() {
    final repo = ref.read(cashierRepositoryProvider);
    return CashierState(payments: repo.payments);
  }

  void setTab(int index) {
    if (index < 0 || index > 4) return;
    state = state.copyWith(selectedTab: index);
  }

  void _refresh() {
    state = state.copyWith(payments: ref.read(cashierRepositoryProvider).payments);
  }

  void updatePaymentStatus(String paymentId, PaymentStatus status) {
    ref.read(cashierRepositoryProvider).updateStatus(paymentId, status);
    _refresh();
  }

  void updatePaymentMethod(String paymentId, PaymentMethod method) {
    ref.read(cashierRepositoryProvider).updateMethod(paymentId, method);
    _refresh();
  }

  PaymentRecord? recordPaymentForBooking({
    required Booking booking,
    required PaymentMethod method,
    String? note,
  }) {
    final repo = ref.read(cashierRepositoryProvider);
    final existing = state.paymentForBooking(booking.reference);
    if (existing != null) {
      repo.updateStatus(existing.id, PaymentStatus.paid);
      repo.updateMethod(existing.id, method);
      _refresh();
      return state.paymentForBooking(booking.reference);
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
    return record;
  }

  void removePayment(String paymentId) {
    ref.read(cashierRepositoryProvider).remove(paymentId);
    _refresh();
  }
}

final cashierProvider = NotifierProvider<CashierNotifier, CashierState>(
  CashierNotifier.new,
);

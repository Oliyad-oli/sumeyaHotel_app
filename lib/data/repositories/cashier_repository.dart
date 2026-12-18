import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/payment_models.dart';

/// In-memory repository for cashier payments and receipts (frontend demo).
class CashierRepository {
  final List<PaymentRecord> _payments;
  int _sequence = 3100;

  CashierRepository() : _payments = _seedPayments();

  List<PaymentRecord> get payments => List.unmodifiable(_payments);

  static List<PaymentRecord> _seedPayments() {
    final now = DateTime.now();
    return [
      PaymentRecord(
        id: 'pay-1',
        receiptNumber: 'RCPT-2026-3101',
        bookingReference: 'SH-2026-1041',
        guestName: 'Abebe Bikila',
        guestEmail: 'guest@sumeyahotel.et',
        roomNumber: '201',
        amountEtb: 8625.00,
        method: PaymentMethod.card,
        status: PaymentStatus.paid,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        paidAt: now.subtract(const Duration(days: 1, hours: 2)),
        note: 'Full booking payment.',
      ),
      PaymentRecord(
        id: 'pay-2',
        receiptNumber: 'RCPT-2026-3102',
        bookingReference: 'SH-2026-1042',
        guestName: 'Marcus Lindqvist',
        guestEmail: 'marcus.l@nordictravel.se',
        roomNumber: '302',
        amountEtb: 23000.00,
        method: PaymentMethod.bankTransfer,
        status: PaymentStatus.paid,
        createdAt: now.subtract(const Duration(days: 2)),
        paidAt: now.subtract(const Duration(days: 2)),
        note: 'Corporate transfer confirmed.',
      ),
      PaymentRecord(
        id: 'pay-3',
        receiptNumber: 'RCPT-2026-3103',
        bookingReference: 'SH-2026-1043',
        guestName: 'Dr. Hanna Mekonnen',
        guestEmail: 'hanna.mekonnen@example.org',
        roomNumber: '401',
        amountEtb: 11500.00,
        method: PaymentMethod.cash,
        status: PaymentStatus.pending,
        createdAt: now.subtract(const Duration(hours: 5)),
        note: 'Balance due at check-out.',
      ),
      PaymentRecord(
        id: 'pay-4',
        receiptNumber: 'RCPT-2026-3104',
        bookingReference: 'SH-2026-1044',
        guestName: 'Fatima Hassan',
        guestEmail: 'fatima.h@example.com',
        roomNumber: '204',
        amountEtb: 5750.00,
        method: PaymentMethod.mobileBanking,
        status: PaymentStatus.refunded,
        createdAt: now.subtract(const Duration(days: 3)),
        paidAt: now.subtract(const Duration(days: 3)),
        note: 'Refunded after cancellation.',
      ),
      PaymentRecord(
        id: 'pay-5',
        receiptNumber: 'RCPT-2026-3105',
        bookingReference: 'SH-2026-1045',
        guestName: 'Yared Tadesse',
        guestEmail: 'yared.t@example.com',
        roomNumber: '105',
        amountEtb: 3162.50,
        method: PaymentMethod.card,
        status: PaymentStatus.pending,
        createdAt: now.subtract(const Duration(hours: 1)),
        note: 'Awaiting card confirmation.',
      ),
    ];
  }

  void addPayment(PaymentRecord payment) {
    _payments.insert(0, payment);
  }

  PaymentRecord createPayment({
    required String bookingReference,
    required String guestName,
    required String guestEmail,
    required String roomNumber,
    required double amountEtb,
    required PaymentMethod method,
    required PaymentStatus status,
    String? note,
  }) {
    _sequence++;
    final now = DateTime.now();
    final record = PaymentRecord(
      id: 'pay-$_sequence',
      receiptNumber: 'RCPT-2026-$_sequence',
      bookingReference: bookingReference,
      guestName: guestName,
      guestEmail: guestEmail,
      roomNumber: roomNumber,
      amountEtb: amountEtb,
      method: method,
      status: status,
      createdAt: now,
      paidAt: status == PaymentStatus.paid ? now : null,
      note: note,
    );
    _payments.insert(0, record);
    return record;
  }

  void updateStatus(String paymentId, PaymentStatus status) {
    final index = _payments.indexWhere((p) => p.id == paymentId);
    if (index == -1) return;
    final payment = _payments[index];
    _payments[index] = payment.copyWith(
      status: status,
      paidAt: status == PaymentStatus.paid ? DateTime.now() : payment.paidAt,
    );
  }

  void updateMethod(String paymentId, PaymentMethod method) {
    final index = _payments.indexWhere((p) => p.id == paymentId);
    if (index == -1) return;
    _payments[index] = _payments[index].copyWith(method: method);
  }

  void remove(String paymentId) {
    _payments.removeWhere((p) => p.id == paymentId);
  }
}

final cashierRepositoryProvider = Provider<CashierRepository>((ref) {
  return CashierRepository();
});

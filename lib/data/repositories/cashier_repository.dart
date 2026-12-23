import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/models/payment_models.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

/// Repository for cashier payments and receipts.
/// Uses Supabase (RLS + secure RPCs) when configured; falls back to local demo data.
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

  Future<List<PaymentRecord>> fetchRemotePayments() async {
    if (!SupabaseService.isInitialized) return payments;
    final rows = await SupabaseService.client
        .from('payments')
        .select(
          'id, booking_id, receipt_number, amount_etb, method, status, note, created_at, paid_at, '
          'bookings(reference, guest_name, guest_email, rooms(room_number))',
        )
        .order('created_at', ascending: false)
        .limit(200);

    final mapped = (rows as List)
        .map((raw) => _fromRow(Map<String, dynamic>.from(raw as Map)))
        .toList();
    _payments
      ..clear()
      ..addAll(mapped);
    return payments;
  }

  Future<PaymentRecord> recordPaymentSecure({
    required Booking booking,
    required PaymentMethod method,
    String? note,
    String? idempotencyKey,
  }) async {
    final response = await SupabaseService.client.rpc(
      'record_payment_secure',
      params: {
        'p_booking_id': booking.id,
        'p_amount_etb': booking.totalAmountEtb,
        'p_payment_method': _methodToDb(method),
        'p_transaction_ref': null,
        'p_note': (note == null || note.trim().isEmpty)
            ? 'Front desk payment collected.'
            : note.trim(),
        'p_idempotency_key': idempotencyKey,
      },
    );

    final row = Map<String, dynamic>.from(response as Map);
    // RPC returns payment row without joins; refresh list for full display.
    await fetchRemotePayments();
    final id = row['id'] as String?;
    return _payments.where((p) => p.id == id).firstOrNull ??
        _fromRow(row, fallbackBooking: booking);
  }

  Future<PaymentRecord> updateStatusSecure(
    String paymentId,
    PaymentStatus status, {
    String? note,
  }) async {
    final response = await SupabaseService.client.rpc(
      'update_payment_status_secure',
      params: {
        'p_payment_id': paymentId,
        'p_new_status': _statusToDb(status),
        'p_note': note,
      },
    );
    final row = Map<String, dynamic>.from(response as Map);
    await fetchRemotePayments();
    final id = row['id'] as String?;
    return _payments.where((p) => p.id == id).firstOrNull ?? _fromRow(row);
  }

  Future<PaymentRecord> updateMethodSecure(
    String paymentId,
    PaymentMethod method, {
    String? note,
  }) async {
    final response = await SupabaseService.client.rpc(
      'update_payment_method_secure',
      params: {
        'p_payment_id': paymentId,
        'p_payment_method': _methodToDb(method),
        'p_note': note,
      },
    );
    final row = Map<String, dynamic>.from(response as Map);
    await fetchRemotePayments();
    final id = row['id'] as String?;
    return _payments.where((p) => p.id == id).firstOrNull ?? _fromRow(row);
  }

  // Local fallback methods (used when Supabase is not configured / tests)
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

  static PaymentRecord _fromRow(
    Map<String, dynamic> row, {
    Booking? fallbackBooking,
  }) {
    final booking = row['bookings'] as Map<String, dynamic>?;
    final room = booking?['rooms'] as Map<String, dynamic>?;
    return PaymentRecord(
      id: (row['id'] as String?) ?? '',
      receiptNumber: (row['receipt_number'] as String?) ?? '',
      bookingReference:
          (booking?['reference'] as String?) ?? fallbackBooking?.reference ?? '',
      guestName:
          (booking?['guest_name'] as String?) ?? fallbackBooking?.guestName ?? 'Guest',
      guestEmail:
          (booking?['guest_email'] as String?) ?? fallbackBooking?.guestEmail ?? '',
      roomNumber:
          (room?['room_number'] as String?) ?? fallbackBooking?.roomNumber ?? '-',
      amountEtb: (row['amount_etb'] as num?)?.toDouble() ?? 0,
      method: _parseMethod((row['method'] as String?) ?? 'cash'),
      status: _parseStatus((row['status'] as String?) ?? 'pending'),
      createdAt: row['created_at'] != null
          ? DateTime.parse(row['created_at'] as String)
          : DateTime.now(),
      paidAt: row['paid_at'] != null ? DateTime.parse(row['paid_at'] as String) : null,
      note: row['note'] as String?,
      bookingId: (row['booking_id'] as String?) ?? fallbackBooking?.id,
    );
  }

  static PaymentMethod _parseMethod(String value) {
    switch (value.toLowerCase()) {
      case 'card':
        return PaymentMethod.card;
      case 'mobile_banking':
        return PaymentMethod.mobileBanking;
      case 'bank_transfer':
        return PaymentMethod.bankTransfer;
      default:
        return PaymentMethod.cash;
    }
  }

  static PaymentStatus _parseStatus(String value) {
    switch (value.toLowerCase()) {
      case 'paid':
        return PaymentStatus.paid;
      case 'refunded':
        return PaymentStatus.refunded;
      case 'failed':
        return PaymentStatus.failed;
      case 'void':
        return PaymentStatus.failed;
      default:
        return PaymentStatus.pending;
    }
  }

  static String _methodToDb(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return 'cash';
      case PaymentMethod.card:
        return 'card';
      case PaymentMethod.mobileBanking:
        return 'mobile_banking';
      case PaymentMethod.bankTransfer:
        return 'bank_transfer';
    }
  }

  static String _statusToDb(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return 'paid';
      case PaymentStatus.pending:
        return 'pending';
      case PaymentStatus.refunded:
        return 'refunded';
      case PaymentStatus.failed:
        return 'failed';
    }
  }
}

final cashierRepositoryProvider = Provider<CashierRepository>((ref) {
  return CashierRepository();
});

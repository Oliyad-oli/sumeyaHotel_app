/// Payment status for cashier-managed transactions.
enum PaymentStatus { paid, pending, refunded, failed }

extension PaymentStatusX on PaymentStatus {
  String get label {
    switch (this) {
      case PaymentStatus.paid:
        return 'Paid';
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.refunded:
        return 'Refunded';
      case PaymentStatus.failed:
        return 'Failed';
    }
  }
}

enum PaymentMethod { cash, card, mobileBanking, bankTransfer }

extension PaymentMethodX on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.card:
        return 'Card';
      case PaymentMethod.mobileBanking:
        return 'Mobile Banking';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
    }
  }
}

/// A single payment/transaction record managed by the cashier.
class PaymentRecord {
  final String id;
  final String receiptNumber;
  final String bookingReference;
  final String? bookingId;
  final String guestName;
  final String guestEmail;
  final String roomNumber;
  final double amountEtb;
  final PaymentMethod method;
  final PaymentStatus status;
  final DateTime createdAt;
  final DateTime? paidAt;
  final String? note;

  const PaymentRecord({
    required this.id,
    required this.receiptNumber,
    required this.bookingReference,
    this.bookingId,
    required this.guestName,
    required this.guestEmail,
    required this.roomNumber,
    required this.amountEtb,
    required this.method,
    required this.status,
    required this.createdAt,
    this.paidAt,
    this.note,
  });

  PaymentRecord copyWith({
    PaymentStatus? status,
    DateTime? paidAt,
    String? note,
    PaymentMethod? method,
    String? bookingId,
  }) {
    return PaymentRecord(
      id: id,
      receiptNumber: receiptNumber,
      bookingReference: bookingReference,
      bookingId: bookingId ?? this.bookingId,
      guestName: guestName,
      guestEmail: guestEmail,
      roomNumber: roomNumber,
      amountEtb: amountEtb,
      method: method ?? this.method,
      status: status ?? this.status,
      createdAt: createdAt,
      paidAt: paidAt ?? this.paidAt,
      note: note ?? this.note,
    );
  }
}

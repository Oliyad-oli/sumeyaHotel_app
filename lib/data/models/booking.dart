enum BookingStatus { confirmed, cancelled, checkedIn, checkedOut }

class Booking {
  final String id;
  final String reference;
  final String guestName;
  final String guestEmail;
  final String guestPhone;
  final String nationality;
  final String categoryId;
  final String roomId;
  final String roomNumber;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int nights;
  final int guests;
  final int rooms;
  final String? specialRequests;
  final double roomRateEtb;
  final double roomSubtotalEtb;
  final double discountEtb;
  final double serviceChargeEtb;
  final double taxEtb;
  final double totalAmountEtb;
  final BookingStatus status;
  final DateTime createdAt;
  final String? cancellationReason;

  const Booking({
    required this.id,
    required this.reference,
    required this.guestName,
    required this.guestEmail,
    required this.guestPhone,
    required this.nationality,
    required this.categoryId,
    required this.roomId,
    required this.roomNumber,
    required this.checkInDate,
    required this.checkOutDate,
    required this.nights,
    required this.guests,
    required this.rooms,
    this.specialRequests,
    required this.roomRateEtb,
    required this.roomSubtotalEtb,
    required this.discountEtb,
    required this.serviceChargeEtb,
    required this.taxEtb,
    required this.totalAmountEtb,
    required this.status,
    required this.createdAt,
    this.cancellationReason,
  });

  Booking copyWith({BookingStatus? status, String? cancellationReason}) {
    return Booking(
      id: id,
      reference: reference,
      guestName: guestName,
      guestEmail: guestEmail,
      guestPhone: guestPhone,
      nationality: nationality,
      categoryId: categoryId,
      roomId: roomId,
      roomNumber: roomNumber,
      checkInDate: checkInDate,
      checkOutDate: checkOutDate,
      nights: nights,
      guests: guests,
      rooms: rooms,
      specialRequests: specialRequests,
      roomRateEtb: roomRateEtb,
      roomSubtotalEtb: roomSubtotalEtb,
      discountEtb: discountEtb,
      serviceChargeEtb: serviceChargeEtb,
      taxEtb: taxEtb,
      totalAmountEtb: totalAmountEtb,
      status: status ?? this.status,
      createdAt: createdAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
    );
  }
}

class BookingDraft {
  final String categoryId;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int guests;
  final int rooms;
  final String guestName;
  final String guestEmail;
  final String guestPhone;
  final String nationality;
  final String specialRequests;

  const BookingDraft({
    required this.categoryId,
    required this.checkInDate,
    required this.checkOutDate,
    required this.guests,
    required this.rooms,
    required this.guestName,
    required this.guestEmail,
    required this.guestPhone,
    required this.nationality,
    required this.specialRequests,
  });
}

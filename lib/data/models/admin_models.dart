enum AdminCustomerStatus { active, inactive }

class AdminCustomer {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String nationality;
  final AdminCustomerStatus status;
  final int bookings;

  const AdminCustomer({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.nationality,
    required this.status,
    required this.bookings,
  });

  AdminCustomer copyWith({
    String? name,
    String? email,
    String? phone,
    String? nationality,
    AdminCustomerStatus? status,
    int? bookings,
  }) {
    return AdminCustomer(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      nationality: nationality ?? this.nationality,
      status: status ?? this.status,
      bookings: bookings ?? this.bookings,
    );
  }
}

class AdminEmployee {
  final String id;
  final String name;
  final String email;
  final String department;
  final String role;
  final bool active;

  const AdminEmployee({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
    required this.role,
    required this.active,
  });
}

class AdminSettings {
  final String hotelName;
  final String receptionPhone;
  final String email;
  final double vatPercent;
  final double serviceChargePercent;
  final String address;
  final String checkInTime;
  final String checkOutTime;
  final bool smokeFree;
  final bool autoAssignRooms;

  const AdminSettings({
    required this.hotelName,
    required this.receptionPhone,
    required this.email,
    required this.vatPercent,
    required this.serviceChargePercent,
    this.address = '',
    this.checkInTime = '2:00 PM',
    this.checkOutTime = '11:00 AM',
    this.smokeFree = true,
    this.autoAssignRooms = true,
  });

  AdminSettings copyWith({
    String? hotelName,
    String? receptionPhone,
    String? email,
    double? vatPercent,
    double? serviceChargePercent,
    String? address,
    String? checkInTime,
    String? checkOutTime,
    bool? smokeFree,
    bool? autoAssignRooms,
  }) {
    return AdminSettings(
      hotelName: hotelName ?? this.hotelName,
      receptionPhone: receptionPhone ?? this.receptionPhone,
      email: email ?? this.email,
      vatPercent: vatPercent ?? this.vatPercent,
      serviceChargePercent: serviceChargePercent ?? this.serviceChargePercent,
      address: address ?? this.address,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      smokeFree: smokeFree ?? this.smokeFree,
      autoAssignRooms: autoAssignRooms ?? this.autoAssignRooms,
    );
  }
}

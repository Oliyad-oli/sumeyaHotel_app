import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/mock_data/rooms_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/admin_models.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/data/models/room_unit.dart';
import 'package:sumeya_hotel_app/data/repositories/admin_repository.dart';

/// Shared state for Module 10: Admin Dashboard.
class AdminState {
  final int selectedTab;
  final List<RoomUnit> rooms;
  final List<RoomCategory> categories;
  final List<AdminCustomer> customers;
  final List<AdminEmployee> employees;
  final List<HotelService> services;
  final List<Booking> sampleBookings;
  final AdminSettings settings;

  const AdminState({
    this.selectedTab = 0,
    required this.rooms,
    required this.categories,
    required this.customers,
    required this.employees,
    required this.services,
    required this.sampleBookings,
    required this.settings,
  });

  int get availableRooms =>
      rooms.where((room) => room.status == RoomUnitStatus.available).length;

  int get occupiedRooms =>
      rooms.where((room) => room.status == RoomUnitStatus.occupied).length;

  int get reservedRooms =>
      rooms.where((room) => room.status == RoomUnitStatus.reserved).length;

  int get cleaningRooms =>
      rooms.where((room) => room.status == RoomUnitStatus.cleaning).length;

  int get maintenanceRooms =>
      rooms.where((room) => room.status == RoomUnitStatus.maintenance).length;

  int get occupancyPercent {
    if (rooms.isEmpty) return 0;
    return ((occupiedRooms / rooms.length) * 100).round();
  }

  RoomCategory? categoryFor(String categoryId) {
    for (final category in categories) {
      if (category.id == categoryId) return category;
    }
    return null;
  }

  /// Combines live customer bookings from the current session with local demo
  /// bookings so Admin Overview, Bookings, and Reports are immediately rich.
  List<Booking> mergedBookings(List<Booking> liveBookings) {
    final liveIds = liveBookings.map((b) => b.id).toSet();
    return [
      ...liveBookings,
      ...sampleBookings.where((b) => !liveIds.contains(b.id)),
    ];
  }

  AdminState copyWith({
    int? selectedTab,
    List<RoomUnit>? rooms,
    List<RoomCategory>? categories,
    List<AdminCustomer>? customers,
    List<AdminEmployee>? employees,
    List<HotelService>? services,
    List<Booking>? sampleBookings,
    AdminSettings? settings,
  }) {
    return AdminState(
      selectedTab: selectedTab ?? this.selectedTab,
      rooms: rooms ?? this.rooms,
      categories: categories ?? this.categories,
      customers: customers ?? this.customers,
      employees: employees ?? this.employees,
      services: services ?? this.services,
      sampleBookings: sampleBookings ?? this.sampleBookings,
      settings: settings ?? this.settings,
    );
  }
}

class AdminNotifier extends Notifier<AdminState> {
  @override
  AdminState build() {
    final repository = ref.read(adminRepositoryProvider);
    final categories = List<RoomCategory>.from(RoomsMockData.categories);
    return AdminState(
      selectedTab: 0,
      rooms: repository.rooms,
      categories: categories,
      customers: repository.customers,
      employees: repository.employees,
      services: repository.services,
      sampleBookings: _buildSampleBookings(categories),
      settings: repository.settings,
    );
  }

  void setTab(int index) {
    if (index < 0 || index > 7) return;
    state = state.copyWith(selectedTab: index);
  }

  // ---------------------------------------------------------------------------
  // Room Units & Categories Management
  // ---------------------------------------------------------------------------

  String? addRoom({
    required String roomNumber,
    required int floor,
    required String categoryId,
    required bool hasBalcony,
  }) {
    try {
      final repository = ref.read(adminRepositoryProvider);
      repository.addRoom(
        roomNumber: roomNumber.trim(),
        floor: floor,
        categoryId: categoryId,
        hasBalcony: hasBalcony,
      );
      state = state.copyWith(rooms: repository.rooms);
      return null;
    } on StateError catch (error) {
      return error.message;
    }
  }

  void updateRoom({
    required String roomId,
    required String roomNumber,
    required int floor,
    required String categoryId,
    required bool hasBalcony,
  }) {
    final repository = ref.read(adminRepositoryProvider);
    repository.updateRoom(
      roomId: roomId,
      roomNumber: roomNumber.trim(),
      floor: floor,
      categoryId: categoryId,
      hasBalcony: hasBalcony,
    );
    state = state.copyWith(rooms: repository.rooms);
  }

  void updateRoomStatus(String roomId, RoomUnitStatus status) {
    final repository = ref.read(adminRepositoryProvider);
    repository.updateRoomStatus(roomId, status);
    state = state.copyWith(rooms: repository.rooms);
  }

  void deleteRoom(String roomId) {
    final repository = ref.read(adminRepositoryProvider);
    repository.deleteRoom(roomId);
    state = state.copyWith(rooms: repository.rooms);
  }

  void updateCategory({
    required String categoryId,
    required String name,
    required String tagline,
    required double baseRateEtb,
    required int maxGuests,
    required int sizeSqm,
    required bool balconyIncluded,
  }) {
    final updated = state.categories.map((category) {
      if (category.id != categoryId) return category;
      return RoomCategory(
        id: category.id,
        name: name.trim(),
        tagline: tagline.trim(),
        description: category.description,
        baseRateEtb: baseRateEtb,
        maxGuests: maxGuests,
        sizeSqm: sizeSqm,
        bedConfig: category.bedConfig,
        balconyIncluded: balconyIncluded,
        amenities: category.amenities,
        imageAsset: category.imageAsset,
        galleryAssets: category.galleryAssets,
        availableUnits: category.availableUnits,
        featured: category.featured,
      );
    }).toList();
    state = state.copyWith(categories: updated);
  }

  // ---------------------------------------------------------------------------
  // Sample Bookings Status Updates (local admin demo state)
  // ---------------------------------------------------------------------------

  bool isSampleBooking(String bookingId) =>
      state.sampleBookings.any((b) => b.id == bookingId);

  void updateSampleBookingStatus(
    String bookingId,
    BookingStatus status, {
    String? cancellationReason,
  }) {
    final updated = state.sampleBookings.map((booking) {
      if (booking.id != bookingId) return booking;
      return booking.copyWith(
        status: status,
        cancellationReason: cancellationReason,
      );
    }).toList();
    state = state.copyWith(sampleBookings: updated);
  }

  // ---------------------------------------------------------------------------
  // Customer Management
  // ---------------------------------------------------------------------------

  void updateCustomer({
    required String customerId,
    required String name,
    required String email,
    required String phone,
    required String nationality,
  }) {
    final repository = ref.read(adminRepositoryProvider);
    repository.updateCustomer(
      customerId: customerId,
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      nationality: nationality.trim(),
    );
    state = state.copyWith(customers: repository.customers);
  }

  void toggleCustomer(String customerId) {
    final repository = ref.read(adminRepositoryProvider);
    repository.toggleCustomer(customerId);
    state = state.copyWith(customers: repository.customers);
  }

  // ---------------------------------------------------------------------------
  // Employee Management
  // ---------------------------------------------------------------------------

  String? addEmployee({
    required String name,
    required String email,
    required String department,
    required String role,
  }) {
    try {
      final repository = ref.read(adminRepositoryProvider);
      repository.addEmployee(
        name: name.trim(),
        email: email.trim(),
        department: department.trim(),
        role: role.trim(),
      );
      state = state.copyWith(employees: repository.employees);
      return null;
    } on StateError catch (error) {
      return error.message;
    }
  }

  void updateEmployee({
    required String employeeId,
    required String name,
    required String email,
    required String department,
    required String role,
  }) {
    final repository = ref.read(adminRepositoryProvider);
    repository.updateEmployee(
      employeeId: employeeId,
      name: name.trim(),
      email: email.trim(),
      department: department.trim(),
      role: role.trim(),
    );
    state = state.copyWith(employees: repository.employees);
  }

  void toggleEmployee(String employeeId) {
    final repository = ref.read(adminRepositoryProvider);
    repository.toggleEmployee(employeeId);
    state = state.copyWith(employees: repository.employees);
  }

  void deleteEmployee(String employeeId) {
    final repository = ref.read(adminRepositoryProvider);
    repository.deleteEmployee(employeeId);
    state = state.copyWith(employees: repository.employees);
  }

  // ---------------------------------------------------------------------------
  // Service Management
  // ---------------------------------------------------------------------------

  void addService(HotelService service) {
    final repository = ref.read(adminRepositoryProvider);
    repository.addService(service);
    state = state.copyWith(services: repository.services);
  }

  void updateService(HotelService service) {
    final repository = ref.read(adminRepositoryProvider);
    repository.updateService(service);
    state = state.copyWith(services: repository.services);
  }

  void toggleService(String serviceId) {
    final repository = ref.read(adminRepositoryProvider);
    repository.toggleService(serviceId);
    state = state.copyWith(services: repository.services);
  }

  void deleteService(String serviceId) {
    final repository = ref.read(adminRepositoryProvider);
    repository.deleteService(serviceId);
    state = state.copyWith(services: repository.services);
  }

  // ---------------------------------------------------------------------------
  // Hotel Settings
  // ---------------------------------------------------------------------------

  void updateSettings(AdminSettings settings) {
    final repository = ref.read(adminRepositoryProvider);
    repository.updateSettings(settings);
    state = state.copyWith(settings: repository.settings);
  }
}

List<Booking> _buildSampleBookings(List<RoomCategory> categories) {
  final now = DateTime.now();
  String pickCategory(int index) =>
      categories.isEmpty ? 'standard' : categories[index % categories.length].id;
  double rateFor(int index) => categories.isEmpty
      ? 2500
      : categories[index % categories.length].baseRateEtb;

  Booking buildItem({
    required String id,
    required String reference,
    required String guestName,
    required String guestEmail,
    required String guestPhone,
    required String nationality,
    required int categoryIndex,
    required String roomNumber,
    required int startOffsetDays,
    required int nights,
    required int guests,
    required BookingStatus status,
    String? specialRequests,
    String? cancellationReason,
  }) {
    final rate = rateFor(categoryIndex);
    final subtotal = rate * nights;
    final serviceCharge = subtotal * 0.10;
    final tax = subtotal * 0.15;
    final total = subtotal + serviceCharge + tax;
    return Booking(
      id: id,
      reference: reference,
      guestName: guestName,
      guestEmail: guestEmail,
      guestPhone: guestPhone,
      nationality: nationality,
      categoryId: pickCategory(categoryIndex),
      roomId: 'room-$roomNumber',
      roomNumber: roomNumber,
      checkInDate: now.add(Duration(days: startOffsetDays)),
      checkOutDate: now.add(Duration(days: startOffsetDays + nights)),
      nights: nights,
      guests: guests,
      rooms: 1,
      specialRequests: specialRequests,
      roomRateEtb: rate,
      roomSubtotalEtb: subtotal,
      discountEtb: 0,
      serviceChargeEtb: serviceCharge,
      taxEtb: tax,
      totalAmountEtb: total,
      status: status,
      createdAt: now.subtract(Duration(days: 2 + categoryIndex)),
      cancellationReason: cancellationReason,
    );
  }

  return [
    buildItem(
      id: 'demo-bk-101',
      reference: 'SH-2026-1041',
      guestName: 'Abebe Bikila',
      guestEmail: 'guest@sumeyahotel.et',
      guestPhone: '+251 91 234 5678',
      nationality: 'Ethiopia',
      categoryIndex: 0,
      roomNumber: '201',
      startOffsetDays: 2,
      nights: 3,
      guests: 2,
      status: BookingStatus.confirmed,
      specialRequests: 'Early check-in if available.',
    ),
    buildItem(
      id: 'demo-bk-102',
      reference: 'SH-2026-1042',
      guestName: 'Marcus Lindqvist',
      guestEmail: 'marcus.l@nordictravel.se',
      guestPhone: '+46 70 312 4490',
      nationality: 'Sweden',
      categoryIndex: 1,
      roomNumber: '302',
      startOffsetDays: -1,
      nights: 4,
      guests: 2,
      status: BookingStatus.checkedIn,
      specialRequests: 'Airport pickup requested.',
    ),
    buildItem(
      id: 'demo-bk-103',
      reference: 'SH-2026-1043',
      guestName: 'Dr. Hanna Mekonnen',
      guestEmail: 'hanna.mekonnen@example.org',
      guestPhone: '+251 92 445 8810',
      nationality: 'Ethiopia',
      categoryIndex: 2,
      roomNumber: '401',
      startOffsetDays: -5,
      nights: 2,
      guests: 1,
      status: BookingStatus.checkedOut,
    ),
    buildItem(
      id: 'demo-bk-104',
      reference: 'SH-2026-1044',
      guestName: 'Fatima Hassan',
      guestEmail: 'fatima.h@example.com',
      guestPhone: '+251 91 778 2310',
      nationality: 'Ethiopia',
      categoryIndex: 1,
      roomNumber: '204',
      startOffsetDays: 5,
      nights: 2,
      guests: 3,
      status: BookingStatus.cancelled,
      cancellationReason: 'Travel schedule postponed.',
    ),
  ];
}

final adminProvider = NotifierProvider<AdminNotifier, AdminState>(
  AdminNotifier.new,
);

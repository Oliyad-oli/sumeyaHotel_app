import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/mock_data/rooms_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/admin_models.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/data/models/room_unit.dart';
import 'package:sumeya_hotel_app/data/repositories/admin_repository.dart';
import 'package:sumeya_hotel_app/data/services/supabase_error_mapper.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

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
  final bool isLoading;
  final String? error;

  const AdminState({
    this.selectedTab = 0,
    required this.rooms,
    required this.categories,
    required this.customers,
    required this.employees,
    required this.services,
    required this.sampleBookings,
    required this.settings,
    this.isLoading = false,
    this.error,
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
    if (SupabaseService.isInitialized) return liveBookings;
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
    bool? isLoading,
    String? error,
    bool clearError = false,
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
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AdminNotifier extends Notifier<AdminState> {
  @override
  AdminState build() {
    final repository = ref.read(adminRepositoryProvider);
    final categories = repository.categories.isNotEmpty
        ? repository.categories
        : (SupabaseService.isInitialized ? const <RoomCategory>[] : List<RoomCategory>.from(RoomsMockData.categories));
    if (SupabaseService.isInitialized) {
      Future.microtask(loadRemoteData);
      return AdminState(
        selectedTab: 0,
        rooms: const [],
        categories: categories,
        customers: const [],
        employees: const [],
        services: const [],
        sampleBookings: const [],
        settings: repository.settings,
        isLoading: true,
      );
    }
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

  Future<void> loadRemoteData() async {
    if (!SupabaseService.isInitialized) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(adminRepositoryProvider);
      await repo.fetchRemoteAll();
      state = state.copyWith(
        isLoading: false,
        rooms: repo.rooms,
        categories: repo.categories.isNotEmpty ? repo.categories : state.categories,
        customers: repo.customers,
        employees: repo.employees,
        services: repo.services,
        settings: repo.settings,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Unable to load admin data.'),
      );
    }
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
      if (SupabaseService.isInitialized) {
        Future.microtask(() async {
          try {
            await SupabaseService.client.from('rooms').insert({
              'room_number': roomNumber.trim(),
              'floor': floor,
              'category_id': categoryId,
              'status': 'available',
              'is_active': true,
            });
            await loadRemoteData();
          } catch (_) {}
        });
      }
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
    if (SupabaseService.isInitialized) {
      Future.microtask(() async {
        try {
          await SupabaseService.client.from('rooms').update({
            'room_number': roomNumber.trim(),
            'floor': floor,
            'category_id': categoryId,
          }).eq('id', roomId);
          await loadRemoteData();
        } catch (e) {
          state = state.copyWith(
            error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Admin data sync failed. Please refresh.'),
          );
        }
      });
    }
  }

  void updateRoomStatus(String roomId, RoomUnitStatus status) {
    final repository = ref.read(adminRepositoryProvider);
    repository.updateRoomStatus(roomId, status);
    state = state.copyWith(rooms: repository.rooms);
    if (SupabaseService.isInitialized) {
      Future.microtask(() async {
        try {
          await SupabaseService.client.from('rooms').update({
            'status': _roomStatusToDb(status),
          }).eq('id', roomId);
        } catch (e) {
          state = state.copyWith(
            error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Admin data sync failed. Please refresh.'),
          );
        }
      });
    }
  }

  void deleteRoom(String roomId) {
    final repository = ref.read(adminRepositoryProvider);
    repository.deleteRoom(roomId);
    state = state.copyWith(rooms: repository.rooms);
    if (SupabaseService.isInitialized) {
      Future.microtask(() async {
        try {
          await SupabaseService.client.from('rooms').delete().eq('id', roomId);
        } catch (e) {
          state = state.copyWith(
            error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Admin data sync failed. Please refresh.'),
          );
        }
      });
    }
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
    if (SupabaseService.isInitialized) {
      Future.microtask(() async {
        try {
          await SupabaseService.client.from('room_categories').update({
            'name': name.trim(),
            'base_rate_etb': baseRateEtb,
            'max_occupancy': maxGuests,
          }).eq('id', categoryId);
          await loadRemoteData();
        } catch (e) {
          state = state.copyWith(
            error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Admin data sync failed. Please refresh.'),
          );
        }
      });
    }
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

  Future<String?> applyBookingStatusSecure(
    String bookingId,
    BookingStatus status, {
    String? cancellationReason,
  }) async {
    if (!SupabaseService.isInitialized) return null;
    try {
      final client = SupabaseService.client;
      if (status == BookingStatus.cancelled) {
        await client.rpc('cancel_booking_secure', params: {
          'p_booking_id': bookingId,
          'p_cancellation_reason': (cancellationReason == null || cancellationReason.trim().isEmpty)
              ? 'Cancelled by staff'
              : cancellationReason.trim(),
        });
      } else {
        await client.rpc('update_booking_status_secure', params: {
          'p_booking_id': bookingId,
          'p_new_status': _bookingStatusToDb(status),
          'p_note': 'Updated by staff dashboard',
        });
      }
      return null;
    } catch (e) {
      return SupabaseErrorMapper.toUserMessage(e, fallback: 'Unable to update booking status.');
    }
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
    if (SupabaseService.isInitialized) {
      Future.microtask(() async {
        try {
          await SupabaseService.client.from('profiles').update({
            'full_name': name.trim(),
            'phone': phone.trim(),
            'nationality': nationality.trim(),
          }).eq('id', customerId);
          await loadRemoteData();
        } catch (e) {
          state = state.copyWith(
            error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Admin data sync failed. Please refresh.'),
          );
        }
      });
    }
  }

  void toggleCustomer(String customerId) {
    final repository = ref.read(adminRepositoryProvider);
    final before = state.customers.where((c) => c.id == customerId).firstOrNull;
    repository.toggleCustomer(customerId);
    state = state.copyWith(customers: repository.customers);
    if (SupabaseService.isInitialized && before != null) {
      final newStatus = before.status == AdminCustomerStatus.active ? 'suspended' : 'active';
      Future.microtask(() async {
        try {
          await SupabaseService.client.rpc('set_account_status_secure', params: {
            'p_target_user_id': customerId,
            'p_new_status': newStatus,
            'p_reason': 'Updated by admin dashboard',
          });
          await loadRemoteData();
        } catch (e) {
          state = state.copyWith(
            error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Admin data sync failed. Please refresh.'),
          );
        }
      });
    }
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
    if (SupabaseService.isInitialized) {
      // Secure staff creation requires server-side invite/admin API (Edge Function).
      return 'Create staff accounts via Supabase Dashboard/Auth invite, then assign role here.';
    }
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
    if (SupabaseService.isInitialized) {
      Future.microtask(() async {
        try {
          final roleDb = _roleToDb(role);
          await SupabaseService.client.rpc('assign_staff_role', params: {
            'p_target_user_id': employeeId,
            'p_new_role': roleDb,
            'p_job_title': role.trim(),
            'p_department': department.trim(),
          });
          await SupabaseService.client.from('profiles').update({
            'full_name': name.trim(),
          }).eq('id', employeeId);
          await loadRemoteData();
        } catch (e) {
          state = state.copyWith(
            error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Admin data sync failed. Please refresh.'),
          );
        }
      });
    }
  }

  void toggleEmployee(String employeeId) {
    final repository = ref.read(adminRepositoryProvider);
    final before = state.employees.where((e) => e.id == employeeId).firstOrNull;
    repository.toggleEmployee(employeeId);
    state = state.copyWith(employees: repository.employees);
    if (SupabaseService.isInitialized && before != null) {
      final newStatus = before.active ? 'suspended' : 'active';
      Future.microtask(() async {
        try {
          await SupabaseService.client.rpc('set_account_status_secure', params: {
            'p_target_user_id': employeeId,
            'p_new_status': newStatus,
            'p_reason': 'Updated by admin dashboard',
          });
          await loadRemoteData();
        } catch (e) {
          state = state.copyWith(
            error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Admin data sync failed. Please refresh.'),
          );
        }
      });
    }
  }

  void deleteEmployee(String employeeId) {
    // Never delete auth users from client. Suspend instead in remote mode.
    if (SupabaseService.isInitialized) {
      final before = state.employees.where((e) => e.id == employeeId).firstOrNull;
      if (before != null) {
        toggleEmployee(employeeId);
      }
      return;
    }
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
    if (SupabaseService.isInitialized) {
      Future.microtask(() async {
        try {
          await SupabaseService.client.from('services').insert({
            'name': service.name,
            'description': service.description,
            'category': service.category,
            'price_etb': service.priceEtb,
            'image_path': service.imageAsset,
            'is_active': service.available,
          });
          await loadRemoteData();
        } catch (e) {
          state = state.copyWith(
            error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Admin data sync failed. Please refresh.'),
          );
        }
      });
    }
  }

  void updateService(HotelService service) {
    final repository = ref.read(adminRepositoryProvider);
    repository.updateService(service);
    state = state.copyWith(services: repository.services);
    if (SupabaseService.isInitialized) {
      Future.microtask(() async {
        try {
          await SupabaseService.client.from('services').update({
            'name': service.name,
            'description': service.description,
            'category': service.category,
            'price_etb': service.priceEtb,
            'image_path': service.imageAsset,
            'is_active': service.available,
          }).eq('id', service.id);
          await loadRemoteData();
        } catch (e) {
          state = state.copyWith(
            error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Admin data sync failed. Please refresh.'),
          );
        }
      });
    }
  }

  void toggleService(String serviceId) {
    final repository = ref.read(adminRepositoryProvider);
    final before = state.services.where((s) => s.id == serviceId).firstOrNull;
    repository.toggleService(serviceId);
    state = state.copyWith(services: repository.services);
    if (SupabaseService.isInitialized && before != null) {
      Future.microtask(() async {
        try {
          await SupabaseService.client.from('services').update({
            'is_active': !before.available,
          }).eq('id', serviceId);
        } catch (e) {
          state = state.copyWith(
            error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Admin data sync failed. Please refresh.'),
          );
        }
      });
    }
  }

  void deleteService(String serviceId) {
    final repository = ref.read(adminRepositoryProvider);
    repository.deleteService(serviceId);
    state = state.copyWith(services: repository.services);
    if (SupabaseService.isInitialized) {
      Future.microtask(() async {
        try {
          await SupabaseService.client.from('services').delete().eq('id', serviceId);
        } catch (e) {
          state = state.copyWith(
            error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Admin data sync failed. Please refresh.'),
          );
        }
      });
    }
  }

  // ---------------------------------------------------------------------------
  // Hotel Settings
  // ---------------------------------------------------------------------------

  void updateSettings(AdminSettings settings) {
    final repository = ref.read(adminRepositoryProvider);
    repository.updateSettings(settings);
    state = state.copyWith(settings: repository.settings);
    if (SupabaseService.isInitialized) {
      Future.microtask(() async {
        try {
          await SupabaseService.client.from('hotel_information').upsert({
            'id': 'main',
            'name': settings.hotelName,
            'tagline': 'Comfort, Culture, and Genuine Hospitality in Harar',
            'about': settings.address,
            'address': settings.address,
            'phone': settings.receptionPhone,
            'email': settings.email,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          });
        } catch (e) {
          state = state.copyWith(
            error: SupabaseErrorMapper.toUserMessage(e, fallback: 'Admin data sync failed. Please refresh.'),
          );
        }
      });
    }
  }
}

String _bookingStatusToDb(BookingStatus status) {
  switch (status) {
    case BookingStatus.confirmed:
      return 'confirmed';
    case BookingStatus.checkedIn:
      return 'checked_in';
    case BookingStatus.checkedOut:
      return 'checked_out';
    case BookingStatus.cancelled:
      return 'cancelled';
  }
}

String _roomStatusToDb(RoomUnitStatus status) {
  switch (status) {
    case RoomUnitStatus.available:
      return 'available';
    case RoomUnitStatus.occupied:
      return 'occupied';
    case RoomUnitStatus.reserved:
      return 'available'; // DB enum has no reserved; map to available.
    case RoomUnitStatus.cleaning:
      return 'cleaning';
    case RoomUnitStatus.maintenance:
      return 'maintenance';
  }
}

String _roleToDb(String role) {
  final lower = role.trim().toLowerCase();
  if (lower.contains('admin')) return 'admin';
  if (lower.contains('manager')) return 'manager';
  if (lower.contains('cashier')) return 'cashier';
  return 'guest';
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

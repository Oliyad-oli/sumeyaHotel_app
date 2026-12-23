import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/data/mock_data/rooms_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/admin_models.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/data/models/room_unit.dart';
import 'package:sumeya_hotel_app/data/repositories/services_repository.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

class AdminRepository {
  final List<RoomUnit> _rooms;
  final List<RoomCategory> _categories;
  final List<AdminCustomer> _customers;
  final List<AdminEmployee> _employees;
  final List<HotelService> _services;
  AdminSettings _settings;

  AdminRepository({List<HotelService>? services, List<RoomCategory>? categories})
      : _rooms = List.from(RoomsMockData.roomUnits),
        _categories = List.from(categories ?? RoomsMockData.categories),
        _customers = List.from(const [
          AdminCustomer(
            id: 'customer-1',
            name: 'Abebe Bikila',
            email: 'guest@sumeyahotel.et',
            phone: '+251 91 234 5678',
            nationality: 'Ethiopia',
            status: AdminCustomerStatus.active,
            bookings: 3,
          ),
          AdminCustomer(
            id: 'customer-2',
            name: 'Marcus Lindqvist',
            email: 'marcus.l@nordictravel.se',
            phone: '+46 70 312 4490',
            nationality: 'Sweden',
            status: AdminCustomerStatus.active,
            bookings: 1,
          ),
          AdminCustomer(
            id: 'customer-3',
            name: 'Dr. Hanna Mekonnen',
            email: 'hanna.mekonnen@example.org',
            phone: '+251 92 445 8810',
            nationality: 'Ethiopia',
            status: AdminCustomerStatus.inactive,
            bookings: 2,
          ),
        ]),
        _employees = List.from(const [
          AdminEmployee(
            id: 'employee-1',
            name: 'Sara Mohammed',
            email: 'cashier@sumeyahotel.et',
            department: 'Front Desk',
            role: 'Cashier',
            active: true,
          ),
          AdminEmployee(
            id: 'employee-2',
            name: 'Yonas Alemayehu',
            email: 'manager@sumeyahotel.et',
            department: 'Operations',
            role: 'Manager',
            active: true,
          ),
          AdminEmployee(
            id: 'employee-3',
            name: 'Bereket Tesfaye',
            email: 'bereket@sumeyahotel.et',
            department: 'Kitchen & Room Service',
            role: 'Service Staff',
            active: true,
          ),
        ]),
        _services = List.from(services ?? const []),
        _settings = const AdminSettings(
          hotelName: 'Sumeya Hotel',
          receptionPhone: '+251 91 103 8120',
          email: 'reservations@sumeyahotel.et',
          vatPercent: 15,
          serviceChargePercent: 10,
          address: 'Charleville Avenue, Silase Area, Harar, Ethiopia',
          checkInTime: '2:00 PM',
          checkOutTime: '11:00 AM',
          smokeFree: true,
          autoAssignRooms: true,
        );

  List<RoomUnit> get rooms => List.unmodifiable(_rooms);
  List<RoomCategory> get categories => List.unmodifiable(_categories);
  List<AdminCustomer> get customers => List.unmodifiable(_customers);
  List<AdminEmployee> get employees => List.unmodifiable(_employees);
  List<HotelService> get services => List.unmodifiable(_services);
  AdminSettings get settings => _settings;

  Future<void> fetchRemoteAll() async {
    if (!SupabaseService.isInitialized) return;
    final client = SupabaseService.client;

    final results = await Future.wait<dynamic>([
      client.from('room_categories').select('id, slug, name, description, base_rate_etb, max_occupancy, amenities, is_active').order('base_rate_etb', ascending: true),
      client.from('rooms').select('id, category_id, room_number, floor, status, is_active').order('room_number', ascending: true),
      client.from('profiles').select('id, full_name, email, phone, nationality, role, account_status').order('created_at', ascending: false).limit(300),
      client.from('services').select('id, name, description, category, price_etb, image_path, is_active').order('name', ascending: true),
      client.from('hotel_information').select('id, name, tagline, about, address, phone, email').eq('id', 'main').maybeSingle(),
      client.from('bookings').select('id, user_id').limit(1000),
    ]);

    final categoryRows = (results[0] as List).cast<Map<String, dynamic>>();
    final roomRows = (results[1] as List).cast<Map<String, dynamic>>();
    final profileRows = (results[2] as List).cast<Map<String, dynamic>>();
    final serviceRows = (results[3] as List).cast<Map<String, dynamic>>();
    final hotelRow = results[4] as Map<String, dynamic>?;
    final bookingRows = (results[5] as List).cast<Map<String, dynamic>>();

    final bookingCountByUser = <String, int>{};
    for (final b in bookingRows) {
      final uid = b['user_id'] as String?;
      if (uid == null) continue;
      bookingCountByUser[uid] = (bookingCountByUser[uid] ?? 0) + 1;
    }

    _categories
      ..clear()
      ..addAll(categoryRows.map(_categoryFromRow));

    _rooms
      ..clear()
      ..addAll(roomRows.map(_roomFromRow));

    _customers
      ..clear()
      ..addAll(profileRows.where((p) => (p['role'] as String?) == 'guest').map((p) => _customerFromRow(p, bookingCountByUser[p['id'] as String] ?? 0)));

    _employees
      ..clear()
      ..addAll(profileRows.where((p) => const ['admin', 'manager', 'cashier'].contains(p['role'] as String?)).map(_employeeFromRow));

    _services
      ..clear()
      ..addAll(serviceRows.map(_serviceFromRow));

    if (hotelRow != null) {
      _settings = _settings.copyWith(
        hotelName: (hotelRow['name'] as String?)?.trim().isNotEmpty == true ? (hotelRow['name'] as String).trim() : _settings.hotelName,
        receptionPhone: (hotelRow['phone'] as String?)?.trim().isNotEmpty == true ? (hotelRow['phone'] as String).trim() : _settings.receptionPhone,
        email: (hotelRow['email'] as String?)?.trim().isNotEmpty == true ? (hotelRow['email'] as String).trim() : _settings.email,
        address: (hotelRow['address'] as String?)?.trim().isNotEmpty == true ? (hotelRow['address'] as String).trim() : _settings.address,
      );
    }
  }

  static RoomCategory _categoryFromRow(Map<String, dynamic> row) {
    final slug = (row['slug'] as String?) ?? '';
    final amenities = ((row['amenities'] as List?) ?? const []).map((e) => e.toString()).toList();
    final asset = _roomAssetForSlug(slug);
    return RoomCategory(
      id: row['id'] as String,
      name: (row['name'] as String?) ?? 'Room Category',
      tagline: slug.isNotEmpty ? slug.toUpperCase() : 'Sumeya Suite',
      description: (row['description'] as String?) ?? '',
      baseRateEtb: (row['base_rate_etb'] as num?)?.toDouble() ?? 0,
      maxGuests: (row['max_occupancy'] as int?) ?? 2,
      sizeSqm: 32,
      bedConfig: 'King or Twin Bed',
      balconyIncluded: amenities.any((a) => a.toLowerCase().contains('balcony')),
      amenities: amenities,
      imageAsset: asset,
      galleryAssets: [asset, AppAssets.bathroom, AppAssets.roomSittingLounge],
      availableUnits: 0,
      featured: (row['is_active'] as bool?) ?? true,
    );
  }

  static RoomUnit _roomFromRow(Map<String, dynamic> row) {
    return RoomUnit(
      id: row['id'] as String,
      roomNumber: (row['room_number'] as String?) ?? '',
      floor: (row['floor'] as int?) ?? 1,
      categoryId: (row['category_id'] as String?) ?? '',
      status: _parseRoomStatus((row['status'] as String?) ?? 'available'),
      hasBalcony: false,
    );
  }

  static AdminCustomer _customerFromRow(Map<String, dynamic> row, int bookings) {
    final status = (row['account_status'] as String?) ?? 'active';
    return AdminCustomer(
      id: row['id'] as String,
      name: ((row['full_name'] as String?)?.trim().isNotEmpty == true)
          ? (row['full_name'] as String).trim()
          : ((row['email'] as String?) ?? 'Guest'),
      email: (row['email'] as String?) ?? '',
      phone: (row['phone'] as String?) ?? '',
      nationality: (row['nationality'] as String?) ?? '',
      status: status == 'active' ? AdminCustomerStatus.active : AdminCustomerStatus.inactive,
      bookings: bookings,
    );
  }

  static AdminEmployee _employeeFromRow(Map<String, dynamic> row) {
    final role = (row['role'] as String?) ?? 'cashier';
    final status = (row['account_status'] as String?) ?? 'active';
    return AdminEmployee(
      id: row['id'] as String,
      name: ((row['full_name'] as String?)?.trim().isNotEmpty == true)
          ? (row['full_name'] as String).trim()
          : ((row['email'] as String?) ?? 'Staff'),
      email: (row['email'] as String?) ?? '',
      department: switch (role) {
        'admin' => 'Administration',
        'manager' => 'Operations',
        'cashier' => 'Front Desk',
        _ => 'Hotel Operations',
      },
      role: switch (role) {
        'admin' => 'Admin',
        'manager' => 'Manager',
        'cashier' => 'Cashier',
        _ => role,
      },
      active: status == 'active',
    );
  }

  static HotelService _serviceFromRow(Map<String, dynamic> row) {
    final price = (row['price_etb'] as num?)?.toDouble() ?? 0;
    final path = (row['image_path'] as String?) ?? '';
    return HotelService(
      id: row['id'] as String,
      name: (row['name'] as String?) ?? 'Service',
      category: (row['category'] as String?) ?? 'Hospitality',
      description: (row['description'] as String?) ?? '',
      schedule: 'Daily',
      priceEtb: price,
      complimentary: price <= 0,
      featured: false,
      imageAsset: path.startsWith('assets/') ? path : AppAssets.reception,
      available: (row['is_active'] as bool?) ?? true,
      availabilityLabel: ((row['is_active'] as bool?) ?? true) ? 'Available' : 'Unavailable',
    );
  }

  static RoomUnitStatus _parseRoomStatus(String value) {
    switch (value.toLowerCase()) {
      case 'occupied':
        return RoomUnitStatus.occupied;
      case 'reserved':
        return RoomUnitStatus.reserved;
      case 'cleaning':
        return RoomUnitStatus.cleaning;
      case 'maintenance':
        return RoomUnitStatus.maintenance;
      default:
        return RoomUnitStatus.available;
    }
  }

  static String _roomAssetForSlug(String slug) {
    final s = slug.toLowerCase();
    if (s.contains('king') || s.contains('suite')) return AppAssets.kingSuite;
    if (s.contains('double') || s.contains('twin')) return AppAssets.doubleBeds;
    if (s.contains('single')) return AppAssets.singleRoomDesk;
    return AppAssets.kingBed;
  }

  // --- Local fallback mutations (demo mode / tests) ---
  void addRoom({required String roomNumber, required int floor, required String categoryId, required bool hasBalcony}) {
    if (_rooms.any((room) => room.roomNumber == roomNumber)) {
      throw StateError('Room number already exists.');
    }
    _rooms.add(RoomUnit(id: 'room-$roomNumber', roomNumber: roomNumber, floor: floor, categoryId: categoryId, status: RoomUnitStatus.available, hasBalcony: hasBalcony));
  }

  void updateRoomStatus(String roomId, RoomUnitStatus status) {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index == -1) return;
    final room = _rooms[index];
    _rooms[index] = RoomUnit(id: room.id, roomNumber: room.roomNumber, floor: room.floor, categoryId: room.categoryId, status: status, hasBalcony: room.hasBalcony, notes: room.notes);
  }

  void updateRoom({required String roomId, required String roomNumber, required int floor, required String categoryId, required bool hasBalcony}) {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index == -1) return;
    final room = _rooms[index];
    _rooms[index] = RoomUnit(id: room.id, roomNumber: roomNumber, floor: floor, categoryId: categoryId, status: room.status, hasBalcony: hasBalcony, notes: room.notes);
  }

  void deleteRoom(String roomId) {
    _rooms.removeWhere((room) => room.id == roomId);
  }

  void toggleService(String serviceId) {
    final index = _services.indexWhere((service) => service.id == serviceId);
    if (index == -1) return;
    final service = _services[index];
    _services[index] = HotelService(id: service.id, name: service.name, category: service.category, description: service.description, schedule: service.schedule, priceEtb: service.priceEtb, complimentary: service.complimentary, featured: service.featured, imageAsset: service.imageAsset, available: !service.available, availabilityLabel: service.available ? 'Unavailable' : 'Available');
  }

  void addService(HotelService service) {
    _services.add(service);
  }

  void updateService(HotelService service) {
    final index = _services.indexWhere((item) => item.id == service.id);
    if (index != -1) _services[index] = service;
  }

  void deleteService(String serviceId) {
    _services.removeWhere((service) => service.id == serviceId);
  }

  void updateCustomer({required String customerId, required String name, required String email, required String phone, required String nationality}) {
    final index = _customers.indexWhere((customer) => customer.id == customerId);
    if (index == -1) return;
    _customers[index] = _customers[index].copyWith(name: name, email: email, phone: phone, nationality: nationality);
  }

  void toggleCustomer(String customerId) {
    final index = _customers.indexWhere((customer) => customer.id == customerId);
    if (index == -1) return;
    final customer = _customers[index];
    _customers[index] = AdminCustomer(id: customer.id, name: customer.name, email: customer.email, phone: customer.phone, nationality: customer.nationality, status: customer.status == AdminCustomerStatus.active ? AdminCustomerStatus.inactive : AdminCustomerStatus.active, bookings: customer.bookings);
  }

  void addEmployee({required String name, required String email, required String department, required String role}) {
    if (_employees.any((employee) => employee.email == email)) {
      throw StateError('Employee email already exists.');
    }
    _employees.add(AdminEmployee(id: 'employee-${DateTime.now().microsecondsSinceEpoch}', name: name, email: email, department: department, role: role, active: true));
  }

  void toggleEmployee(String employeeId) {
    final index = _employees.indexWhere((employee) => employee.id == employeeId);
    if (index == -1) return;
    final employee = _employees[index];
    _employees[index] = AdminEmployee(id: employee.id, name: employee.name, email: employee.email, department: employee.department, role: employee.role, active: !employee.active);
  }

  void updateEmployee({required String employeeId, required String name, required String email, required String department, required String role}) {
    final index = _employees.indexWhere((employee) => employee.id == employeeId);
    if (index == -1) return;
    final employee = _employees[index];
    _employees[index] = AdminEmployee(id: employee.id, name: name, email: email, department: department, role: role, active: employee.active);
  }

  void deleteEmployee(String employeeId) {
    _employees.removeWhere((employee) => employee.id == employeeId);
  }

  void updateSettings(AdminSettings settings) {
    _settings = settings;
  }

  void replaceSettings(AdminSettings settings) {
    _settings = settings;
  }
}

/// Fallback photography used when admin-created services have no imagery.
const String defaultServiceImageAsset = AppAssets.restaurant;

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  // Read (not watch) so the repository is constructed exactly once and admin
  // mutations never trigger provider rebuild chains.
  final services = ref.read(servicesRepositoryProvider).services;
  return AdminRepository(services: services);
});

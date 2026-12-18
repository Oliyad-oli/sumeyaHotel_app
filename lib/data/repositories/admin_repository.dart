import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/data/mock_data/rooms_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/admin_models.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/models/room_unit.dart';
import 'package:sumeya_hotel_app/data/repositories/services_repository.dart';

class AdminRepository {
  final List<RoomUnit> _rooms;
  final List<AdminCustomer> _customers;
  final List<AdminEmployee> _employees;
  final List<HotelService> _services;
  AdminSettings _settings;

  AdminRepository({List<HotelService>? services})
    : _rooms = List.from(RoomsMockData.roomUnits),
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

  List<AdminCustomer> get customers => List.unmodifiable(_customers);

  List<AdminEmployee> get employees => List.unmodifiable(_employees);

  List<HotelService> get services => List.unmodifiable(_services);

  AdminSettings get settings => _settings;

  void addRoom({
    required String roomNumber,
    required int floor,
    required String categoryId,
    required bool hasBalcony,
  }) {
    if (_rooms.any((room) => room.roomNumber == roomNumber)) {
      throw StateError('Room number already exists.');
    }
    _rooms.add(
      RoomUnit(
        id: 'room-$roomNumber',
        roomNumber: roomNumber,
        floor: floor,
        categoryId: categoryId,
        status: RoomUnitStatus.available,
        hasBalcony: hasBalcony,
      ),
    );
  }

  void updateRoomStatus(String roomId, RoomUnitStatus status) {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index == -1) return;
    final room = _rooms[index];
    _rooms[index] = RoomUnit(
      id: room.id,
      roomNumber: room.roomNumber,
      floor: room.floor,
      categoryId: room.categoryId,
      status: status,
      hasBalcony: room.hasBalcony,
      notes: room.notes,
    );
  }

  void updateRoom({
    required String roomId,
    required String roomNumber,
    required int floor,
    required String categoryId,
    required bool hasBalcony,
  }) {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index == -1) return;
    final room = _rooms[index];
    _rooms[index] = RoomUnit(
      id: room.id,
      roomNumber: roomNumber,
      floor: floor,
      categoryId: categoryId,
      status: room.status,
      hasBalcony: hasBalcony,
      notes: room.notes,
    );
  }

  void deleteRoom(String roomId) {
    _rooms.removeWhere((room) => room.id == roomId);
  }

  void toggleService(String serviceId) {
    final index = _services.indexWhere((service) => service.id == serviceId);
    if (index == -1) return;
    final service = _services[index];
    _services[index] = HotelService(
      id: service.id,
      name: service.name,
      category: service.category,
      description: service.description,
      schedule: service.schedule,
      priceEtb: service.priceEtb,
      complimentary: service.complimentary,
      featured: service.featured,
      imageAsset: service.imageAsset,
      available: !service.available,
      availabilityLabel: service.available ? 'Unavailable' : 'Available',
    );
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

  void updateCustomer({
    required String customerId,
    required String name,
    required String email,
    required String phone,
    required String nationality,
  }) {
    final index = _customers.indexWhere(
      (customer) => customer.id == customerId,
    );
    if (index == -1) return;
    _customers[index] = _customers[index].copyWith(
      name: name,
      email: email,
      phone: phone,
      nationality: nationality,
    );
  }

  void toggleCustomer(String customerId) {
    final index = _customers.indexWhere(
      (customer) => customer.id == customerId,
    );
    if (index == -1) return;
    final customer = _customers[index];
    _customers[index] = AdminCustomer(
      id: customer.id,
      name: customer.name,
      email: customer.email,
      phone: customer.phone,
      nationality: customer.nationality,
      status: customer.status == AdminCustomerStatus.active
          ? AdminCustomerStatus.inactive
          : AdminCustomerStatus.active,
      bookings: customer.bookings,
    );
  }

  void addEmployee({
    required String name,
    required String email,
    required String department,
    required String role,
  }) {
    if (_employees.any((employee) => employee.email == email)) {
      throw StateError('Employee email already exists.');
    }
    _employees.add(
      AdminEmployee(
        id: 'employee-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        email: email,
        department: department,
        role: role,
        active: true,
      ),
    );
  }

  void toggleEmployee(String employeeId) {
    final index = _employees.indexWhere(
      (employee) => employee.id == employeeId,
    );
    if (index == -1) return;
    final employee = _employees[index];
    _employees[index] = AdminEmployee(
      id: employee.id,
      name: employee.name,
      email: employee.email,
      department: employee.department,
      role: employee.role,
      active: !employee.active,
    );
  }

  void updateEmployee({
    required String employeeId,
    required String name,
    required String email,
    required String department,
    required String role,
  }) {
    final index = _employees.indexWhere(
      (employee) => employee.id == employeeId,
    );
    if (index == -1) return;
    final employee = _employees[index];
    _employees[index] = AdminEmployee(
      id: employee.id,
      name: name,
      email: email,
      department: department,
      role: role,
      active: employee.active,
    );
  }

  void deleteEmployee(String employeeId) {
    _employees.removeWhere((employee) => employee.id == employeeId);
  }

  void updateSettings(AdminSettings settings) {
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

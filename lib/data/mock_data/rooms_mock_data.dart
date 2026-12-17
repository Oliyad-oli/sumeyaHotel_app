import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/data/models/room_unit.dart';

/// Complete room categories and individual room unit inventory sourced
/// from the Sumeya Hotel website.
class RoomsMockData {
  RoomsMockData._();

  static const List<RoomUnit> roomUnits = [
    RoomUnit(
      id: 'room-101',
      roomNumber: '101',
      floor: 1,
      categoryId: 'standard-single',
      status: RoomUnitStatus.available,
      hasBalcony: false,
    ),
    RoomUnit(
      id: 'room-102',
      roomNumber: '102',
      floor: 1,
      categoryId: 'standard-single',
      status: RoomUnitStatus.occupied,
      hasBalcony: false,
    ),
    RoomUnit(
      id: 'room-103',
      roomNumber: '103',
      floor: 1,
      categoryId: 'standard-single',
      status: RoomUnitStatus.cleaning,
      hasBalcony: false,
      notes: 'Awaiting linen turn-down',
    ),
    RoomUnit(
      id: 'room-104',
      roomNumber: '104',
      floor: 1,
      categoryId: 'standard-single',
      status: RoomUnitStatus.available,
      hasBalcony: true,
    ),
    RoomUnit(
      id: 'room-201',
      roomNumber: '201',
      floor: 2,
      categoryId: 'double-twin',
      status: RoomUnitStatus.occupied,
      hasBalcony: true,
    ),
    RoomUnit(
      id: 'room-202',
      roomNumber: '202',
      floor: 2,
      categoryId: 'double-twin',
      status: RoomUnitStatus.reserved,
      hasBalcony: true,
    ),
    RoomUnit(
      id: 'room-203',
      roomNumber: '203',
      floor: 2,
      categoryId: 'double-twin',
      status: RoomUnitStatus.available,
      hasBalcony: false,
    ),
    RoomUnit(
      id: 'room-204',
      roomNumber: '204',
      floor: 2,
      categoryId: 'double-twin',
      status: RoomUnitStatus.maintenance,
      hasBalcony: true,
      notes: 'AC filter servicing',
    ),
    RoomUnit(
      id: 'room-301',
      roomNumber: '301',
      floor: 3,
      categoryId: 'king-executive',
      status: RoomUnitStatus.occupied,
      hasBalcony: true,
    ),
    RoomUnit(
      id: 'room-302',
      roomNumber: '302',
      floor: 3,
      categoryId: 'king-executive',
      status: RoomUnitStatus.available,
      hasBalcony: true,
    ),
    RoomUnit(
      id: 'room-303',
      roomNumber: '303',
      floor: 3,
      categoryId: 'king-executive',
      status: RoomUnitStatus.reserved,
      hasBalcony: true,
    ),
    RoomUnit(
      id: 'room-304',
      roomNumber: '304',
      floor: 3,
      categoryId: 'king-executive',
      status: RoomUnitStatus.available,
      hasBalcony: true,
    ),
  ];

  static final List<RoomCategory> categories = [
    RoomCategory(
      id: 'standard-single',
      name: 'Standard Single Room',
      tagline:
          'Quiet courtyard retreat for solo travelers and visiting professionals',
      description:
          'Designed for comfort after exploring Harar or attending business in the Silase commercial district. Features crisp cotton bedding, a solid timber writing desk with rolling chair, flat-screen TV, wardrobe, private bathroom, and high-speed Wi-Fi.',
      baseRateEtb: 3200,
      maxGuests: 1,
      sizeSqm: 22,
      bedConfig: '1 Queen Bed',
      balconyIncluded: false,
      amenities: const [
        'Private Bathroom',
        'Complimentary Breakfast',
        'High-Speed Wi-Fi',
        'Smart Flat-Screen TV',
        'Writing Desk & Wardrobe',
        'Daily Housekeeping',
      ],
      imageAsset: AppAssets.singleRoomDesk,
      galleryAssets: const [
        AppAssets.singleRoomDesk,
        AppAssets.roomWindowCorner,
        AppAssets.bathroom,
      ],
      availableUnits: _countAvailable('standard-single'),
    ),
    RoomCategory(
      id: 'double-twin',
      name: 'Double / Twin Room',
      tagline:
          'Spacious twin or double accommodation with cozy lounge seating',
      description:
          'Ideal for companions, families, and cultural tour guests visiting Harar Jugol. Generous floor space with padded headboards, warm patterned rugs, window table seating, private bathroom, and select rooms featuring private balconies.',
      baseRateEtb: 4500,
      maxGuests: 2,
      sizeSqm: 30,
      bedConfig: '2 Twin Beds or 1 Double Bed',
      balconyIncluded: true,
      amenities: const [
        'Private Balcony (Select Rooms)',
        'Private Bathroom',
        'Complimentary Breakfast',
        'High-Speed Wi-Fi',
        'Window Seating Area',
        'Room Service Available',
      ],
      imageAsset: AppAssets.doubleBeds,
      galleryAssets: const [
        AppAssets.doubleBeds,
        AppAssets.doubleSeating,
        AppAssets.bathroom,
      ],
      availableUnits: _countAvailable('double-twin'),
    ),
    RoomCategory(
      id: 'king-executive',
      name: 'King / Executive Suite',
      tagline:
          'Top-floor panoramic suite with executive writing desk and sitting lounge',
      description:
          'Our flagship guest sanctuary featuring a plush king-size bed, dedicated ergonomic executive workspace, sunlit seating alcove, enclosed multi-jet shower bathroom, and private balcony views across Silase.',
      baseRateEtb: 6800,
      maxGuests: 3,
      sizeSqm: 44,
      bedConfig: '1 King Bed + Lounge Seating',
      balconyIncluded: true,
      amenities: const [
        'Private Guest Balcony',
        'Executive Writing Desk',
        'Enclosed Multi-Jet Shower',
        'Complimentary Breakfast',
        'Priority Airport Transfer',
        'Room Service Available',
      ],
      imageAsset: AppAssets.kingBed,
      galleryAssets: const [
        AppAssets.kingBed,
        AppAssets.kingSuite,
        AppAssets.roomSittingLounge,
        AppAssets.steamShower,
      ],
      availableUnits: _countAvailable('king-executive'),
    ),
  ];

  static int _countAvailable(String categoryId) {
    return roomUnits
        .where(
          (unit) =>
              unit.categoryId == categoryId &&
              unit.status == RoomUnitStatus.available,
        )
        .length;
  }
}

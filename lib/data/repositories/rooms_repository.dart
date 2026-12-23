import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/data/mock_data/rooms_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/data/models/room_unit.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

/// Repository contract for Room Categories and Room Units, backed by Supabase when initialized.
abstract class RoomsRepository {
  List<RoomCategory> getRoomCategories();
  List<RoomUnit> getRoomUnits();
  RoomCategory? getCategoryById(String categoryId);
  List<RoomUnit> getUnitsForCategory(String categoryId);

  Future<({List<RoomCategory> categories, List<RoomUnit> units})?>
      fetchRemoteRooms() async => null;
}

class LocalRoomsRepository implements RoomsRepository {
  const LocalRoomsRepository();

  @override
  List<RoomCategory> getRoomCategories() => RoomsMockData.categories;

  @override
  List<RoomUnit> getRoomUnits() => RoomsMockData.roomUnits;

  @override
  RoomCategory? getCategoryById(String categoryId) {
    for (final category in RoomsMockData.categories) {
      if (category.id == categoryId) return category;
    }
    return null;
  }

  @override
  List<RoomUnit> getUnitsForCategory(String categoryId) {
    return RoomsMockData.roomUnits
        .where((unit) => unit.categoryId == categoryId)
        .toList();
  }

  @override
  Future<({List<RoomCategory> categories, List<RoomUnit> units})?>
      fetchRemoteRooms() async {
    if (!SupabaseService.isInitialized) return null;
    final client = SupabaseService.client;

    final catRows = await client
        .from('room_categories')
        .select('id, slug, name, description, base_rate_etb, max_occupancy, amenities, is_active')
        .eq('is_active', true)
        .order('base_rate_etb', ascending: true);

    final roomRows = await client
        .from('rooms')
        .select('id, category_id, room_number, floor, status, is_active')
        .eq('is_active', true)
        .order('room_number', ascending: true);

    final units = (roomRows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      return RoomUnit(
        id: row['id'] as String,
        roomNumber: (row['room_number'] as String?) ?? '',
        floor: (row['floor'] as int?) ?? 1,
        categoryId: (row['category_id'] as String?) ?? '',
        status: _parseRoomStatus((row['status'] as String?) ?? 'available'),
        hasBalcony: false,
      );
    }).toList();

    final categories = (catRows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      final id = row['id'] as String;
      final slug = (row['slug'] as String?) ?? '';
      final amenities = ((row['amenities'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList();
      final availableUnits = units
          .where((u) => u.categoryId == id && u.status == RoomUnitStatus.available)
          .length;
      final asset = _fallbackAsset(slug);
      return RoomCategory(
        id: id,
        name: (row['name'] as String?) ?? 'Hotel Room',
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
        availableUnits: availableUnits,
      );
    }).toList();

    return (categories: categories, units: units);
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

  static String _fallbackAsset(String slug) {
    final s = slug.toLowerCase();
    if (s.contains('king') || s.contains('suite')) return AppAssets.kingSuite;
    if (s.contains('double') || s.contains('twin')) return AppAssets.doubleBeds;
    if (s.contains('single')) return AppAssets.singleRoomDesk;
    return AppAssets.kingBed;
  }
}

final roomsRepositoryProvider = Provider<RoomsRepository>((ref) {
  return const LocalRoomsRepository();
});

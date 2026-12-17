import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/mock_data/rooms_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/data/models/room_unit.dart';

/// Repository contract for Room Categories and Room Units, ready for Dio REST backing.
abstract class RoomsRepository {
  List<RoomCategory> getRoomCategories();
  List<RoomUnit> getRoomUnits();
  RoomCategory? getCategoryById(String categoryId);
  List<RoomUnit> getUnitsForCategory(String categoryId);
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
}

final roomsRepositoryProvider = Provider<RoomsRepository>((ref) {
  return const LocalRoomsRepository();
});

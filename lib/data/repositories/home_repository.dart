import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/mock_data/home_mock_data.dart';
import 'package:sumeya_hotel_app/data/mock_data/rooms_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/hotel_info.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/models/menu_item.dart';
import 'package:sumeya_hotel_app/data/models/promotional_offer.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';

/// Repository contract for Home Page data, designed to swap cleanly to Dio REST calls.
abstract class HomeRepository {
  HotelInfo getHotelInfo();
  List<RoomCategory> getFeaturedRooms();
  List<HotelService> getPopularServices();
  List<PromotionalOffer> getSpecialOffers();
  List<MenuItem> getRestaurantPreview();
}

class LocalHomeRepository implements HomeRepository {
  const LocalHomeRepository();

  @override
  HotelInfo getHotelInfo() => HomeMockData.hotelInfo;

  @override
  List<RoomCategory> getFeaturedRooms() => RoomsMockData.categories;

  @override
  List<HotelService> getPopularServices() => HomeMockData.popularServices;

  @override
  List<PromotionalOffer> getSpecialOffers() => HomeMockData.specialOffers();

  @override
  List<MenuItem> getRestaurantPreview() => HomeMockData.restaurantPreviewItems;
}

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return const LocalHomeRepository();
});

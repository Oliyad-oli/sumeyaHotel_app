import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/data/mock_data/home_mock_data.dart';
import 'package:sumeya_hotel_app/data/mock_data/rooms_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/hotel_info.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/models/menu_item.dart';
import 'package:sumeya_hotel_app/data/models/promotional_offer.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

/// Repository contract for Home Page data, backed by Supabase when initialized.
abstract class HomeRepository {
  HotelInfo getHotelInfo();
  List<RoomCategory> getFeaturedRooms();
  List<HotelService> getPopularServices();
  List<PromotionalOffer> getSpecialOffers();
  List<MenuItem> getRestaurantPreview();

  Future<HotelInfo?> fetchRemoteHotelInfo() async => null;
  Future<List<RoomCategory>> fetchRemoteFeaturedRooms() async => const [];
  Future<List<HotelService>> fetchRemotePopularServices() async => const [];
  Future<List<MenuItem>> fetchRemoteRestaurantPreview() async => const [];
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

  @override
  Future<HotelInfo?> fetchRemoteHotelInfo() async {
    if (!SupabaseService.isInitialized) return null;
    final row = await SupabaseService.client
        .from('hotel_information')
        .select('name, tagline, about, address, phone, email')
        .eq('id', 'main')
        .maybeSingle();
    if (row == null) return null;
    final fallback = HomeMockData.hotelInfo;
    return HotelInfo(
      name: (row['name'] as String?)?.trim().isNotEmpty == true
          ? (row['name'] as String).trim()
          : fallback.name,
      locationBanner: fallback.locationBanner,
      heroTitle: (row['tagline'] as String?)?.trim().isNotEmpty == true
          ? (row['tagline'] as String).trim()
          : fallback.heroTitle,
      heroSubtitle: fallback.heroSubtitle,
      aboutEyebrow: fallback.aboutEyebrow,
      aboutHeading: fallback.aboutHeading,
      aboutSummary: (row['about'] as String?)?.trim().isNotEmpty == true
          ? (row['about'] as String).trim()
          : fallback.aboutSummary,
      aboutHighlights: fallback.aboutHighlights,
      address: (row['address'] as String?)?.trim().isNotEmpty == true
          ? (row['address'] as String).trim()
          : fallback.address,
      receptionPhone: (row['phone'] as String?)?.trim().isNotEmpty == true
          ? (row['phone'] as String).trim()
          : fallback.receptionPhone,
      toursPhone: fallback.toursPhone,
      email: (row['email'] as String?)?.trim().isNotEmpty == true
          ? (row['email'] as String).trim()
          : fallback.email,
      checkInTime: fallback.checkInTime,
      checkOutTime: fallback.checkOutTime,
      smokeFreePolicy: fallback.smokeFreePolicy,
    );
  }

  @override
  Future<List<RoomCategory>> fetchRemoteFeaturedRooms() async {
    if (!SupabaseService.isInitialized) return const [];
    final rows = await SupabaseService.client
        .from('room_categories')
        .select('id, slug, name, description, base_rate_etb, max_occupancy, amenities, is_active, rooms(status, is_active)')
        .eq('is_active', true)
        .order('base_rate_etb', ascending: true)
        .limit(10);

    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      final rooms = (row['rooms'] as List?) ?? const [];
      final availableUnits = rooms.where((r) {
        final unit = r as Map<String, dynamic>;
        return (unit['is_active'] as bool? ?? true) && unit['status'] == 'available';
      }).length;
      final amenities = ((row['amenities'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList();
      final slug = (row['slug'] as String?) ?? '';
      return RoomCategory(
        id: row['id'] as String,
        name: (row['name'] as String?) ?? 'Hotel Room',
        tagline: slug.isNotEmpty ? slug.toUpperCase() : 'Sumeya Suite',
        description: (row['description'] as String?) ?? '',
        baseRateEtb: (row['base_rate_etb'] as num?)?.toDouble() ?? 0,
        maxGuests: (row['max_occupancy'] as int?) ?? 2,
        sizeSqm: 32,
        bedConfig: 'King or Twin Bed',
        balconyIncluded: amenities.any((a) => a.toLowerCase().contains('balcony')),
        amenities: amenities,
        imageAsset: _roomFallbackAsset(slug),
        availableUnits: availableUnits,
      );
    }).toList();
  }

  @override
  Future<List<HotelService>> fetchRemotePopularServices() async {
    if (!SupabaseService.isInitialized) return const [];
    final rows = await SupabaseService.client
        .from('services')
        .select('id, name, description, category, price_etb, image_path, is_active')
        .eq('is_active', true)
        .order('name', ascending: true)
        .limit(6);

    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      final price = (row['price_etb'] as num?)?.toDouble() ?? 0;
      return HotelService(
        id: row['id'] as String,
        name: (row['name'] as String?) ?? 'Hotel Service',
        category: (row['category'] as String?) ?? 'Hospitality',
        description: (row['description'] as String?) ?? '',
        schedule: 'Daily',
        priceEtb: price,
        complimentary: price <= 0,
        featured: true,
        imageAsset: _serviceAsset((row['image_path'] as String?) ?? ''),
        available: (row['is_active'] as bool?) ?? true,
      );
    }).toList();
  }

  @override
  Future<List<MenuItem>> fetchRemoteRestaurantPreview() async {
    if (!SupabaseService.isInitialized) return const [];
    final rows = await SupabaseService.client
        .from('menu_items')
        .select('id, name, description, price_etb, image_path, is_available, menu_categories(name)')
        .eq('is_available', true)
        .order('name', ascending: true)
        .limit(6);

    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      final cat = row['menu_categories'] as Map<String, dynamic>?;
      return MenuItem(
        id: row['id'] as String,
        name: (row['name'] as String?) ?? 'Menu Item',
        category: (cat?['name'] as String?) ?? 'Dining',
        description: (row['description'] as String?) ?? '',
        priceEtb: (row['price_etb'] as num?)?.toDouble() ?? 0,
        imageAsset: _menuAsset((row['image_path'] as String?) ?? ''),
        available: (row['is_available'] as bool?) ?? true,
      );
    }).toList();
  }

  static String _roomFallbackAsset(String slug) {
    final s = slug.toLowerCase();
    if (s.contains('king') || s.contains('suite')) return AppAssets.kingSuite;
    if (s.contains('double') || s.contains('twin')) return AppAssets.doubleBeds;
    if (s.contains('single')) return AppAssets.singleRoomDesk;
    return AppAssets.kingBed;
  }

  static String _serviceAsset(String path) =>
      path.startsWith('assets/') ? path : AppAssets.reception;

  static String _menuAsset(String path) =>
      path.startsWith('assets/') ? path : AppAssets.restaurant;
}

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return const LocalHomeRepository();
});

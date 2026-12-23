import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/hotel_info.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/models/menu_item.dart';
import 'package:sumeya_hotel_app/data/models/promotional_offer.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/data/repositories/home_repository.dart';

class HomeState {
  final HotelInfo hotelInfo;
  final List<RoomCategory> featuredRooms;
  final List<HotelService> popularServices;
  final List<PromotionalOffer> specialOffers;
  final List<MenuItem> restaurantPreview;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int guests;
  final int roomsCount;
  final int selectedNavIndex;
  final String? appliedPromoCode;

  const HomeState({
    required this.hotelInfo,
    required this.featuredRooms,
    required this.popularServices,
    required this.specialOffers,
    required this.restaurantPreview,
    required this.checkInDate,
    required this.checkOutDate,
    required this.guests,
    required this.roomsCount,
    required this.selectedNavIndex,
    this.appliedPromoCode,
  });

  int get nights {
    final diff = checkOutDate.difference(checkInDate).inDays;
    return diff < 1 ? 1 : diff;
  }

  /// Returns room categories that can accommodate the selected guests & rooms count.
  List<RoomCategory> get availableMatchingRooms {
    return featuredRooms.where((room) {
      final totalCapacity = room.maxGuests * roomsCount;
      return room.availableUnits >= roomsCount && totalCapacity >= guests;
    }).toList();
  }

  HomeState copyWith({
    HotelInfo? hotelInfo,
    List<RoomCategory>? featuredRooms,
    List<HotelService>? popularServices,
    List<PromotionalOffer>? specialOffers,
    List<MenuItem>? restaurantPreview,
    DateTime? checkInDate,
    DateTime? checkOutDate,
    int? guests,
    int? roomsCount,
    int? selectedNavIndex,
    String? appliedPromoCode,
  }) {
    return HomeState(
      hotelInfo: hotelInfo ?? this.hotelInfo,
      featuredRooms: featuredRooms ?? this.featuredRooms,
      popularServices: popularServices ?? this.popularServices,
      specialOffers: specialOffers ?? this.specialOffers,
      restaurantPreview: restaurantPreview ?? this.restaurantPreview,
      checkInDate: checkInDate ?? this.checkInDate,
      checkOutDate: checkOutDate ?? this.checkOutDate,
      guests: guests ?? this.guests,
      roomsCount: roomsCount ?? this.roomsCount,
      selectedNavIndex: selectedNavIndex ?? this.selectedNavIndex,
      appliedPromoCode: appliedPromoCode ?? this.appliedPromoCode,
    );
  }
}

class HomeNotifier extends Notifier<HomeState> {
  bool _remoteLoaded = false;

  @override
  HomeState build() {
    final repository = ref.watch(homeRepositoryProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    Future.microtask(loadRemoteData);

    return HomeState(
      hotelInfo: repository.getHotelInfo(),
      featuredRooms: repository.getFeaturedRooms(),
      popularServices: repository.getPopularServices(),
      specialOffers: repository.getSpecialOffers(),
      restaurantPreview: repository.getRestaurantPreview(),
      checkInDate: today.add(const Duration(days: 1)),
      checkOutDate: today.add(const Duration(days: 3)),
      guests: 2,
      roomsCount: 1,
      selectedNavIndex: 0,
    );
  }

  Future<void> loadRemoteData({bool force = false}) async {
    if (_remoteLoaded && !force) return;
    _remoteLoaded = true;
    final repository = ref.read(homeRepositoryProvider);
    try {
      final results = await Future.wait([
        repository.fetchRemoteHotelInfo(),
        repository.fetchRemoteFeaturedRooms(),
        repository.fetchRemotePopularServices(),
        repository.fetchRemoteRestaurantPreview(),
      ]);
      final info = results[0] as HotelInfo?;
      final rooms = results[1] as List<RoomCategory>;
      final services = results[2] as List<HotelService>;
      final menu = results[3] as List<MenuItem>;
      state = state.copyWith(
        hotelInfo: info,
        featuredRooms: rooms.isNotEmpty ? rooms : null,
        popularServices: services.isNotEmpty ? services : null,
        restaurantPreview: menu.isNotEmpty ? menu : null,
      );
    } catch (_) {
      // Keep local fallback content if remote catalog is unreachable.
    }
  }

  void setCheckIn(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final updatedCheckOut = state.checkOutDate.isAfter(normalized)
        ? state.checkOutDate
        : normalized.add(const Duration(days: 1));
    state = state.copyWith(
      checkInDate: normalized,
      checkOutDate: updatedCheckOut,
    );
  }

  void setCheckOut(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (!normalized.isAfter(state.checkInDate)) {
      state = state.copyWith(
        checkOutDate: state.checkInDate.add(const Duration(days: 1)),
      );
      return;
    }
    state = state.copyWith(checkOutDate: normalized);
  }

  void incrementGuests() {
    if (state.guests >= 8) return;
    state = state.copyWith(guests: state.guests + 1);
  }

  void decrementGuests() {
    if (state.guests <= 1) return;
    state = state.copyWith(guests: state.guests - 1);
  }

  void incrementRooms() {
    if (state.roomsCount >= 4) return;
    state = state.copyWith(roomsCount: state.roomsCount + 1);
  }

  void decrementRooms() {
    if (state.roomsCount <= 1) return;
    state = state.copyWith(roomsCount: state.roomsCount - 1);
  }

  void setNavIndex(int index) {
    state = state.copyWith(selectedNavIndex: index);
  }

  void applyPromoCode(String code) {
    state = state.copyWith(appliedPromoCode: code);
  }
}

final homeProvider = NotifierProvider<HomeNotifier, HomeState>(
  HomeNotifier.new,
);

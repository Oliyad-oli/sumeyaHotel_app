import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/data/models/room_unit.dart';
import 'package:sumeya_hotel_app/data/repositories/rooms_repository.dart';

enum RoomsGuestFilter {
  all,
  solo,
  doublePlus,
  suiteThree;

  String get label {
    switch (this) {
      case RoomsGuestFilter.all:
        return 'All Rooms';
      case RoomsGuestFilter.solo:
        return '1+ Guest';
      case RoomsGuestFilter.doublePlus:
        return '2+ Guests';
      case RoomsGuestFilter.suiteThree:
        return '3 Guests';
    }
  }
}

enum RoomsSortOption {
  recommended,
  priceLowToHigh,
  priceHighToLow;

  String get label {
    switch (this) {
      case RoomsSortOption.recommended:
        return 'Recommended';
      case RoomsSortOption.priceLowToHigh:
        return 'Price: Low to High';
      case RoomsSortOption.priceHighToLow:
        return 'Price: High to Low';
    }
  }
}

class RoomsState {
  final List<RoomCategory> allCategories;
  final List<RoomUnit> allUnits;
  final String searchQuery;
  final RoomsGuestFilter guestFilter;
  final bool balconyOnly;
  final bool availableOnly;
  final RoomsSortOption sortOption;
  final bool isRemoteCatalog;

  const RoomsState({
    required this.allCategories,
    required this.allUnits,
    this.searchQuery = '',
    this.guestFilter = RoomsGuestFilter.all,
    this.balconyOnly = false,
    this.availableOnly = false,
    this.sortOption = RoomsSortOption.recommended,
    this.isRemoteCatalog = false,
  });

  List<RoomUnit> unitsForCategory(String categoryId) {
    return allUnits.where((unit) => unit.categoryId == categoryId).toList();
  }

  int availableCountFor(String categoryId) {
    return allUnits
        .where(
          (unit) =>
              unit.categoryId == categoryId &&
              unit.status == RoomUnitStatus.available,
        )
        .length;
  }

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      guestFilter != RoomsGuestFilter.all ||
      balconyOnly ||
      availableOnly ||
      sortOption != RoomsSortOption.recommended;

  List<RoomCategory> get filteredCategories {
    final query = searchQuery.trim().toLowerCase();

    final filtered = allCategories.where((cat) {
      if (query.isNotEmpty) {
        final searchable = [
          cat.name,
          cat.tagline,
          cat.description,
          cat.bedConfig,
          ...cat.amenities,
        ].join(' ').toLowerCase();
        if (!searchable.contains(query)) return false;
      }

      switch (guestFilter) {
        case RoomsGuestFilter.all:
          break;
        case RoomsGuestFilter.solo:
          if (cat.maxGuests < 1) return false;
        case RoomsGuestFilter.doublePlus:
          if (cat.maxGuests < 2) return false;
        case RoomsGuestFilter.suiteThree:
          if (cat.maxGuests < 3) return false;
      }

      if (balconyOnly && !cat.balconyIncluded) return false;
      if (availableOnly && availableCountFor(cat.id) == 0) return false;

      return true;
    }).toList();

    switch (sortOption) {
      case RoomsSortOption.recommended:
        break;
      case RoomsSortOption.priceLowToHigh:
        filtered.sort((a, b) => a.baseRateEtb.compareTo(b.baseRateEtb));
      case RoomsSortOption.priceHighToLow:
        filtered.sort((a, b) => b.baseRateEtb.compareTo(a.baseRateEtb));
    }

    return filtered;
  }

  RoomsState copyWith({
    List<RoomCategory>? allCategories,
    List<RoomUnit>? allUnits,
    String? searchQuery,
    RoomsGuestFilter? guestFilter,
    bool? balconyOnly,
    bool? availableOnly,
    RoomsSortOption? sortOption,
    bool? isRemoteCatalog,
  }) {
    return RoomsState(
      allCategories: allCategories ?? this.allCategories,
      allUnits: allUnits ?? this.allUnits,
      searchQuery: searchQuery ?? this.searchQuery,
      guestFilter: guestFilter ?? this.guestFilter,
      balconyOnly: balconyOnly ?? this.balconyOnly,
      availableOnly: availableOnly ?? this.availableOnly,
      sortOption: sortOption ?? this.sortOption,
      isRemoteCatalog: isRemoteCatalog ?? this.isRemoteCatalog,
    );
  }
}

class RoomsNotifier extends Notifier<RoomsState> {
  bool _remoteLoaded = false;

  @override
  RoomsState build() {
    final repository = ref.watch(roomsRepositoryProvider);
    Future.microtask(loadRemoteRooms);
    return RoomsState(
      allCategories: repository.getRoomCategories(),
      allUnits: repository.getRoomUnits(),
    );
  }

  Future<void> loadRemoteRooms({bool force = false}) async {
    if (_remoteLoaded && !force) return;
    try {
      final remote = await ref.read(roomsRepositoryProvider).fetchRemoteRooms();
      if (remote != null && remote.categories.isNotEmpty) {
        _remoteLoaded = true;
        state = state.copyWith(
          allCategories: remote.categories,
          allUnits: remote.units,
          isRemoteCatalog: true,
        );
      } else if (remote != null) {
        // Remote responded but catalog is empty (e.g. rooms not seeded yet).
        // Keep local fallback for browsing, but do NOT mark as remote-loaded so we retry.
        state = state.copyWith(isRemoteCatalog: false);
      }
    } catch (_) {
      // Keep local fallback catalog if remote fetch fails; allow retry.
      state = state.copyWith(isRemoteCatalog: false);
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setGuestFilter(RoomsGuestFilter filter) {
    state = state.copyWith(guestFilter: filter);
  }

  void toggleBalconyOnly() {
    state = state.copyWith(balconyOnly: !state.balconyOnly);
  }

  void toggleAvailableOnly() {
    state = state.copyWith(availableOnly: !state.availableOnly);
  }

  void setSortOption(RoomsSortOption option) {
    state = state.copyWith(sortOption: option);
  }

  void resetFilters() {
    state = state.copyWith(
      searchQuery: '',
      guestFilter: RoomsGuestFilter.all,
      balconyOnly: false,
      availableOnly: false,
      sortOption: RoomsSortOption.recommended,
    );
  }
}

final roomsProvider = NotifierProvider<RoomsNotifier, RoomsState>(
  RoomsNotifier.new,
);

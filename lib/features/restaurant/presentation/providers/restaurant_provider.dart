import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/menu_item.dart';
import 'package:sumeya_hotel_app/data/models/restaurant_order.dart';
import 'package:sumeya_hotel_app/data/repositories/restaurant_repository.dart';
import 'package:sumeya_hotel_app/data/services/supabase_error_mapper.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

class RestaurantState {
  final List<MenuItem> menu;
  final List<RestaurantOrder> orders;
  final Map<String, int> quantities;
  final String category;
  final String? error;

  const RestaurantState({
    required this.menu,
    required this.orders,
    required this.quantities,
    this.category = 'All',
    this.error,
  });

  List<MenuItem> get filteredMenu {
    if (category == 'All') return menu;
    return menu.where((item) => item.category == category).toList();
  }

  double get orderTotal {
    return menu.fold<double>(0, (sum, item) {
      return sum + item.priceEtb * (quantities[item.id] ?? 0);
    });
  }

  int get selectedItemCount {
    return quantities.values.fold(0, (sum, quantity) => sum + quantity);
  }

  RestaurantState copyWith({
    List<MenuItem>? menu,
    List<RestaurantOrder>? orders,
    Map<String, int>? quantities,
    String? category,
    String? error,
    bool clearError = false,
  }) {
    return RestaurantState(
      menu: menu ?? this.menu,
      orders: orders ?? this.orders,
      quantities: quantities ?? this.quantities,
      category: category ?? this.category,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class RestaurantNotifier extends Notifier<RestaurantState> {
  bool _remoteLoaded = false;

  @override
  RestaurantState build() {
    final repository = ref.watch(restaurantRepositoryProvider);
    if (SupabaseService.isInitialized) {
      Future.microtask(loadRemoteData);
    }
    return RestaurantState(
      menu: repository.menu,
      orders: repository.orders,
      quantities: const {},
    );
  }

  Future<void> loadRemoteData({bool force = false}) async {
    if (!SupabaseService.isInitialized || (_remoteLoaded && !force)) return;
    _remoteLoaded = true;
    final repository = ref.read(restaurantRepositoryProvider);
    try {
      final remoteMenu = await repository.fetchRemoteMenu();
      final remoteOrders = await repository.fetchRemoteOrders();
      state = state.copyWith(
        menu: remoteMenu.isNotEmpty ? remoteMenu : null,
        orders: remoteOrders,
        clearError: true,
      );
    } catch (_) {
      // Keep local menu if remote fetch fails.
    }
  }

  void setCategory(String category) {
    state = state.copyWith(category: category);
  }

  void adjustQuantity(String itemId, int delta) {
    final next = (state.quantities[itemId] ?? 0) + delta;
    final quantities = Map<String, int>.from(state.quantities);
    if (next <= 0) {
      quantities.remove(itemId);
    } else {
      quantities[itemId] = next;
    }
    state = state.copyWith(quantities: quantities);
  }

  Future<RestaurantOrder?> submitOrderAsync(RestaurantOrderDraft draft) async {
    final repository = ref.read(restaurantRepositoryProvider);
    if (SupabaseService.isInitialized) {
      if (SupabaseService.client.auth.currentUser == null) {
        state = state.copyWith(error: 'Please sign in to place an order.');
        return null;
      }
      try {
        final order = await repository.createOrderRemote(draft);
        state = state.copyWith(
          orders: repository.orders,
          quantities: const {},
          clearError: true,
        );
        return order;
      } catch (e) {
        state = state.copyWith(
          error: SupabaseErrorMapper.toUserMessage(
            e,
            fallback: 'Unable to submit your order right now.',
          ),
        );
        return null;
      }
    }
    return submitOrder(draft);
  }

  RestaurantOrder? submitOrder(RestaurantOrderDraft draft) {
    final repository = ref.read(restaurantRepositoryProvider);
    try {
      final order = repository.createOrder(draft);
      state = state.copyWith(orders: repository.orders, quantities: const {});
      return order;
    } on StateError {
      return null;
    }
  }
}

final restaurantProvider =
    NotifierProvider<RestaurantNotifier, RestaurantState>(
      RestaurantNotifier.new,
    );

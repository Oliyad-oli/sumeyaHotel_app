import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/menu_item.dart';
import 'package:sumeya_hotel_app/data/models/restaurant_order.dart';
import 'package:sumeya_hotel_app/data/repositories/restaurant_repository.dart';

class RestaurantState {
  final List<MenuItem> menu;
  final List<RestaurantOrder> orders;
  final Map<String, int> quantities;
  final String category;

  const RestaurantState({
    required this.menu,
    required this.orders,
    required this.quantities,
    this.category = 'All',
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
  }) {
    return RestaurantState(
      menu: menu ?? this.menu,
      orders: orders ?? this.orders,
      quantities: quantities ?? this.quantities,
      category: category ?? this.category,
    );
  }
}

class RestaurantNotifier extends Notifier<RestaurantState> {
  @override
  RestaurantState build() {
    final repository = ref.watch(restaurantRepositoryProvider);
    return RestaurantState(
      menu: repository.menu,
      orders: repository.orders,
      quantities: const {},
    );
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

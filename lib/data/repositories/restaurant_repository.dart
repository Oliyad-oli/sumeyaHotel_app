import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/mock_data/restaurant_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/menu_item.dart';
import 'package:sumeya_hotel_app/data/models/restaurant_order.dart';

class RestaurantRepository {
  final List<RestaurantOrder> _orders = [];
  int _sequence = 401;

  List<MenuItem> get menu => RestaurantMockData.menu;

  List<RestaurantOrder> get orders => List.unmodifiable(_orders);

  RestaurantOrder createOrder(RestaurantOrderDraft draft) {
    final items = <RestaurantOrderItem>[];
    for (final entry in draft.quantities.entries) {
      final quantity = entry.value;
      if (quantity <= 0) continue;
      final menuItem = menu.where((item) => item.id == entry.key).firstOrNull;
      if (menuItem == null || !menuItem.available) continue;
      items.add(
        RestaurantOrderItem(
          itemId: menuItem.id,
          name: menuItem.name,
          quantity: quantity,
          unitPriceEtb: menuItem.priceEtb,
        ),
      );
    }
    if (items.isEmpty) {
      throw StateError('Select at least one menu item.');
    }
    final total = items.fold<double>(0, (sum, item) => sum + item.totalEtb);
    final order = RestaurantOrder(
      id: 'restaurant-order-${DateTime.now().microsecondsSinceEpoch}',
      orderNumber: 'DIN-${_sequence++}-${_randomCode()}',
      guestName: draft.guestName.trim(),
      roomNumber: draft.roomNumber.trim(),
      deliveryType: draft.deliveryType,
      items: items,
      totalEtb: total,
      notes: draft.notes.trim(),
      status: RestaurantOrderStatus.received,
      createdAt: DateTime.now(),
    );
    _orders.insert(0, order);
    return order;
  }

  String _randomCode() {
    const characters = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    final random = Random();
    return List.generate(
      3,
      (_) => characters[random.nextInt(characters.length)],
    ).join();
  }
}

final restaurantRepositoryProvider = Provider<RestaurantRepository>(
  (ref) => RestaurantRepository(),
);

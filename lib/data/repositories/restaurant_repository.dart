import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/data/mock_data/restaurant_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/menu_item.dart';
import 'package:sumeya_hotel_app/data/models/restaurant_order.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

class RestaurantRepository {
  final List<RestaurantOrder> _orders = [];
  int _sequence = 401;

  List<MenuItem> get menu => RestaurantMockData.menu;

  List<RestaurantOrder> get orders => List.unmodifiable(_orders);

  Future<List<MenuItem>> fetchRemoteMenu() async {
    if (!SupabaseService.isInitialized) return menu;
    final rows = await SupabaseService.client
        .from('menu_items')
        .select('id, name, description, price_etb, image_path, is_available, menu_categories(name)')
        .eq('is_available', true)
        .order('name', ascending: true);

    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      final cat = row['menu_categories'] as Map<String, dynamic>?;
      final path = (row['image_path'] as String?) ?? '';
      return MenuItem(
        id: row['id'] as String,
        name: (row['name'] as String?) ?? 'Dish',
        category: (cat?['name'] as String?) ?? 'Dining',
        description: (row['description'] as String?) ?? '',
        priceEtb: (row['price_etb'] as num?)?.toDouble() ?? 0,
        imageAsset: path.startsWith('assets/') ? path : AppAssets.restaurant,
        available: (row['is_available'] as bool?) ?? true,
      );
    }).toList();
  }

  Future<List<RestaurantOrder>> fetchRemoteOrders() async {
    if (!SupabaseService.isInitialized) return orders;
    final client = SupabaseService.client;
    if (client.auth.currentUser == null) return const [];

    final rows = await client
        .from('restaurant_orders')
        .select('id, order_number, status, total_amount_etb, notes, created_at, restaurant_order_items(menu_item_id, item_name, unit_price_etb, quantity)')
        .order('created_at', ascending: false)
        .limit(50);

    final mapped = (rows as List)
        .map((raw) => _fromRow(raw as Map<String, dynamic>))
        .toList();
    _orders
      ..clear()
      ..addAll(mapped);
    return orders;
  }

  Future<RestaurantOrder> createOrderRemote(RestaurantOrderDraft draft) async {
    final client = SupabaseService.client;
    final itemsPayload = draft.quantities.entries
        .where((e) => e.value > 0)
        .map((e) => {'menu_item_id': e.key, 'quantity': e.value})
        .toList();
    if (itemsPayload.isEmpty) {
      throw StateError('Select at least one menu item.');
    }

    final noteParts = <String>[
      draft.deliveryType.label,
      if (draft.guestName.trim().isNotEmpty) 'Guest: ${draft.guestName.trim()}',
      if (draft.roomNumber.trim().isNotEmpty) 'Location: ${draft.roomNumber.trim()}',
      if (draft.notes.trim().isNotEmpty) draft.notes.trim(),
    ];

    final response = await client.rpc(
      'create_restaurant_order_secure',
      params: {
        'p_items': itemsPayload,
        'p_notes': noteParts.join(' · '),
      },
    );

    final createdMap = Map<String, dynamic>.from(response as Map);
    final createdId = createdMap['id'] as String;
    final refreshed = await fetchRemoteOrders();
    return refreshed.where((o) => o.id == createdId).firstOrNull ??
        _fromRow(createdMap);
  }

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

  static RestaurantOrder _fromRow(Map<String, dynamic> row) {
    final rawItems = (row['restaurant_order_items'] as List?) ?? const [];
    final items = rawItems.map((raw) {
      final item = raw as Map<String, dynamic>;
      return RestaurantOrderItem(
        itemId: (item['menu_item_id'] as String?) ?? '',
        name: (item['item_name'] as String?) ?? '',
        quantity: (item['quantity'] as int?) ?? 1,
        unitPriceEtb: (item['unit_price_etb'] as num?)?.toDouble() ?? 0,
      );
    }).toList();

    return RestaurantOrder(
      id: row['id'] as String,
      orderNumber: (row['order_number'] as String?) ?? '',
      guestName: '',
      roomNumber: '',
      deliveryType: RestaurantDeliveryType.roomService,
      items: items,
      totalEtb: (row['total_amount_etb'] as num?)?.toDouble() ?? 0,
      notes: (row['notes'] as String?) ?? '',
      status: _parseStatus((row['status'] as String?) ?? 'pending'),
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  static RestaurantOrderStatus _parseStatus(String value) {
    switch (value.toLowerCase()) {
      case 'preparing':
      case 'confirmed':
        return RestaurantOrderStatus.preparing;
      case 'served':
      case 'completed':
        return RestaurantOrderStatus.delivered;
      case 'cancelled':
        return RestaurantOrderStatus.cancelled;
      default:
        return RestaurantOrderStatus.received;
    }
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

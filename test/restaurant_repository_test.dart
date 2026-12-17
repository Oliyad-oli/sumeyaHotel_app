import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/data/models/restaurant_order.dart';
import 'package:sumeya_hotel_app/data/repositories/restaurant_repository.dart';
import 'package:sumeya_hotel_app/features/restaurant/presentation/providers/restaurant_provider.dart';

void main() {
  test('restaurant repository exposes website-aligned menu', () {
    final repository = RestaurantRepository();

    expect(repository.menu, hasLength(5));
    expect(
      repository.menu.map((item) => item.category),
      containsAll([
        'Breakfast',
        'Ethiopian Classics',
        'Continental',
        'Beverages & Coffee',
      ]),
    );
  });

  test('restaurant order calculates quantities and creates a reference', () {
    final repository = RestaurantRepository();
    final order = repository.createOrder(
      RestaurantOrderDraft(
        guestName: 'Test Guest',
        roomNumber: '302',
        deliveryType: RestaurantDeliveryType.roomService,
        quantities: const {'menu-2': 2, 'menu-5': 1},
        notes: 'No spice',
      ),
    );

    expect(order.orderNumber, startsWith('DIN-401-'));
    expect(order.items, hasLength(2));
    expect(order.totalEtb, 1880);
    expect(repository.orders, contains(order));
  });

  test(
    'restaurant provider adjusts quantities and clears after submission',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(restaurantProvider.notifier);

      notifier.adjustQuantity('menu-2', 2);
      notifier.adjustQuantity('menu-5', 1);

      expect(container.read(restaurantProvider).selectedItemCount, 3);
      expect(container.read(restaurantProvider).orderTotal, 1880);

      final order = notifier.submitOrder(
        RestaurantOrderDraft(
          guestName: 'Test Guest',
          roomNumber: '302',
          deliveryType: RestaurantDeliveryType.restaurantTable,
          quantities: container.read(restaurantProvider).quantities,
          notes: '',
        ),
      );

      expect(order, isNotNull);
      expect(container.read(restaurantProvider).selectedItemCount, 0);
    },
  );
}

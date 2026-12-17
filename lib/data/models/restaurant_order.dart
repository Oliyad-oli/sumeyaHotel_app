enum RestaurantDeliveryType { roomService, restaurantTable }

extension RestaurantDeliveryTypeX on RestaurantDeliveryType {
  String get label {
    switch (this) {
      case RestaurantDeliveryType.roomService:
        return 'Room Service';
      case RestaurantDeliveryType.restaurantTable:
        return 'Restaurant Table';
    }
  }
}

enum RestaurantOrderStatus { received, preparing, delivered, cancelled }

class RestaurantOrderItem {
  final String itemId;
  final String name;
  final int quantity;
  final double unitPriceEtb;

  const RestaurantOrderItem({
    required this.itemId,
    required this.name,
    required this.quantity,
    required this.unitPriceEtb,
  });

  double get totalEtb => quantity * unitPriceEtb;
}

class RestaurantOrder {
  final String id;
  final String orderNumber;
  final String guestName;
  final String roomNumber;
  final RestaurantDeliveryType deliveryType;
  final List<RestaurantOrderItem> items;
  final double totalEtb;
  final String notes;
  final RestaurantOrderStatus status;
  final DateTime createdAt;

  const RestaurantOrder({
    required this.id,
    required this.orderNumber,
    required this.guestName,
    required this.roomNumber,
    required this.deliveryType,
    required this.items,
    required this.totalEtb,
    required this.notes,
    required this.status,
    required this.createdAt,
  });
}

class RestaurantOrderDraft {
  final String guestName;
  final String roomNumber;
  final RestaurantDeliveryType deliveryType;
  final Map<String, int> quantities;
  final String notes;

  const RestaurantOrderDraft({
    required this.guestName,
    required this.roomNumber,
    required this.deliveryType,
    required this.quantities,
    required this.notes,
  });
}

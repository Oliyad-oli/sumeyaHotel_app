/// Operational status of an individual hotel room unit.
enum RoomUnitStatus {
  available,
  occupied,
  reserved,
  cleaning,
  maintenance;

  String get label {
    switch (this) {
      case RoomUnitStatus.available:
        return 'Available';
      case RoomUnitStatus.occupied:
        return 'Occupied';
      case RoomUnitStatus.reserved:
        return 'Reserved';
      case RoomUnitStatus.cleaning:
        return 'Cleaning';
      case RoomUnitStatus.maintenance:
        return 'Maintenance';
    }
  }
}

/// Represents a physical room unit within Sumeya Hotel.
class RoomUnit {
  final String id;
  final String roomNumber;
  final int floor;
  final String categoryId;
  final RoomUnitStatus status;
  final bool hasBalcony;
  final String? notes;

  const RoomUnit({
    required this.id,
    required this.roomNumber,
    required this.floor,
    required this.categoryId,
    required this.status,
    required this.hasBalcony,
    this.notes,
  });
}

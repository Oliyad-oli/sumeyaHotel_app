/// Represents a room category offered by Sumeya Hotel.
class RoomCategory {
  final String id;
  final String name;
  final String tagline;
  final String description;
  final double baseRateEtb;
  final int maxGuests;
  final int sizeSqm;
  final String bedConfig;
  final bool balconyIncluded;
  final List<String> amenities;
  final String imageAsset;
  final int availableUnits;
  final bool featured;

  const RoomCategory({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.baseRateEtb,
    required this.maxGuests,
    required this.sizeSqm,
    required this.bedConfig,
    required this.balconyIncluded,
    required this.amenities,
    required this.imageAsset,
    required this.availableUnits,
    this.featured = true,
  });
}

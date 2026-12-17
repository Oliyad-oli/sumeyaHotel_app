/// Represents a hotel hospitality service or guest convenience.
class HotelService {
  final String id;
  final String name;
  final String category;
  final String description;
  final String schedule;
  final double priceEtb;
  final bool complimentary;
  final bool featured;
  final String imageAsset;
  final bool available;
  final String availabilityLabel;

  const HotelService({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.schedule,
    required this.priceEtb,
    required this.complimentary,
    required this.featured,
    required this.imageAsset,
    this.available = true,
    this.availabilityLabel = 'Available',
  });
}

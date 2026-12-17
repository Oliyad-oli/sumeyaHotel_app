/// Represents a restaurant or espresso lounge item previewed on the Home Page.
class MenuItem {
  final String id;
  final String name;
  final String category;
  final String description;
  final double priceEtb;
  final String? dietary;
  final String imageAsset;
  final bool available;

  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.priceEtb,
    this.dietary,
    required this.imageAsset,
    this.available = true,
  });
}

/// Represents a seasonal package or direct-booking promotional offer.
class PromotionalOffer {
  final String id;
  final String title;
  final String code;
  final int discountPercent;
  final DateTime validUntil;
  final String categoryTag;
  final String description;

  const PromotionalOffer({
    required this.id,
    required this.title,
    required this.code,
    required this.discountPercent,
    required this.validUntil,
    required this.categoryTag,
    required this.description,
  });
}

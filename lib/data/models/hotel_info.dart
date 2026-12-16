/// Core property metadata and hospitality details for Sumeya Hotel.
class HotelInfo {
  final String name;
  final String locationBanner;
  final String heroTitle;
  final String heroSubtitle;
  final String aboutEyebrow;
  final String aboutHeading;
  final String aboutSummary;
  final List<String> aboutHighlights;
  final String address;
  final String receptionPhone;
  final String toursPhone;
  final String email;
  final String checkInTime;
  final String checkOutTime;
  final String smokeFreePolicy;

  const HotelInfo({
    required this.name,
    required this.locationBanner,
    required this.heroTitle,
    required this.heroSubtitle,
    required this.aboutEyebrow,
    required this.aboutHeading,
    required this.aboutSummary,
    required this.aboutHighlights,
    required this.address,
    required this.receptionPhone,
    required this.toursPhone,
    required this.email,
    required this.checkInTime,
    required this.checkOutTime,
    required this.smokeFreePolicy,
  });
}

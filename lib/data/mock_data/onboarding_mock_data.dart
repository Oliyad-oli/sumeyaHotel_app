import 'package:flutter/material.dart';
import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/data/models/onboarding_slide.dart';

/// Mock data for Module 1 onboarding slides, matching the Sumeya Hotel website copy and photography.
class OnboardingMockData {
  OnboardingMockData._();

  static const List<OnboardingSlide> slides = [
    OnboardingSlide(
      id: 'welcome',
      eyebrow: 'SILASE LANDMARK · CHARLEVILLE AVENUE',
      title: 'Welcome to\nSumeya Hotel',
      subtitle:
          'Recognized across Silase by our signature facade and tranquil gated courtyard, welcoming every guest with warm Ethiopian hospitality.',
      imageAsset: AppAssets.exterior,
      badgeIcon: Icons.location_on_outlined,
      highlights: [
        'Harar, Ethiopia',
        '24/7 Reception',
        '100% Smoke-Free',
      ],
    ),
    OnboardingSlide(
      id: 'rooms',
      eyebrow: 'SERENE ACCOMMODATIONS',
      title: 'Elegant Rooms &\nExecutive Suites',
      subtitle:
          'Choose from Standard Single, Double/Twin, and King Executive Suites with private balconies, crisp bedding, and high-speed Wi-Fi.',
      imageAsset: AppAssets.kingBed,
      badgeIcon: Icons.king_bed_outlined,
      highlights: [
        '3 Room Categories',
        'Private Balconies',
        'High-Speed Wi-Fi',
      ],
    ),
    OnboardingSlide(
      id: 'dining',
      eyebrow: 'DINING & HOSPITALITY FACILITIES',
      title: 'Fine Dining, Coffee\n& Majlis Lounge',
      subtitle:
          'Savor traditional Harari & Ethiopian cuisine, freshly brewed espresso at our lobby bar, complimentary breakfast, and gated courtyard parking.',
      imageAsset: AppAssets.restaurant,
      badgeIcon: Icons.restaurant_outlined,
      highlights: [
        'Complimentary Breakfast',
        'Espresso Bar',
        'Gated Parking',
      ],
    ),
    OnboardingSlide(
      id: 'harar',
      eyebrow: 'CONCIERGE & DIRECT BOOKING',
      title: 'Your Gateway to\nHistoric Harar',
      subtitle:
          'Minutes from UNESCO-listed Jugol Old City, Rimbaud House, and spice markets—with seamless mobile reservations and multilingual care.',
      imageAsset: AppAssets.reception,
      badgeIcon: Icons.explore_outlined,
      highlights: [
        'Concierge Tours',
        'EN · AM · OM',
        'Instant Booking',
      ],
    ),
  ];
}

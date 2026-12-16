import 'package:flutter/material.dart';

/// Represents a single slide in the Sumeya Hotel onboarding flow.
class OnboardingSlide {
  final String id;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String imageAsset;
  final List<String> highlights;
  final IconData badgeIcon;

  const OnboardingSlide({
    required this.id,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.highlights,
    required this.badgeIcon,
  });
}

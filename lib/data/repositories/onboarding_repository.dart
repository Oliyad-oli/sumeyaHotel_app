import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/mock_data/onboarding_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/onboarding_slide.dart';

/// Repository contract for onboarding content, ready for future CMS/REST backing.
abstract class OnboardingRepository {
  List<OnboardingSlide> getSlides();
}

class LocalOnboardingRepository implements OnboardingRepository {
  const LocalOnboardingRepository();

  @override
  List<OnboardingSlide> getSlides() => OnboardingMockData.slides;
}

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return const LocalOnboardingRepository();
});

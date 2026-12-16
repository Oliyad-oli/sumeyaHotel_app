import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/onboarding_slide.dart';
import 'package:sumeya_hotel_app/data/repositories/onboarding_repository.dart';
import 'package:sumeya_hotel_app/data/services/secure_storage_service.dart';

class OnboardingState {
  final List<OnboardingSlide> slides;
  final int currentPage;

  const OnboardingState({
    required this.slides,
    required this.currentPage,
  });

  bool get isFirstPage => currentPage == 0;
  bool get isLastPage => slides.isNotEmpty && currentPage == slides.length - 1;

  OnboardingState copyWith({
    List<OnboardingSlide>? slides,
    int? currentPage,
  }) {
    return OnboardingState(
      slides: slides ?? this.slides,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

class OnboardingNotifier extends Notifier<OnboardingState> {
  @override
  OnboardingState build() {
    final repository = ref.watch(onboardingRepositoryProvider);
    return OnboardingState(
      slides: repository.getSlides(),
      currentPage: 0,
    );
  }

  void setPage(int index) {
    if (index < 0 || index >= state.slides.length) return;
    state = state.copyWith(currentPage: index);
  }

  /// Persists onboarding completion in the background without blocking navigation.
  void markCompleted() {
    final storage = ref.read(secureStorageProvider);
    unawaited(
      storage.setOnboardingCompleted(true).catchError((_) {}),
    );
  }
}

final onboardingProvider =
    NotifierProvider<OnboardingNotifier, OnboardingState>(
  OnboardingNotifier.new,
);

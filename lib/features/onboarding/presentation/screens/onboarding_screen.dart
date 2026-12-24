import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/constants/app_strings.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/responsive_utils.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_logo.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';
import 'package:sumeya_hotel_app/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:sumeya_hotel_app/features/onboarding/presentation/widgets/onboarding_page_indicator.dart';
import 'package:sumeya_hotel_app/features/onboarding/presentation/widgets/onboarding_slide_page.dart';

/// Multi-slide onboarding experience introducing Sumeya Hotel, its rooms,
/// dining, hospitality facilities, and Harar heritage location.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const int _kLoopSeed = 10000;
  static const Duration _kAutoScrollInterval = Duration(seconds: 4);
  static const Duration _kPageAnimationDuration = Duration(milliseconds: 420);

  late final PageController _pageController;
  late final int _initialVirtualPage;
  Timer? _autoTimer;
  bool _isUserInteracting = false;

  @override
  void initState() {
    super.initState();
    final slidesCount = ref.read(onboardingProvider).slides.length;
    _initialVirtualPage = _kLoopSeed - (_kLoopSeed % slidesCount);
    _pageController = PageController(initialPage: _initialVirtualPage);
    _startAutoScroll();
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    _autoTimer?.cancel();
    _autoTimer = Timer.periodic(_kAutoScrollInterval, (_) {
      if (!mounted || _isUserInteracting) return;
      if (!_pageController.hasClients) return;
      final current = _pageController.page?.round() ?? _initialVirtualPage;
      _animateToVirtualPage(current + 1);
    });
  }

  void _pauseAutoScroll() {
    _isUserInteracting = true;
    _autoTimer?.cancel();
  }

  void _resumeAutoScroll() {
    if (!mounted) return;
    _isUserInteracting = false;
    _startAutoScroll();
  }

  void _animateToVirtualPage(int page) {
    if (!_pageController.hasClients) return;
    _pageController.animateToPage(
      page,
      duration: _kPageAnimationDuration,
      curve: Curves.easeOutCubic,
    );
  }

  void _finishOnboarding() {
    _autoTimer?.cancel();
    ref.read(onboardingProvider.notifier).markCompleted();
    context.go(AppRoutes.home);
  }

  void _goToRealPage(int realIndex) {
    final slidesCount = ref.read(onboardingProvider).slides.length;
    if (slidesCount == 0) return;
    final currentVirtual = _pageController.hasClients
        ? (_pageController.page?.round() ?? _initialVirtualPage)
        : _initialVirtualPage;
    final currentReal = currentVirtual % slidesCount;
    var delta = realIndex - currentReal;
    // Take shortest forward/backward move for a natural feel.
    if (delta > slidesCount / 2) delta -= slidesCount;
    if (delta < -(slidesCount / 2)) delta += slidesCount;
    _animateToVirtualPage(currentVirtual + delta);
  }

  void _goNext() {
    final current = _pageController.hasClients
        ? (_pageController.page?.round() ?? _initialVirtualPage)
        : _initialVirtualPage;
    _animateToVirtualPage(current + 1);
  }

  void _goPrevious() {
    final current = _pageController.hasClients
        ? (_pageController.page?.round() ?? _initialVirtualPage)
        : _initialVirtualPage;
    _animateToVirtualPage(current - 1);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingProvider);
    final slides = state.slides;
    final isLastPage = state.isLastPage;
    final isCompact = ResponsiveUtils.isCompactHeight(context);

    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveUtils.maxContentWidth(context),
            ),
            child: Column(
              children: [
                // Top Brand Header & Skip Control
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      const SumeyaLogo(
                        size: 38,
                        showGoldRing: false,
                        elevated: false,
                      ),
                      const SizedBox(width: AppSpacing.sm + 2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.hotelName,
                              style: AppTypography.titleLarge().copyWith(
                                fontSize: 17,
                              ),
                            ),
                            Text(
                              AppStrings.countryTag,
                              style: AppTypography.bodyMedium(
                                color: AppColors.textMuted,
                              ).copyWith(fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      AnimatedOpacity(
                        opacity: isLastPage ? 0.0 : 1.0,
                        duration: const Duration(milliseconds: 220),
                        child: IgnorePointer(
                          ignoring: isLastPage,
                          child: TextButton(
                            onPressed: _finishOnboarding,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.emerald,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                            ),
                            child: Text(
                              AppStrings.skip,
                              style: AppTypography.labelLarge(
                                color: AppColors.emerald,
                              ).copyWith(fontSize: 14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Onboarding Slides PageView
                Expanded(
                  child: Listener(
                    onPointerDown: (_) => _pauseAutoScroll(),
                    onPointerUp: (_) => _resumeAutoScroll(),
                    onPointerCancel: (_) => _resumeAutoScroll(),
                    child: NotificationListener<UserScrollNotification>(
                      onNotification: (notification) {
                        // Extra safety: pause while user is actively dragging.
                        if (notification.direction != ScrollDirection.idle) {
                          _pauseAutoScroll();
                        } else {
                          _resumeAutoScroll();
                        }
                        return false;
                      },
                      child: PageView.builder(
                        controller: _pageController,
                        physics: const BouncingScrollPhysics(),
                        itemCount: _kLoopSeed * 2,
                        onPageChanged: (virtualIndex) {
                          final realIndex = virtualIndex % slides.length;
                          ref.read(onboardingProvider.notifier).setPage(realIndex);
                        },
                        itemBuilder: (context, virtualIndex) {
                          final realIndex = virtualIndex % slides.length;
                          return AnimatedBuilder(
                            animation: _pageController,
                            builder: (context, child) {
                              double page = _initialVirtualPage.toDouble();
                              if (_pageController.position.haveDimensions) {
                                page = _pageController.page ?? page;
                              }
                              final delta = (page - virtualIndex).abs().clamp(0.0, 1.0);
                              final scale = 1 - (delta * 0.04);
                              final opacity = 1 - (delta * 0.25);
                              return Transform.scale(
                                scale: scale,
                                child: Opacity(opacity: opacity, child: child),
                              );
                            },
                            child: OnboardingSlidePage(slide: slides[realIndex]),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // Bottom Indicators & Primary CTA
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    isCompact ? AppSpacing.md : AppSpacing.lg,
                    AppSpacing.lg,
                    isCompact ? AppSpacing.md : AppSpacing.lg,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OnboardingPageIndicator(
                            count: slides.length,
                            currentIndex: state.currentPage,
                            onDotTap: _goToRealPage,
                          ),
                          Text(
                            '0${state.currentPage + 1} / 0${slides.length}',
                            style: AppTypography.mono(
                              color: AppColors.textMuted,
                            ).copyWith(fontSize: 12.5),
                          ),
                        ],
                      ),
                      SizedBox(height: isCompact ? AppSpacing.md : AppSpacing.lg),
                      Row(
                        children: [
                          if (!state.isFirstPage) ...[
                            SizedBox(
                              width: 54,
                              height: 54,
                              child: OutlinedButton(
                                onPressed: _goPrevious,
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  side: const BorderSide(
                                    color: AppColors.borderWarm,
                                  ),
                                  backgroundColor: AppColors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusMd,
                                    ),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: AppColors.emerald,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm + 4),
                          ],
                          Expanded(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: SumeyaPrimaryButton(
                                key: ValueKey<bool>(isLastPage),
                                label: isLastPage
                                    ? AppStrings.getStarted
                                    : AppStrings.next,
                                backgroundColor: isLastPage
                                    ? AppColors.gold
                                    : AppColors.emerald,
                                trailingIcon: isLastPage
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.arrow_forward_rounded,
                                onPressed: () {
                                  if (isLastPage) {
                                    _finishOnboarding();
                                  } else {
                                    _goNext();
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

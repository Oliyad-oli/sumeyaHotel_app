import 'package:flutter/material.dart';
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
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    ref.read(onboardingProvider.notifier).markCompleted();
    context.go(AppRoutes.homePlaceholder);
  }

  void _goToPage(int pageIndex) {
    _pageController.animateToPage(
      pageIndex,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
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
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const BouncingScrollPhysics(),
                    itemCount: slides.length,
                    onPageChanged: (index) {
                      ref.read(onboardingProvider.notifier).setPage(index);
                    },
                    itemBuilder: (context, index) {
                      return OnboardingSlidePage(slide: slides[index]);
                    },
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
                            onDotTap: _goToPage,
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
                                onPressed: () =>
                                    _goToPage(state.currentPage - 1),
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
                                    _goToPage(state.currentPage + 1);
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

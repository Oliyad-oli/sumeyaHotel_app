import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/constants/app_strings.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_logo.dart';
import 'package:sumeya_hotel_app/data/models/auth_user.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/providers/authentication_provider.dart';
import 'package:sumeya_hotel_app/features/splash/presentation/providers/splash_provider.dart';

/// Branded launch screen featuring the Sumeya Hotel emblem, typography,
/// and smooth loading progress animation before transitioning to onboarding.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _progressController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<Offset> _slideAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    final splashDuration = ref.read(splashDurationProvider);

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _progressController = AnimationController(
      vsync: this,
      duration: splashDuration,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.85, curve: Curves.easeOutBack),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.forward();
    _progressController.forward();

    _navigationTimer = Timer(splashDuration, () async {
      if (!mounted) return;
      await ref.read(authenticationProvider.notifier).initialize();
      if (!mounted) return;
      final user = ref.read(authenticationProvider).user;
      if (user == null) {
        context.go(AppRoutes.onboarding);
        return;
      }
      if (user.role == AuthRole.guest) {
        context.go(AppRoutes.home);
      } else {
        context.go(AppRoutes.roleAccessPath(user.role.name));
      }
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _entranceController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.emeraldDeep,
              AppColors.emerald,
              AppColors.emeraldRich,
            ],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Subtle architectural rings evoking the hotel's curved entrance canopy
            Positioned(
              top: -90,
              right: -70,
              child: _DecorativeRing(
                diameter: 280,
                color: AppColors.gold.withValues(alpha: 0.08),
              ),
            ),
            Positioned(
              bottom: -110,
              left: -80,
              child: _DecorativeRing(
                diameter: 320,
                color: AppColors.white.withValues(alpha: 0.05),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xl,
                ),
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 148,
                              height: 148,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.gold.withValues(alpha: 0.25),
                                    AppColors.gold.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                            const SumeyaLogo(size: 112),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Column(
                          children: [
                            Text(
                              AppStrings.hotelName,
                              style: AppTypography.displayLarge(
                                color: AppColors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 28,
                                  height: 1.5,
                                  color: AppColors.goldSoft.withValues(alpha: 0.7),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                  ),
                                  child: Text(
                                    AppStrings.countryTag.toUpperCase(),
                                    style: AppTypography.labelSmall(
                                      color: AppColors.goldLight,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 28,
                                  height: 1.5,
                                  color: AppColors.goldSoft.withValues(alpha: 0.7),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 300),
                              child: Text(
                                AppStrings.tagline,
                                style: AppTypography.bodyMedium(
                                  color: AppColors.white.withValues(alpha: 0.86),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 210),
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusPill),
                              child: AnimatedBuilder(
                                animation: _progressController,
                                builder: (context, child) {
                                  return LinearProgressIndicator(
                                    value: _progressController.value,
                                    minHeight: 4,
                                    backgroundColor:
                                        AppColors.white.withValues(alpha: 0.16),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      AppColors.gold,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            AppStrings.splashLoadingLabel,
                            style: AppTypography.bodyMedium(
                              color: AppColors.goldLight.withValues(alpha: 0.9),
                            ).copyWith(fontSize: 12.5),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            AppStrings.locationTag,
                            style: AppTypography.bodyMedium(
                              color: AppColors.white.withValues(alpha: 0.6),
                            ).copyWith(fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DecorativeRing extends StatelessWidget {
  final double diameter;
  final Color color;

  const _DecorativeRing({
    required this.diameter,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 1.5),
        ),
      ),
    );
  }
}

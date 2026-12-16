import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/constants/app_strings.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_logo.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';

/// Temporary navigation destination after completing Module 1 Onboarding.
/// Replaced by the full Home Page in Module 2 once Module 1 is approved.
class ModuleTwoPlaceholderScreen extends StatelessWidget {
  const ModuleTwoPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  border: Border.all(color: AppColors.borderWarm),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.emeraldDeep.withValues(alpha: 0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SumeyaLogo(size: 76),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.goldPale,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusPill),
                      ),
                      child: Text(
                        'MODULE 1 COMPLETE',
                        style: AppTypography.labelSmall(
                          color: AppColors.goldHover,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.hotelName,
                      style: AppTypography.headlineLarge(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Splash Screen and Onboarding are ready for review. '
                      'Module 2 (Home Page) will be built here next upon your approval.',
                      style: AppTypography.bodyMedium(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SumeyaPrimaryButton(
                      label: 'Replay Onboarding',
                      backgroundColor: AppColors.emerald,
                      trailingIcon: Icons.replay_rounded,
                      onPressed: () => context.go(AppRoutes.splash),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

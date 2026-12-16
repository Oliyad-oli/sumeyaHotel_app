import 'package:flutter/material.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/responsive_utils.dart';
import 'package:sumeya_hotel_app/data/models/onboarding_slide.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';

/// Displays an individual onboarding slide with hotel photography, highlight chips,
/// and editorial Sumeya Hotel typography.
class OnboardingSlidePage extends StatelessWidget {
  final OnboardingSlide slide;

  const OnboardingSlidePage({
    super.key,
    required this.slide,
  });

  @override
  Widget build(BuildContext context) {
    final isCompact = ResponsiveUtils.isCompactHeight(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Editorial Hero Image Card
          Expanded(
            flex: isCompact ? 5 : 6,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.emeraldDeep.withValues(alpha: 0.14),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    HotelAssetImage(
                      assetPath: slide.imageAsset,
                      fit: BoxFit.cover,
                    ),
                    // Rich emerald gradient scrim for legibility
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.emeraldDeep.withValues(alpha: 0.25),
                            Colors.transparent,
                            AppColors.emeraldDeep.withValues(alpha: 0.78),
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                    // Top-left category emblem badge
                    Positioned(
                      top: AppSpacing.md,
                      left: AppSpacing.md,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.emeraldDeep.withValues(alpha: 0.82),
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusPill),
                          border: Border.all(
                            color: AppColors.goldSoft.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              slide.badgeIcon,
                              size: 14,
                              color: AppColors.goldLight,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'SUMEYA HOTEL',
                              style: AppTypography.labelSmall(
                                color: AppColors.white,
                              ).copyWith(fontSize: 10.5, letterSpacing: 0.8),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Bottom highlight pills over the photo
                    Positioned(
                      left: AppSpacing.md,
                      right: AppSpacing.md,
                      bottom: AppSpacing.md,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: slide.highlights
                            .map((item) => _HighlightChip(label: item))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: isCompact ? AppSpacing.md : AppSpacing.lg),
          // Eyebrow label
          Text(
            slide.eyebrow,
            style: AppTypography.labelSmall(color: AppColors.gold).copyWith(
              letterSpacing: 0.9,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Display Title
          Text(
            slide.title,
            style: (isCompact
                    ? AppTypography.headlineLarge()
                    : AppTypography.displayLarge())
                .copyWith(height: 1.15),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Narrative Description
          Text(
            slide.subtitle,
            style: AppTypography.bodyMedium(color: AppColors.slateMuted).copyWith(
              fontSize: isCompact ? 13.5 : 14.5,
              height: 1.55,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _HighlightChip extends StatelessWidget {
  final String label;

  const _HighlightChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: AppTypography.labelSmall(color: AppColors.emerald).copyWith(
                fontSize: 11,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/data/models/hotel_info.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';

/// Hero banner matching the Sumeya Hotel website exterior showcase.
class HomeHeroBanner extends StatelessWidget {
  final HotelInfo hotelInfo;
  final VoidCallback onBookNowTap;
  final VoidCallback onExploreRoomsTap;

  const HomeHeroBanner({
    super.key,
    required this.hotelInfo,
    required this.onBookNowTap,
    required this.onExploreRoomsTap,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 600;

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: isWide ? 300 : 272),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: [
          BoxShadow(
            color: AppColors.emeraldDeep.withValues(alpha: 0.16),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Stack(
          children: [
            const Positioned.fill(
              child: HotelAssetImage(
                assetPath: AppAssets.exterior,
                fit: BoxFit.cover,
                alignment: Alignment(0, -0.15),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.emeraldDeep.withValues(alpha: 0.86),
                      AppColors.emeraldDeep.withValues(alpha: 0.58),
                      AppColors.emeraldDeep.withValues(alpha: 0.36),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: isWide ? 36 : 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.emeraldDeep.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                      border: Border.all(
                        color: AppColors.goldLight.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      hotelInfo.locationBanner,
                      style: AppTypography.labelSmall(
                        color: AppColors.goldLight,
                      ).copyWith(fontSize: 11),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    hotelInfo.heroTitle,
                    style: AppTypography.displayLarge(
                      color: AppColors.white,
                    ).copyWith(fontSize: isWide ? 34 : 28),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hotelInfo.heroSubtitle,
                    style: AppTypography.bodyMedium(
                      color: AppColors.white.withValues(alpha: 0.92),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: onBookNowTap,
                        icon: const Icon(Icons.calendar_today_rounded, size: 16),
                        label: const Text('Book Your Stay'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.white,
                        ),
                      ),
                      OutlinedButton(
                        onPressed: onExploreRoomsTap,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          foregroundColor: AppColors.white,
                          side: BorderSide(
                            color: AppColors.white.withValues(alpha: 0.72),
                          ),
                        ),
                        child: const Text('Explore Rooms'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

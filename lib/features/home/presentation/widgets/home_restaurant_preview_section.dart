import 'package:flutter/material.dart';
import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/data/models/menu_item.dart';
import 'package:sumeya_hotel_app/features/home/presentation/widgets/home_section_header.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';

/// Restaurant & Espresso Bar preview card showcasing Sumeya Hotel dining.
class HomeRestaurantPreviewSection extends StatelessWidget {
  final List<MenuItem> menuItems;
  final VoidCallback onExploreMenuTap;

  const HomeRestaurantPreviewSection({
    super.key,
    required this.menuItems,
    required this.onExploreMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          eyebrow: 'DINING & ESPRESSO LOUNGE',
          title: 'Restaurant Preview',
          actionLabel: 'Full Menu',
          onActionTap: onExploreMenuTap,
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(color: AppColors.borderWarm),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  const HotelAssetImage(
                    assetPath: AppAssets.restaurant,
                    height: 156,
                    width: double.infinity,
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            AppColors.emeraldDeep.withValues(alpha: 0.78),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    bottom: 12,
                    child: Text(
                      'Traditional Harari Dishes, Continental Classics & Ethiopian Coffee',
                      style: AppTypography.titleLarge(
                        color: AppColors.white,
                      ).copyWith(fontSize: 16),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    ...menuItems.map(
                      (item) => Padding(
                        padding: EdgeInsets.only(
                          bottom: item == menuItems.last ? 0 : 12,
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                              child: HotelAssetImage(
                                assetPath: item.imageAsset,
                                width: 58,
                                height: 58,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: AppTypography.titleMedium(
                                      color: AppColors.emerald,
                                    ).copyWith(fontSize: 14.5),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.dietary ?? item.category,
                                    style: AppTypography.bodyMedium().copyWith(
                                      fontSize: 12,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              CurrencyFormatter.formatEtb(item.priceEtb),
                              style: AppTypography.mono(
                                color: AppColors.goldHover,
                              ).copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

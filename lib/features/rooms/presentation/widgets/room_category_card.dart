import 'package:flutter/material.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';

/// Commercial-quality card displaying a Sumeya Hotel room category with image,
/// availability badge, bed/capacity specs, amenities, rate, and action buttons.
class RoomCategoryCard extends StatelessWidget {
  final RoomCategory category;
  final int availableUnitsCount;
  final int totalUnitsCount;
  final VoidCallback onViewDetailsTap;
  final VoidCallback onBookNowTap;

  const RoomCategoryCard({
    super.key,
    required this.category,
    required this.availableUnitsCount,
    required this.totalUnitsCount,
    required this.onViewDetailsTap,
    required this.onBookNowTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = availableUnitsCount > 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.borderWarm),
        boxShadow: [
          BoxShadow(
            color: AppColors.emeraldDeep.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Photo + Availability & Balcony Badges
          InkWell(
            onTap: onViewDetailsTap,
            child: Stack(
              children: [
                HotelAssetImage(
                  assetPath: category.imageAsset,
                  height: 204,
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
                          AppColors.emeraldDeep.withValues(alpha: 0.55),
                        ],
                        stops: const [0.55, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isAvailable
                          ? AppColors.emeraldDeep.withValues(alpha: 0.9)
                          : AppColors.crimson.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isAvailable
                                ? const Color(0xFF4ADE80)
                                : AppColors.goldLight,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isAvailable
                              ? '$availableUnitsCount of $totalUnitsCount units ready'
                              : 'Check dates',
                          style: AppTypography.labelSmall(
                            color: AppColors.white,
                          ).copyWith(fontSize: 11, letterSpacing: 0.1),
                        ),
                      ],
                    ),
                  ),
                ),
                if (category.balconyIncluded)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.92),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusPill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.balcony_outlined,
                            size: 13,
                            color: AppColors.goldHover,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Balcony',
                            style: AppTypography.labelSmall(
                              color: AppColors.emerald,
                            ).copyWith(fontSize: 11, letterSpacing: 0.1),
                          ),
                        ],
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.photo_library_outlined,
                          size: 13,
                          color: AppColors.white,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${category.effectiveGallery.length} Photos',
                          style: AppTypography.labelSmall(
                            color: AppColors.white,
                          ).copyWith(fontSize: 11, letterSpacing: 0.1),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Room Information & Actions
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Price + Title
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        category.name,
                        style: AppTypography.headlineMedium().copyWith(
                          fontSize: 21,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.formatEtb(category.baseRateEtb),
                          style: AppTypography.mono(
                            color: AppColors.emerald,
                          ).copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'per night',
                          style: AppTypography.bodyMedium(
                            color: AppColors.textMuted,
                          ).copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  category.description,
                  style: AppTypography.bodyMedium().copyWith(fontSize: 13.5),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),

                // Key Specifications
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    _SpecPill(
                      icon: Icons.king_bed_outlined,
                      label: category.bedConfig,
                    ),
                    _SpecPill(
                      icon: Icons.people_outline_rounded,
                      label:
                          'Max ${category.maxGuests} ${category.maxGuests == 1 ? 'guest' : 'guests'}',
                    ),
                    _SpecPill(
                      icon: Icons.square_foot_rounded,
                      label: '${category.sizeSqm} sqm',
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Top Facilities Chips
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: category.amenities.take(4).map((amenity) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.ivory,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                        border: Border.all(color: AppColors.borderWarm),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_rounded,
                            size: 13,
                            color: AppColors.goldHover,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              amenity,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyMedium(
                                color: AppColors.emerald,
                              ).copyWith(fontSize: 11.5),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.md),
                const Divider(height: 1, color: AppColors.borderWarm),
                const SizedBox(height: 12),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: OutlinedButton.icon(
                        onPressed: onViewDetailsTap,
                        icon: const Icon(Icons.visibility_outlined, size: 16),
                        label: const Text(
                          'Details',
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.visible,
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 46),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          foregroundColor: AppColors.emerald,
                          side: const BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 5,
                      child: ElevatedButton.icon(
                        onPressed: onBookNowTap,
                        icon: const Icon(
                          Icons.calendar_today_rounded,
                          size: 16,
                        ),
                        label: const Text(
                          'Book Now',
                          maxLines: 1,
                          softWrap: false,
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 46),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          backgroundColor: AppColors.emerald,
                          foregroundColor: AppColors.white,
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
    );
  }
}

class _SpecPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SpecPill({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.goldHover),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmall(
              color: AppColors.slate,
            ).copyWith(fontSize: 12, letterSpacing: 0.1),
          ),
        ),
      ],
    );
  }
}

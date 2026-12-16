import 'package:flutter/material.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/features/home/presentation/widgets/home_section_header.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';

/// Popular Sumeya Hotel services and complimentary facility highlights strip.
class HomeServicesSection extends StatelessWidget {
  final List<HotelService> services;
  final ValueChanged<HotelService> onServiceTap;
  final VoidCallback onViewAllTap;

  const HomeServicesSection({
    super.key,
    required this.services,
    required this.onServiceTap,
    required this.onViewAllTap,
  });

  static const List<({IconData icon, String label})> _facilityBadges = [
    (icon: Icons.free_breakfast_outlined, label: 'Breakfast Included'),
    (icon: Icons.wifi_rounded, label: 'High-Speed Wi-Fi'),
    (icon: Icons.local_parking_outlined, label: 'Gated Parking'),
    (icon: Icons.balcony_outlined, label: 'Private Balconies'),
    (icon: Icons.restaurant_outlined, label: 'On-Site Dining'),
    (icon: Icons.smoke_free_rounded, label: 'Smoke-Free'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          eyebrow: 'HOSPITALITY & FACILITIES',
          title: 'Popular Services',
          actionLabel: 'View All',
          onActionTap: onViewAllTap,
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 224,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: services.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final srv = services[index];
              return SizedBox(
                width: 232,
                child: Material(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  child: InkWell(
                    onTap: () => onServiceTap(srv),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusLg),
                        border: Border.all(color: AppColors.borderWarm),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          HotelAssetImage(
                            assetPath: srv.imageAsset,
                            height: 110,
                            width: double.infinity,
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${srv.category} · '
                                  '${srv.complimentary ? 'Complimentary' : srv.priceEtb > 0 ? CurrencyFormatter.formatEtb(srv.priceEtb) : 'À La Carte'}',
                                  style: AppTypography.labelSmall(
                                    color: AppColors.goldHover,
                                  ).copyWith(fontSize: 10.5),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  srv.name,
                                  style: AppTypography.titleLarge()
                                      .copyWith(fontSize: 15),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  srv.schedule,
                                  style: AppTypography.bodyMedium()
                                      .copyWith(fontSize: 11.5),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.sand,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.borderWarm),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            children: _facilityBadges
                .map(
                  (badge) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(badge.icon, size: 15, color: AppColors.goldHover),
                      const SizedBox(width: 5),
                      Text(
                        badge.label,
                        style: AppTypography.labelSmall(
                          color: AppColors.emerald,
                        ).copyWith(fontSize: 11.5, letterSpacing: 0.1),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

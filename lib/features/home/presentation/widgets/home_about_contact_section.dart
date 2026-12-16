import 'package:flutter/material.dart';
import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/data/models/hotel_info.dart';
import 'package:sumeya_hotel_app/features/home/presentation/widgets/home_section_header.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';

/// About Sumeya Hotel and Contact Information sections matching the website footer/contact band.
class HomeAboutContactSection extends StatelessWidget {
  final HotelInfo hotelInfo;
  final VoidCallback onContactActionTap;

  const HomeAboutContactSection({
    super.key,
    required this.hotelInfo,
    required this.onContactActionTap,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width >= 680;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // About the Hotel
        HomeSectionHeader(
          eyebrow: hotelInfo.aboutEyebrow.toUpperCase(),
          title: 'About Sumeya Hotel',
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(color: AppColors.borderWarm),
          ),
          clipBehavior: Clip.antiAlias,
          child: isTablet
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      flex: 5,
                      child: HotelAssetImage(
                        assetPath: AppAssets.reception,
                        height: 290,
                      ),
                    ),
                    Expanded(
                      flex: 6,
                      child: _AboutTextBody(hotelInfo: hotelInfo),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const HotelAssetImage(
                      assetPath: AppAssets.reception,
                      height: 176,
                      width: double.infinity,
                    ),
                    _AboutTextBody(hotelInfo: hotelInfo),
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Contact Information
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.sand,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(color: AppColors.borderWarm),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HomeSectionHeader(
                eyebrow: 'VISIT OR CALL RECEPTION',
                title: 'Contact & Location',
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${hotelInfo.address}. Our multilingual front desk assists in English, Amharic, and Afaan Oromoo.',
                style: AppTypography.bodyMedium(),
              ),
              const SizedBox(height: AppSpacing.md),
              _ContactInfoGrid(hotelInfo: hotelInfo, isTablet: isTablet),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onContactActionTap,
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text('Directions & Inquiry Form'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.emerald,
                    side: const BorderSide(color: AppColors.borderWarm),
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AboutTextBody extends StatelessWidget {
  final HotelInfo hotelInfo;

  const _AboutTextBody({required this.hotelInfo});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hotelInfo.aboutHeading,
            style: AppTypography.titleLarge().copyWith(fontSize: 18.5),
          ),
          const SizedBox(height: 8),
          Text(
            hotelInfo.aboutSummary,
            style: AppTypography.bodyMedium().copyWith(fontSize: 13.5),
          ),
          const SizedBox(height: 12),
          ...hotelInfo.aboutHighlights.map(
            (point) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: AppColors.goldHover,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      point,
                      style: AppTypography.bodyMedium(
                        color: AppColors.emerald,
                      ).copyWith(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactInfoGrid extends StatelessWidget {
  final HotelInfo hotelInfo;
  final bool isTablet;

  const _ContactInfoGrid({
    required this.hotelInfo,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        icon: Icons.phone_outlined,
        label: '24/7 Reception',
        value: hotelInfo.receptionPhone,
      ),
      (
        icon: Icons.explore_outlined,
        label: 'Reservations & Tours',
        value: hotelInfo.toursPhone,
      ),
      (
        icon: Icons.schedule_outlined,
        label: 'Check-In / Check-Out',
        value: '${hotelInfo.checkInTime} / ${hotelInfo.checkOutTime}',
      ),
      (
        icon: Icons.email_outlined,
        label: 'Email',
        value: hotelInfo.email,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isTablet ? 2 : 1,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 66,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.borderWarm),
          ),
          child: Row(
            children: [
              Icon(item.icon, size: 18, color: AppColors.goldHover),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: AppTypography.bodyMedium(
                        color: AppColors.textMuted,
                      ).copyWith(fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      item.value,
                      style: AppTypography.titleMedium(
                        color: AppColors.emerald,
                      ).copyWith(fontSize: 13.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

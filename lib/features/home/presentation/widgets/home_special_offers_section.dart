import 'package:flutter/material.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/data/models/promotional_offer.dart';
import 'package:sumeya_hotel_app/features/home/presentation/widgets/home_section_header.dart';

/// Deep emerald promotional offers showcase featuring direct-booking packages.
class HomeSpecialOffersSection extends StatelessWidget {
  final List<PromotionalOffer> offers;
  final String? appliedPromoCode;
  final ValueChanged<PromotionalOffer> onApplyOfferTap;

  const HomeSpecialOffersSection({
    super.key,
    required this.offers,
    required this.appliedPromoCode,
    required this.onApplyOfferTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.emeraldDeep, AppColors.emerald],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeSectionHeader(
            eyebrow: 'EXCLUSIVE PACKAGES',
            title: 'Special Offers & Savings',
            darkBackground: true,
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 214,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: offers.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
              itemBuilder: (context, index) {
                final offer = offers[index];
                final isApplied = appliedPromoCode == offer.code;
                return Container(
                  width: 296,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(
                      color: isApplied
                          ? AppColors.gold
                          : AppColors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${offer.categoryTag} · Until ${CurrencyFormatter.formatMediumDate(offer.validUntil)}',
                            style: AppTypography.labelSmall(
                              color: AppColors.goldSoft,
                            ).copyWith(fontSize: 10.5, letterSpacing: 0.2),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            offer.title,
                            style: AppTypography.titleLarge(
                              color: AppColors.white,
                            ).copyWith(fontSize: 17),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            offer.description,
                            style: AppTypography.bodyMedium(
                              color: AppColors.white.withValues(alpha: 0.8),
                            ).copyWith(fontSize: 12),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Promo Code',
                                  style: AppTypography.bodyMedium(
                                    color:
                                        AppColors.white.withValues(alpha: 0.65),
                                  ).copyWith(fontSize: 10.5),
                                ),
                                Text(
                                  '${offer.code} (${offer.discountPercent}% OFF)',
                                  style: AppTypography.mono(
                                    color: AppColors.goldLight,
                                  ).copyWith(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () => onApplyOfferTap(offer),
                            style: FilledButton.styleFrom(
                              backgroundColor: isApplied
                                  ? AppColors.success
                                  : AppColors.gold,
                              foregroundColor: AppColors.white,
                              minimumSize: const Size(0, 36),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.radiusSm),
                              ),
                            ),
                            child: Text(
                              isApplied ? 'Applied' : 'Apply',
                              style: AppTypography.labelSmall(
                                color: AppColors.white,
                              ).copyWith(fontSize: 11.5),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

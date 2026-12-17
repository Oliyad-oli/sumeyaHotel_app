import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/features/home/presentation/providers/home_provider.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';
import 'package:go_router/go_router.dart';

/// Reservation handoff sheet shown when tapping "Book Now".
class RoomBookingPreviewSheet {
  RoomBookingPreviewSheet._();

  static void show(
    BuildContext context, {
    required WidgetRef ref,
    required RoomCategory category,
  }) {
    final homeState = ref.read(homeProvider);
    final nights = homeState.nights;
    final roomsCount = homeState.roomsCount;
    final estimatedSubtotal = category.baseRateEtb * nights * roomsCount;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (context) {
        final router = GoRouter.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      child: HotelAssetImage(
                        assetPath: category.imageAsset,
                        width: 68,
                        height: 68,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ready to Reserve',
                            style: AppTypography.labelSmall(
                              color: AppColors.goldHover,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            category.name,
                            style: AppTypography.headlineMedium().copyWith(
                              fontSize: 19,
                            ),
                          ),
                          Text(
                            '${CurrencyFormatter.formatEtb(category.baseRateEtb)} / night',
                            style: AppTypography.mono(color: AppColors.emerald)
                                .copyWith(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.ivory,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: AppColors.borderWarm),
                  ),
                  child: Column(
                    children: [
                      _SummaryRow(
                        label: 'Stay Dates',
                        value:
                            '${CurrencyFormatter.formatShortDate(homeState.checkInDate)} → '
                            '${CurrencyFormatter.formatShortDate(homeState.checkOutDate)}',
                      ),
                      const SizedBox(height: 8),
                      _SummaryRow(
                        label: 'Duration & Rooms',
                        value:
                            '$nights ${nights == 1 ? 'night' : 'nights'} · '
                            '$roomsCount ${roomsCount == 1 ? 'room' : 'rooms'} · '
                            '${homeState.guests} ${homeState.guests == 1 ? 'guest' : 'guests'}',
                      ),
                      const Divider(height: 20, color: AppColors.borderWarm),
                      _SummaryRow(
                        label: 'Estimated Room Subtotal',
                        value: CurrencyFormatter.formatEtb(estimatedSubtotal),
                        emphasize: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Continue to select your stay, enter guest details, and confirm your reservation.',
                  style: AppTypography.bodyMedium().copyWith(fontSize: 12.5),
                ),
                const SizedBox(height: AppSpacing.lg),
                SumeyaPrimaryButton(
                  label: 'Continue to Reservation',
                  backgroundColor: AppColors.emerald,
                  onPressed: () {
                    Navigator.of(context).pop();
                    router.push(AppRoutes.bookingPath(category.id));
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasize;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style:
                AppTypography.bodyMedium(
                  color: emphasize ? AppColors.emerald : AppColors.textMuted,
                ).copyWith(
                  fontSize: 13,
                  fontWeight: emphasize ? FontWeight.w600 : FontWeight.w400,
                ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: emphasize
                ? AppTypography.mono(color: AppColors.goldHover)
                      .copyWith(fontSize: 14.5, fontWeight: FontWeight.w700)
                : AppTypography.titleMedium(color: AppColors.emerald)
                      .copyWith(fontSize: 13),
          ),
        ),
      ],
    );
  }
}

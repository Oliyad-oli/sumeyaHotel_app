import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';
import 'package:sumeya_hotel_app/features/home/presentation/providers/home_provider.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';

/// Interactive bottom sheets used by Home Page controls prior to dedicated
/// future modules (Rooms, Booking, Notifications, Profile).
class HomePreviewSheets {
  HomePreviewSheets._();

  static void showAvailabilityResults(
    BuildContext context, {
    required HomeState state,
  }) {
    final matching = state.availableMatchingRooms;
    final roomsToShow = matching.isNotEmpty ? matching : state.featuredRooms;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.ivory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (context) {
        final router = GoRouter.of(context);
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.88,
          minChildSize: 0.45,
          builder: (context, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Available Rooms',
                  style: AppTypography.headlineMedium(),
                ),
                const SizedBox(height: 4),
                Text(
                  '${CurrencyFormatter.formatShortDate(state.checkInDate)} → '
                  '${CurrencyFormatter.formatShortDate(state.checkOutDate)} · '
                  '${state.nights} ${state.nights == 1 ? 'night' : 'nights'} · '
                  '${state.guests} ${state.guests == 1 ? 'guest' : 'guests'} · '
                  '${state.roomsCount} ${state.roomsCount == 1 ? 'room' : 'rooms'}',
                  style: AppTypography.bodyMedium(),
                ),
                if (matching.isEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.goldPale,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(color: AppColors.goldSoft),
                    ),
                    child: Text(
                      'No single category matches ${state.guests} guests across '
                      '${state.roomsCount} room(s). Showing all room categories below.',
                      style: AppTypography.bodyMedium(
                        color: AppColors.emeraldDeep,
                      ).copyWith(fontSize: 13),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                ...roomsToShow.map((room) {
                  final estimatedTotal =
                      room.baseRateEtb * state.nights * state.roomsCount;
                  return Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(color: AppColors.borderWarm),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                        router.push(AppRoutes.roomDetailsPath(room.id));
                      },
                      child: Row(
                        children: [
                          HotelAssetImage(
                            assetPath: room.imageAsset,
                            width: 104,
                            height: 112,
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    room.name,
                                    style: AppTypography.titleLarge()
                                        .copyWith(fontSize: 15.5),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${room.bedConfig} · Max ${room.maxGuests} guests',
                                    style: AppTypography.bodyMedium()
                                        .copyWith(fontSize: 12),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          CurrencyFormatter.formatEtb(
                                            estimatedTotal,
                                          ),
                                          style: AppTypography.mono(
                                            color: AppColors.emerald,
                                          ).copyWith(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.emeraldSoft,
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.radiusPill,
                                          ),
                                        ),
                                        child: Text(
                                          '${room.availableUnits} ready',
                                          style: AppTypography.labelSmall(
                                            color: AppColors.emerald,
                                          ).copyWith(fontSize: 10.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: AppSpacing.sm),
                SumeyaPrimaryButton(
                  label: 'Close Preview',
                  backgroundColor: AppColors.emerald,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static void showUpcomingModuleNotice(
    BuildContext context, {
    required String title,
    required String message,
    IconData icon = Icons.info_outline_rounded,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.goldPale,
                ),
                child: Icon(icon, color: AppColors.goldHover),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                title,
                style: AppTypography.headlineMedium().copyWith(fontSize: 20),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                style: AppTypography.bodyMedium(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              SumeyaPrimaryButton(
                label: 'Got It',
                backgroundColor: AppColors.emerald,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      },
    );
  }
}

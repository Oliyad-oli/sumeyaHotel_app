import 'package:flutter/material.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/features/home/presentation/widgets/home_section_header.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';

/// Featured Sumeya Hotel room categories section adapting between horizontal
/// mobile cards and a multi-column tablet grid.
class HomeFeaturedRoomsSection extends StatelessWidget {
  final List<RoomCategory> rooms;
  final ValueChanged<RoomCategory> onRoomTap;
  final VoidCallback onSeeAllTap;

  const HomeFeaturedRoomsSection({
    super.key,
    required this.rooms,
    required this.onRoomTap,
    required this.onSeeAllTap,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width >= 680;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          eyebrow: 'COMPLIMENTARY BREAKFAST & WI-FI',
          title: 'Featured Rooms & Suites',
          actionLabel: 'All Rooms',
          onActionTap: onSeeAllTap,
        ),
        const SizedBox(height: AppSpacing.md),
        if (isTablet)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: rooms
                .map(
                  (room) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: room == rooms.last ? 0 : AppSpacing.md,
                      ),
                      child: _FeaturedRoomCard(
                        room: room,
                        onTap: () => onRoomTap(room),
                      ),
                    ),
                  ),
                )
                .toList(),
          )
        else
          SizedBox(
            height: 332,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: rooms.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
              itemBuilder: (context, index) {
                final room = rooms[index];
                return SizedBox(
                  width: 274,
                  child: _FeaturedRoomCard(
                    room: room,
                    onTap: () => onRoomTap(room),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _FeaturedRoomCard extends StatelessWidget {
  final RoomCategory room;
  final VoidCallback onTap;

  const _FeaturedRoomCard({
    required this.room,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.borderWarm),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  HotelAssetImage(
                    assetPath: room.imageAsset,
                    height: 152,
                    width: double.infinity,
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldDeep.withValues(alpha: 0.85),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusPill),
                      ),
                      child: Text(
                        '${room.availableUnits} ready today',
                        style: AppTypography.labelSmall(
                          color: AppColors.goldLight,
                        ).copyWith(fontSize: 10.5),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${room.bedConfig} · ${room.sizeSqm} sqm · Max ${room.maxGuests}',
                      style: AppTypography.bodyMedium(
                        color: AppColors.textMuted,
                      ).copyWith(fontSize: 11.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      room.name,
                      style: AppTypography.titleLarge().copyWith(fontSize: 17),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      room.tagline,
                      style: AppTypography.bodyMedium().copyWith(fontSize: 12.5),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColors.borderWarm),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: RichText(
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: CurrencyFormatter.formatEtb(
                                    room.baseRateEtb,
                                  ),
                                  style: AppTypography.mono(
                                    color: AppColors.emerald,
                                  ).copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(
                                  text: ' / night',
                                  style: AppTypography.bodyMedium(
                                    color: AppColors.textMuted,
                                  ).copyWith(fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.emerald,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusSm),
                          ),
                          child: Text(
                            'View',
                            style: AppTypography.labelSmall(
                              color: AppColors.white,
                            ).copyWith(fontSize: 11.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

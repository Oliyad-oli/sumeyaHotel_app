import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/data/models/room_unit.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/providers/rooms_provider.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/widgets/room_booking_preview_sheet.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';

/// Module 3: Detailed Room view with interactive image gallery, specifications,
/// facilities, live unit availability breakdown, and sticky Book Now bar.
class RoomDetailsScreen extends ConsumerStatefulWidget {
  final String categoryId;

  const RoomDetailsScreen({
    super.key,
    required this.categoryId,
  });

  @override
  ConsumerState<RoomDetailsScreen> createState() => _RoomDetailsScreenState();
}

class _RoomDetailsScreenState extends ConsumerState<RoomDetailsScreen> {
  late final PageController _galleryController;
  int _activePhotoIndex = 0;

  @override
  void initState() {
    super.initState();
    _galleryController = PageController();
  }

  @override
  void dispose() {
    _galleryController.dispose();
    super.dispose();
  }

  void _selectPhoto(int index) {
    _galleryController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final roomsState = ref.watch(roomsProvider);
    RoomCategory? category;
    for (final cat in roomsState.allCategories) {
      if (cat.id == widget.categoryId) {
        category = cat;
        break;
      }
    }

    if (category == null) {
      return Scaffold(
        backgroundColor: AppColors.ivory,
        appBar: AppBar(title: const Text('Room Details')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Room category not found',
                  style: AppTypography.headlineMedium(),
                ),
                const SizedBox(height: AppSpacing.md),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: SumeyaPrimaryButton(
                    label: 'Go Back',
                    backgroundColor: AppColors.emerald,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final gallery = category.effectiveGallery;
    final units = roomsState.unitsForCategory(category.id);
    final availableCount = roomsState.availableCountFor(category.id);

    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 880),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Interactive Image Gallery
                        _GalleryHero(
                          gallery: gallery,
                          controller: _galleryController,
                          activeIndex: _activePhotoIndex,
                          onPageChanged: (index) =>
                              setState(() => _activePhotoIndex = index),
                          onSelectThumbnail: _selectPhoto,
                        ),

                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.md + 2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Availability & Category Tagline
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _AvailabilityPill(
                                    availableCount: availableCount,
                                    totalCount: units.length,
                                  ),
                                  if (category.balconyIncluded)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.goldPale,
                                        borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusPill,
                                        ),
                                      ),
                                      child: Text(
                                        'Balcony Available',
                                        style: AppTypography.labelSmall(
                                          color: AppColors.goldHover,
                                        ).copyWith(fontSize: 11),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              Text(
                                category.name,
                                style: AppTypography.displayLarge().copyWith(
                                  fontSize: 28,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                category.tagline,
                                style: AppTypography.bodyLarge(
                                  color: AppColors.slateMuted,
                                ).copyWith(fontSize: 15),
                              ),
                              const SizedBox(height: AppSpacing.lg),

                              // Specifications Grid
                              _SpecsGrid(category: category),
                              const SizedBox(height: AppSpacing.lg),

                              // Overview Description
                              Text(
                                'Room Overview',
                                style: AppTypography.titleLarge(),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                category.description,
                                style: AppTypography.bodyLarge().copyWith(
                                  fontSize: 14.5,
                                  color: AppColors.slateMuted,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),

                              // Facilities & Amenities
                              Text(
                                'Included Facilities & Amenities',
                                style: AppTypography.titleLarge(),
                              ),
                              const SizedBox(height: 12),
                              _AmenitiesSection(amenities: category.amenities),
                              const SizedBox(height: AppSpacing.lg),

                              // Individual Room Units Availability
                              Text(
                                'Room Units & Availability Status',
                                style: AppTypography.titleLarge(),
                              ),
                              const SizedBox(height: 12),
                              _UnitsAvailabilityList(units: units),
                              const SizedBox(height: AppSpacing.lg),

                              // Policies Card
                              const _StayPoliciesCard(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Sticky Bottom Bar with Price & Book Now CTA
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md + 2,
                12,
                AppSpacing.md + 2,
                12,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                border: const Border(
                  top: BorderSide(color: AppColors.borderWarm),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.emeraldDeep.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 880),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                CurrencyFormatter.formatEtb(
                                  category.baseRateEtb,
                                ),
                                style: AppTypography.mono(
                                  color: AppColors.emerald,
                                ).copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'per night · breakfast included',
                                style: AppTypography.bodyMedium(
                                  color: AppColors.textMuted,
                                ).copyWith(fontSize: 11.5),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 168,
                          child: SumeyaPrimaryButton(
                            label: 'Book Now',
                            backgroundColor: AppColors.gold,
                            trailingIcon: Icons.calendar_today_rounded,
                            onPressed: () => RoomBookingPreviewSheet.show(
                              context,
                              ref: ref,
                              category: category!,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GalleryHero extends StatelessWidget {
  final List<String> gallery;
  final PageController controller;
  final int activeIndex;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onSelectThumbnail;

  const _GalleryHero({
    required this.gallery,
    required this.controller,
    required this.activeIndex,
    required this.onPageChanged,
    required this.onSelectThumbnail,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            SizedBox(
              height: 276,
              width: double.infinity,
              child: PageView.builder(
                controller: controller,
                itemCount: gallery.length,
                onPageChanged: onPageChanged,
                itemBuilder: (context, index) {
                  return HotelAssetImage(
                    assetPath: gallery[index],
                    width: double.infinity,
                    height: 276,
                  );
                },
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: Material(
                color: AppColors.emeraldDeep.withValues(alpha: 0.78),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.white,
                  ),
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
                  color: AppColors.emeraldDeep.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  '${activeIndex + 1} / ${gallery.length}',
                  style: AppTypography.mono(color: AppColors.white).copyWith(
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (gallery.length > 1)
          Container(
            height: 76,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 10,
            ),
            color: AppColors.white,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: gallery.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final isSelected = index == activeIndex;
                return GestureDetector(
                  onTap: () => onSelectThumbnail(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 78,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      border: Border.all(
                        color: isSelected ? AppColors.gold : AppColors.borderWarm,
                        width: isSelected ? 2.5 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Opacity(
                      opacity: isSelected ? 1.0 : 0.68,
                      child: HotelAssetImage(assetPath: gallery[index]),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _AvailabilityPill extends StatelessWidget {
  final int availableCount;
  final int totalCount;

  const _AvailabilityPill({
    required this.availableCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = availableCount > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isAvailable
            ? AppColors.emeraldSoft
            : AppColors.crimson.withValues(alpha: 0.12),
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
              color: isAvailable ? AppColors.success : AppColors.crimson,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            isAvailable
                ? '$availableCount of $totalCount units available'
                : 'Currently occupied / reserved',
            style: AppTypography.labelSmall(
              color: isAvailable ? AppColors.emerald : AppColors.crimson,
            ).copyWith(fontSize: 11.5, letterSpacing: 0.1),
          ),
        ],
      ),
    );
  }
}

class _SpecsGrid extends StatelessWidget {
  final RoomCategory category;

  const _SpecsGrid({required this.category});

  @override
  Widget build(BuildContext context) {
    final specs = [
      (
        icon: Icons.king_bed_outlined,
        label: 'Bed Type',
        value: category.bedConfig,
      ),
      (
        icon: Icons.people_outline_rounded,
        label: 'Guest Capacity',
        value:
            'Up to ${category.maxGuests} ${category.maxGuests == 1 ? 'Guest' : 'Guests'}',
      ),
      (
        icon: Icons.square_foot_rounded,
        label: 'Floor Area',
        value: '${category.sizeSqm} sqm',
      ),
      (
        icon: Icons.balcony_outlined,
        label: 'Balcony',
        value: category.balconyIncluded ? 'Included' : 'Courtyard Window',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: specs.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 82,
      ),
      itemBuilder: (context, index) {
        final spec = specs[index];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.borderWarm),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.goldPale,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(spec.icon, size: 18, color: AppColors.goldHover),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      spec.label,
                      style: AppTypography.bodyMedium(
                        color: AppColors.textMuted,
                      ).copyWith(fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      spec.value,
                      style: AppTypography.titleMedium(
                        color: AppColors.emerald,
                      ).copyWith(fontSize: 12.5, height: 1.2),
                      maxLines: 2,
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

class _AmenitiesSection extends StatelessWidget {
  final List<String> amenities;

  const _AmenitiesSection({required this.amenities});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        children: amenities
            .map(
              (item) => SizedBox(
                width: 164,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 16,
                      color: AppColors.goldHover,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item,
                        style: AppTypography.bodyMedium(
                          color: AppColors.emerald,
                        ).copyWith(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _UnitsAvailabilityList extends StatelessWidget {
  final List<RoomUnit> units;

  const _UnitsAvailabilityList({required this.units});

  Color _statusColor(RoomUnitStatus status) {
    switch (status) {
      case RoomUnitStatus.available:
        return AppColors.success;
      case RoomUnitStatus.occupied:
        return AppColors.error;
      case RoomUnitStatus.reserved:
        return AppColors.warning;
      case RoomUnitStatus.cleaning:
        return AppColors.slateMuted;
      case RoomUnitStatus.maintenance:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Column(
        children: units.asMap().entries.map((entry) {
          final index = entry.key;
          final unit = entry.value;
          final statusColor = _statusColor(unit.status);
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              border: index == units.length - 1
                  ? null
                  : const Border(
                      bottom: BorderSide(color: AppColors.borderWarm),
                    ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.sand,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Text(
                    'Room ${unit.roomNumber}',
                    style: AppTypography.mono(
                      color: AppColors.emerald,
                    ).copyWith(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Floor ${unit.floor} · ${unit.hasBalcony ? 'With Balcony' : 'Standard Window'}',
                    style: AppTypography.bodyMedium().copyWith(fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    unit.status.label,
                    style: AppTypography.labelSmall(
                      color: statusColor,
                    ).copyWith(fontSize: 11, letterSpacing: 0.1),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _StayPoliciesCard extends StatelessWidget {
  const _StayPoliciesCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stay Policies',
            style: AppTypography.titleMedium(color: AppColors.emerald),
          ),
          const SizedBox(height: 6),
          Text(
            '• Check-in: 2:00 PM · Check-out: 11:00 AM\n'
            '• 100% Smoke-Free indoor property\n'
            '• Complimentary morning breakfast & gated parking included',
            style: AppTypography.bodyMedium().copyWith(fontSize: 13),
          ),
        ],
      ),
    );
  }
}

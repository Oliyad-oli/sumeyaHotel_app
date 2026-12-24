import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/providers/rooms_provider.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/widgets/room_booking_preview_sheet.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/widgets/room_category_card.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/widgets/rooms_filter_bar.dart';
import 'package:sumeya_hotel_app/shared/widgets/animated_reveal.dart';

/// Reusable Rooms catalog view embedded inside HomeScreen's Rooms tab and
/// standalone [RoomsScreen] route.
class RoomsFeedView extends ConsumerWidget {
  const RoomsFeedView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(roomsProvider);
    final notifier = ref.read(roomsProvider.notifier);
    final categories = state.filteredCategories;
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ACCOMMODATIONS · CHECK-IN 2:00 PM / OUT 11:00 AM',
                style: AppTypography.labelSmall(
                  color: AppColors.goldHover,
                ).copyWith(letterSpacing: 0.6),
              ),
              const SizedBox(height: 4),
              Text(
                'Rooms & Executive Suites',
                style: AppTypography.headlineLarge(),
              ),
              const SizedBox(height: 6),
              Text(
                'Every category features private bathrooms, complimentary Ethiopian breakfast, high-speed Wi-Fi, and 100% smoke-free indoor air.',
                style: AppTypography.bodyMedium(),
              ),
              const SizedBox(height: AppSpacing.md),

              RoomsFilterBar(
                state: state,
                onSearchChanged: notifier.setSearchQuery,
                onGuestFilterChanged: notifier.setGuestFilter,
                onToggleBalcony: notifier.toggleBalconyOnly,
                onToggleAvailable: notifier.toggleAvailableOnly,
                onSortChanged: notifier.setSortOption,
                onResetFilters: notifier.resetFilters,
              ),
              const SizedBox(height: AppSpacing.lg),

              if (categories.isEmpty)
                _EmptyRoomsState(onReset: notifier.resetFilters)
              else if (isWide)
                Column(
                  children: [
                    for (var i = 0; i < categories.length; i += 2)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: i + 2 < categories.length ? AppSpacing.md : 0,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: RoomCategoryCard(
                                category: categories[i],
                                availableUnitsCount:
                                    state.availableCountFor(categories[i].id),
                                totalUnitsCount:
                                    state.unitsForCategory(categories[i].id).length,
                                onViewDetailsTap: () => context.push(
                                  AppRoutes.roomDetailsPath(categories[i].id),
                                ),
                                onBookNowTap: () => RoomBookingPreviewSheet.show(
                                  context,
                                  ref: ref,
                                  category: categories[i],
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            if (i + 1 < categories.length)
                              Expanded(
                                child: RoomCategoryCard(
                                  category: categories[i + 1],
                                  availableUnitsCount: state.availableCountFor(
                                    categories[i + 1].id,
                                  ),
                                  totalUnitsCount: state
                                      .unitsForCategory(categories[i + 1].id)
                                      .length,
                                  onViewDetailsTap: () => context.push(
                                    AppRoutes.roomDetailsPath(
                                      categories[i + 1].id,
                                    ),
                                  ),
                                  onBookNowTap: () =>
                                      RoomBookingPreviewSheet.show(
                                    context,
                                    ref: ref,
                                    category: categories[i + 1],
                                  ),
                                ),
                              )
                            else
                              const Expanded(child: SizedBox.shrink()),
                          ],
                        ),
                      ),
                  ],
                )
              else
                Column(
                  children: [
                    for (var i = 0; i < categories.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: AnimatedReveal(
                          delay: Duration(milliseconds: 60 * i),
                          child: RoomCategoryCard(
                            category: categories[i],
                            availableUnitsCount: state.availableCountFor(categories[i].id),
                            totalUnitsCount: state.unitsForCategory(categories[i].id).length,
                            onViewDetailsTap: () => context.push(AppRoutes.roomDetailsPath(categories[i].id)),
                            onBookNowTap: () => RoomBookingPreviewSheet.show(
                              context,
                              ref: ref,
                              category: categories[i],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Standalone route screen for browsing rooms directly via `/rooms`.
class RoomsScreen extends StatelessWidget {
  const RoomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: const Text('Rooms & Suites'),
      ),
      body: const SafeArea(
        child: RoomsFeedView(),
      ),
    );
  }
}

class _EmptyRoomsState extends StatelessWidget {
  final VoidCallback onReset;

  const _EmptyRoomsState({required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.goldPale,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.king_bed_outlined,
              color: AppColors.goldHover,
              size: 28,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No matching rooms found',
            style: AppTypography.headlineMedium(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Try clearing your search query or adjusting the guest capacity and balcony filters.',
            style: AppTypography.bodyMedium(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: SumeyaPrimaryButton(
              label: 'Reset Filters',
              backgroundColor: AppColors.emerald,
              onPressed: onReset,
            ),
          ),
        ],
      ),
    );
  }
}

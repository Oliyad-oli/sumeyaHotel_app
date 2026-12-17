import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_logo.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';
import 'package:sumeya_hotel_app/features/home/presentation/providers/home_provider.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/screens/rooms_screen.dart';
import 'package:sumeya_hotel_app/features/home/presentation/widgets/home_about_contact_section.dart';
import 'package:sumeya_hotel_app/features/home/presentation/widgets/home_featured_rooms_section.dart';
import 'package:sumeya_hotel_app/features/home/presentation/widgets/home_header.dart';
import 'package:sumeya_hotel_app/features/home/presentation/widgets/home_hero_banner.dart';
import 'package:sumeya_hotel_app/features/home/presentation/widgets/home_preview_sheets.dart';
import 'package:sumeya_hotel_app/features/home/presentation/widgets/home_restaurant_preview_section.dart';
import 'package:sumeya_hotel_app/features/home/presentation/widgets/home_room_search_card.dart';
import 'package:sumeya_hotel_app/features/home/presentation/widgets/home_services_section.dart';
import 'package:sumeya_hotel_app/features/home/presentation/widgets/home_special_offers_section.dart';

/// Module 2: Premium Sumeya Hotel Home Page with interactive room search,
/// featured categories, services, offers, restaurant preview, about, contact,
/// and Material 3 bottom navigation.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeProvider);
    final notifier = ref.read(homeProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            HomeHeader(
              onNotificationsTap: () => HomePreviewSheets.showUpcomingModuleNotice(
                context,
                title: 'Notifications',
                message:
                    'Booking confirmations, payment receipts, and service updates will appear here in Module 9.',
                icon: Icons.notifications_active_outlined,
              ),
              onProfileTap: () => HomePreviewSheets.showUpcomingModuleNotice(
                context,
                title: 'Guest & Staff Account',
                message:
                    'Sign in, role selection (Customer, Admin, Cashier, Manager), and profile management arrive in Modules 5 & 6.',
                icon: Icons.person_outline_rounded,
              ),
            ),
            Expanded(
              child: switch (state.selectedNavIndex) {
                0 => _HomeFeedBody(state: state, notifier: notifier),
                1 => const RoomsFeedView(),
                _ => _ModuleTabPlaceholder(
                    selectedIndex: state.selectedNavIndex,
                    onReturnHome: () => notifier.setNavIndex(0),
                  ),
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.selectedNavIndex,
        onDestinationSelected: notifier.setNavIndex,
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.goldPale,
        surfaceTintColor: Colors.transparent,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.emerald),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.king_bed_outlined),
            selectedIcon:
                Icon(Icons.king_bed_rounded, color: AppColors.emerald),
            label: 'Rooms',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon:
                Icon(Icons.calendar_month_rounded, color: AppColors.emerald),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.room_service_outlined),
            selectedIcon:
                Icon(Icons.room_service_rounded, color: AppColors.emerald),
            label: 'Services',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon:
                Icon(Icons.person_rounded, color: AppColors.emerald),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _HomeFeedBody extends StatelessWidget {
  final HomeState state;
  final HomeNotifier notifier;

  const _HomeFeedBody({
    required this.state,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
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
              HomeHeroBanner(
                hotelInfo: state.hotelInfo,
                onBookNowTap: () => HomePreviewSheets.showAvailabilityResults(
                  context,
                  state: state,
                ),
                onExploreRoomsTap: () => notifier.setNavIndex(1),
              ),
              const SizedBox(height: AppSpacing.lg),
              HomeRoomSearchCard(
                checkInDate: state.checkInDate,
                checkOutDate: state.checkOutDate,
                nights: state.nights,
                guests: state.guests,
                roomsCount: state.roomsCount,
                onCheckInSelected: notifier.setCheckIn,
                onCheckOutSelected: notifier.setCheckOut,
                onIncrementGuests: notifier.incrementGuests,
                onDecrementGuests: notifier.decrementGuests,
                onIncrementRooms: notifier.incrementRooms,
                onDecrementRooms: notifier.decrementRooms,
                onSearchTap: () => HomePreviewSheets.showAvailabilityResults(
                  context,
                  state: state,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              HomeFeaturedRoomsSection(
                rooms: state.featuredRooms,
                onRoomTap: (room) =>
                    context.push(AppRoutes.roomDetailsPath(room.id)),
                onSeeAllTap: () => notifier.setNavIndex(1),
              ),
              const SizedBox(height: AppSpacing.xl),
              HomeServicesSection(
                services: state.popularServices,
                onServiceTap: (srv) => HomePreviewSheets.showUpcomingModuleNotice(
                  context,
                  title: srv.name,
                  message: '${srv.description}\n\nSchedule: ${srv.schedule}',
                  icon: Icons.room_service_outlined,
                ),
                onViewAllTap: () => notifier.setNavIndex(3),
              ),
              const SizedBox(height: AppSpacing.xl),
              HomeSpecialOffersSection(
                offers: state.specialOffers,
                appliedPromoCode: state.appliedPromoCode,
                onApplyOfferTap: (offer) {
                  notifier.applyPromoCode(offer.code);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Promo code ${offer.code} (${offer.discountPercent}% OFF) selected for your stay.',
                      ),
                      backgroundColor: AppColors.emerald,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              HomeRestaurantPreviewSection(
                menuItems: state.restaurantPreview,
                onExploreMenuTap: () =>
                    HomePreviewSheets.showUpcomingModuleNotice(
                  context,
                  title: 'Restaurant & Dining',
                  message:
                      'Full menu categories, item details, and room service ordering will arrive in Module 8.',
                  icon: Icons.restaurant_menu_rounded,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              HomeAboutContactSection(
                hotelInfo: state.hotelInfo,
                onContactActionTap: () =>
                    HomePreviewSheets.showUpcomingModuleNotice(
                  context,
                  title: 'Contact & Directions',
                  message:
                      'Interactive hotel location details, inquiry form, and policies arrive in Module 13.',
                  icon: Icons.location_on_outlined,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleTabPlaceholder extends StatelessWidget {
  final int selectedIndex;
  final VoidCallback onReturnHome;

  const _ModuleTabPlaceholder({
    required this.selectedIndex,
    required this.onReturnHome,
  });

  static const Map<int, ({String title, String module})> _tabMeta = {
    1: (title: 'Rooms & Room Details', module: 'Module 3'),
    2: (title: 'Booking & Reservations', module: 'Module 4'),
    3: (title: 'Hotel Services', module: 'Module 7'),
    4: (title: 'Customer Profile', module: 'Module 6'),
  };

  @override
  Widget build(BuildContext context) {
    final meta =
        _tabMeta[selectedIndex] ?? (title: 'Upcoming Feature', module: 'Next');

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              border: Border.all(color: AppColors.borderWarm),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SumeyaLogo(size: 64),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.goldPale,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    meta.module.toUpperCase(),
                    style: AppTypography.labelSmall(color: AppColors.goldHover),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm + 4),
                Text(
                  meta.title,
                  style: AppTypography.headlineMedium(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'This section will be implemented in ${meta.module} after Module 2 (Home Page) is approved.',
                  style: AppTypography.bodyMedium(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                SumeyaPrimaryButton(
                  label: 'Back to Home',
                  backgroundColor: AppColors.emerald,
                  trailingIcon: Icons.home_outlined,
                  onPressed: onReturnHome,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

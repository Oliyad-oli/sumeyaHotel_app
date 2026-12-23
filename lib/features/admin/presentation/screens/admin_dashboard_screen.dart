import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/providers/admin_provider.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_bookings_tab.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_customers_tab.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_employees_tab.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_overview_tab.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_reports_tab.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_rooms_tab.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_services_tab.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_settings_tab.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/providers/authentication_provider.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/providers/bookings_provider.dart';

/// Module 10: Complete Sumeya Hotel Admin Dashboard.
class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  static const _tabs = <({String label, IconData icon})>[
    (label: 'Overview', icon: Icons.dashboard_outlined),
    (label: 'Rooms', icon: Icons.king_bed_outlined),
    (label: 'Bookings', icon: Icons.calendar_month_outlined),
    (label: 'Customers', icon: Icons.people_outline_rounded),
    (label: 'Employees', icon: Icons.badge_outlined),
    (label: 'Services', icon: Icons.room_service_outlined),
    (label: 'Reports', icon: Icons.bar_chart_rounded),
    (label: 'Settings', icon: Icons.settings_outlined),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(adminProvider.notifier).loadRemoteData();
      ref.read(bookingsProvider.notifier).loadRemoteBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedTab = ref.watch(adminProvider.select((s) => s.selectedTab));
    final notifier = ref.read(adminProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Admin Dashboard', style: AppTypography.titleLarge()),
            Text(
              'Sumeya Hotel Operations',
              style: AppTypography.labelSmall(color: AppColors.goldHover),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.read(adminProvider.notifier).loadRemoteData();
              ref.read(bookingsProvider.notifier).loadRemoteBookings();
            },
          ),
          IconButton(
            tooltip: 'Back to Hotel App',
            icon: const Icon(Icons.home_outlined),
            onPressed: () => context.go(AppRoutes.home),
          ),
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await ref.read(authenticationProvider.notifier).logout();
              if (context.mounted) context.go(AppRoutes.auth);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: null,
              foregroundDecoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.borderWarm),
                ),
              ),
              child: SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _tabs.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final tab = _tabs[index];
                    final selected = index == selectedTab;
                    return ChoiceChip(
                      avatar: Icon(
                        tab.icon,
                        size: 16,
                        color: selected
                            ? AppColors.emerald
                            : AppColors.slateMuted,
                      ),
                      label: Text(
                        tab.label,
                        style: AppTypography.labelLarge(
                          color: selected
                              ? AppColors.emerald
                              : AppColors.slateMuted,
                        ).copyWith(fontSize: 13),
                      ),
                      selected: selected,
                      selectedColor: AppColors.goldPale,
                      backgroundColor: AppColors.ivory,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                      side: BorderSide(
                        color: selected
                            ? AppColors.gold
                            : AppColors.borderWarm,
                        width: selected ? 1.5 : 1,
                      ),
                      onSelected: (_) => notifier.setTab(index),
                    );
                  },
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await ref.read(adminProvider.notifier).loadRemoteData();
                  await ref.read(bookingsProvider.notifier).loadRemoteBookings();
                },
                child: switch (selectedTab) {
                  0 => AdminOverviewTab(onNavigateToTab: notifier.setTab),
                  1 => const AdminRoomsTab(),
                  2 => const AdminBookingsTab(),
                  3 => const AdminCustomersTab(),
                  4 => const AdminEmployeesTab(),
                  5 => const AdminServicesTab(),
                  6 => const AdminReportsTab(),
                  7 => const AdminSettingsTab(),
                  _ => AdminOverviewTab(onNavigateToTab: notifier.setTab),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

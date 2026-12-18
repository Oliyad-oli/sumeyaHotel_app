import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/data/models/admin_models.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/models/service_request.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/providers/admin_provider.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_shared_widgets.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/providers/bookings_provider.dart';
import 'package:sumeya_hotel_app/features/services/presentation/providers/services_provider.dart';

/// Admin overview KPIs, room status summary, quick actions, and recent activity.
class AdminOverviewTab extends ConsumerWidget {
  final ValueChanged<int> onNavigateToTab;

  const AdminOverviewTab({required this.onNavigateToTab, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(adminProvider);
    final liveBookings = ref.watch(bookingsProvider).bookings;
    final bookings = admin.mergedBookings(liveBookings);
    final requests = ref.watch(servicesProvider).requests;

    final revenue = bookings
        .where((b) => b.status != BookingStatus.cancelled)
        .fold<double>(0, (sum, item) => sum + item.totalAmountEtb);
    final activeCustomers = admin.customers
        .where((item) => item.status == AdminCustomerStatus.active)
        .length;
    final activeEmployees = admin.employees.where((item) => item.active).length;
    final totalRooms = admin.rooms.isEmpty ? 1 : admin.rooms.length;

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminSectionHeader(
            title: 'Hotel Overview',
            subtitle:
                '${admin.settings.hotelName} · Local frontend demonstration data',
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              AdminMetricCard(
                'Total Rooms',
                '${admin.rooms.length}',
                Icons.hotel_outlined,
                accentColor: AppColors.emerald,
              ),
              AdminMetricCard(
                'Available Rooms',
                '${admin.availableRooms}',
                Icons.check_circle_outline_rounded,
                accentColor: AppColors.success,
              ),
              AdminMetricCard(
                'Occupied Rooms',
                '${admin.occupiedRooms}',
                Icons.bed_outlined,
                accentColor: AppColors.goldHover,
              ),
              AdminMetricCard(
                'Reserved Rooms',
                '${admin.reservedRooms}',
                Icons.event_available_outlined,
                accentColor: AppColors.info,
              ),
              AdminMetricCard(
                'Occupancy Rate',
                '${admin.occupancyPercent}%',
                Icons.pie_chart_outline_rounded,
                accentColor: AppColors.emerald,
              ),
              AdminMetricCard(
                'Total Bookings',
                '${bookings.length}',
                Icons.calendar_month_outlined,
                accentColor: AppColors.goldHover,
              ),
              AdminMetricCard(
                'Customers',
                '${admin.customers.length}',
                Icons.people_outline_rounded,
                subtitle: '$activeCustomers active',
                accentColor: AppColors.emerald,
              ),
              AdminMetricCard(
                'Employees',
                '${admin.employees.length}',
                Icons.badge_outlined,
                subtitle: '$activeEmployees active',
                accentColor: AppColors.info,
              ),
              AdminMetricCard(
                'Revenue Overview',
                CurrencyFormatter.formatEtb(revenue),
                Icons.payments_outlined,
                subtitle: 'Excl. cancelled',
                accentColor: AppColors.goldHover,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Occupancy Statistics',
            Column(
              children: [
                AdminBarRow(
                  label: 'Available',
                  valueLabel: '${admin.availableRooms} rooms',
                  fraction: admin.availableRooms / totalRooms,
                  color: AppColors.success,
                ),
                AdminBarRow(
                  label: 'Occupied',
                  valueLabel: '${admin.occupiedRooms} rooms',
                  fraction: admin.occupiedRooms / totalRooms,
                  color: AppColors.goldHover,
                ),
                AdminBarRow(
                  label: 'Reserved',
                  valueLabel: '${admin.reservedRooms} rooms',
                  fraction: admin.reservedRooms / totalRooms,
                  color: AppColors.info,
                ),
                AdminBarRow(
                  label: 'Cleaning / Maintenance',
                  valueLabel:
                      '${admin.cleaningRooms + admin.maintenanceRooms} rooms',
                  fraction:
                      (admin.cleaningRooms + admin.maintenanceRooms) /
                      totalRooms,
                  color: AppColors.warning,
                ),
              ],
            ),
            trailing: TextButton(
              onPressed: () => onNavigateToTab(6),
              child: const Text('Full Reports'),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Quick Actions',
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _QuickActionButton(
                  label: 'Manage Rooms',
                  icon: Icons.king_bed_outlined,
                  onPressed: () => onNavigateToTab(1),
                ),
                _QuickActionButton(
                  label: 'Manage Bookings',
                  icon: Icons.calendar_month_outlined,
                  onPressed: () => onNavigateToTab(2),
                ),
                _QuickActionButton(
                  label: 'Manage Staff',
                  icon: Icons.badge_outlined,
                  onPressed: () => onNavigateToTab(4),
                ),
                _QuickActionButton(
                  label: 'Manage Services',
                  icon: Icons.room_service_outlined,
                  onPressed: () => onNavigateToTab(5),
                ),
                _QuickActionButton(
                  label: 'View Reports',
                  icon: Icons.bar_chart_rounded,
                  onPressed: () => onNavigateToTab(6),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Recent Hotel Activity',
            _RecentActivity(bookings: bookings, requests: requests),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _QuickActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        foregroundColor: AppColors.emerald,
        side: const BorderSide(color: AppColors.borderWarm),
      ),
      icon: Icon(icon, size: 18, color: AppColors.goldHover),
      label: Text(label, style: AppTypography.labelLarge(color: AppColors.emerald)),
    );
  }
}

class _RecentActivity extends StatelessWidget {
  final List<Booking> bookings;
  final List<ServiceRequest> requests;

  const _RecentActivity({required this.bookings, required this.requests});

  @override
  Widget build(BuildContext context) {
    final entries = <({String title, String subtitle, IconData icon})>[
      for (final booking in bookings.take(4))
        (
          title: 'Reservation ${booking.reference}',
          subtitle:
              '${booking.guestName} · Room ${booking.roomNumber} · ${booking.status.name}',
          icon: Icons.calendar_today_outlined,
        ),
      for (final request in requests.take(2))
        (
          title: 'Service request ${request.reference}',
          subtitle: '${request.serviceName} · ${request.guestName}',
          icon: Icons.room_service_outlined,
        ),
      (
        title: 'Front desk shift active',
        subtitle: 'Reception team logged in at Sumeya Hotel.',
        icon: Icons.history_toggle_off_rounded,
      ),
    ];

    if (entries.isEmpty) {
      return const AdminEmptyState('No recent activity yet.');
    }
    return Column(
      children: [
        for (final entry in entries)
          AdminRecordCard(
            entry.title,
            entry.subtitle,
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            leading: Icon(entry.icon, color: AppColors.goldHover),
          ),
      ],
    );
  }
}

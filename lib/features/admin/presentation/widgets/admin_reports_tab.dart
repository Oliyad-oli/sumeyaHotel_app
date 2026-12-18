import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/data/models/admin_models.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/providers/admin_provider.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_shared_widgets.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/providers/bookings_provider.dart';

/// Module 10G: Revenue overview, booking reports, occupancy & customer stats.
class AdminReportsTab extends ConsumerWidget {
  const AdminReportsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(adminProvider);
    final liveBookings = ref.watch(bookingsProvider).bookings;
    final bookings = admin.mergedBookings(liveBookings);

    final activeBookings =
        bookings.where((b) => b.status != BookingStatus.cancelled).toList();
    final totalRevenue = activeBookings.fold<double>(
      0,
      (sum, item) => sum + item.totalAmountEtb,
    );
    final avgBooking =
        activeBookings.isEmpty ? 0.0 : totalRevenue / activeBookings.length;

    final nightlyCapacity = admin.rooms.fold<double>(0, (sum, room) {
      final category = admin.categoryFor(room.categoryId);
      return sum + (category?.baseRateEtb ?? 0);
    });

    final confirmedCount =
        bookings.where((b) => b.status == BookingStatus.confirmed).length;
    final checkedInCount =
        bookings.where((b) => b.status == BookingStatus.checkedIn).length;
    final checkedOutCount =
        bookings.where((b) => b.status == BookingStatus.checkedOut).length;
    final cancelledCount =
        bookings.where((b) => b.status == BookingStatus.cancelled).length;

    final totalRooms = admin.rooms.isEmpty ? 1 : admin.rooms.length;
    final totalBookings = bookings.isEmpty ? 1 : bookings.length;
    final maxRevenue = totalRevenue <= 0 ? 1.0 : totalRevenue;

    final activeCustomers = admin.customers
        .where((c) => c.status == AdminCustomerStatus.active)
        .length;
    final inactiveCustomers = admin.customers.length - activeCustomers;
    final totalCustomers = admin.customers.isEmpty ? 1 : admin.customers.length;

    final nationalityCounts = <String, int>{};
    for (final customer in admin.customers) {
      nationalityCounts[customer.nationality] =
          (nationalityCounts[customer.nationality] ?? 0) + 1;
    }

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminSectionHeader(
            title: 'Reports & Analytics',
            subtitle: 'Live summaries calculated from local hotel demo data',
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              AdminMetricCard(
                'Total Revenue',
                CurrencyFormatter.formatEtb(totalRevenue),
                Icons.payments_outlined,
                subtitle: '${activeBookings.length} active bookings',
                accentColor: AppColors.goldHover,
              ),
              AdminMetricCard(
                'Avg. Booking Value',
                CurrencyFormatter.formatEtb(avgBooking),
                Icons.receipt_long_outlined,
                accentColor: AppColors.emerald,
              ),
              AdminMetricCard(
                'Nightly Capacity',
                CurrencyFormatter.formatEtb(nightlyCapacity),
                Icons.hotel_outlined,
                subtitle: '${admin.rooms.length} room units',
                accentColor: AppColors.info,
              ),
              AdminMetricCard(
                'Occupancy Rate',
                '${admin.occupancyPercent}%',
                Icons.pie_chart_outline_rounded,
                subtitle: '${admin.occupiedRooms} occupied',
                accentColor: AppColors.emerald,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Room Occupancy Report',
            Column(
              children: [
                AdminBarRow(
                  label: 'Available',
                  valueLabel:
                      '${admin.availableRooms} (${((admin.availableRooms / totalRooms) * 100).round()}%)',
                  fraction: admin.availableRooms / totalRooms,
                  color: AppColors.success,
                ),
                AdminBarRow(
                  label: 'Occupied',
                  valueLabel:
                      '${admin.occupiedRooms} (${((admin.occupiedRooms / totalRooms) * 100).round()}%)',
                  fraction: admin.occupiedRooms / totalRooms,
                  color: AppColors.goldHover,
                ),
                AdminBarRow(
                  label: 'Reserved',
                  valueLabel:
                      '${admin.reservedRooms} (${((admin.reservedRooms / totalRooms) * 100).round()}%)',
                  fraction: admin.reservedRooms / totalRooms,
                  color: AppColors.info,
                ),
                AdminBarRow(
                  label: 'Cleaning',
                  valueLabel:
                      '${admin.cleaningRooms} (${((admin.cleaningRooms / totalRooms) * 100).round()}%)',
                  fraction: admin.cleaningRooms / totalRooms,
                  color: AppColors.warning,
                ),
                AdminBarRow(
                  label: 'Maintenance',
                  valueLabel:
                      '${admin.maintenanceRooms} (${((admin.maintenanceRooms / totalRooms) * 100).round()}%)',
                  fraction: admin.maintenanceRooms / totalRooms,
                  color: AppColors.crimson,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Revenue by Room Category',
            Column(
              children: [
                for (final category in admin.categories)
                  Builder(
                    builder: (_) {
                      final catRevenue = activeBookings
                          .where((b) => b.categoryId == category.id)
                          .fold<double>(0, (sum, b) => sum + b.totalAmountEtb);
                      return AdminBarRow(
                        label: category.name,
                        valueLabel: CurrencyFormatter.formatEtb(catRevenue),
                        fraction: catRevenue / maxRevenue,
                        color: AppColors.emerald,
                      );
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Booking Reports',
            Column(
              children: [
                AdminBarRow(
                  label: 'Confirmed',
                  valueLabel: '$confirmedCount bookings',
                  fraction: confirmedCount / totalBookings,
                  color: AppColors.info,
                ),
                AdminBarRow(
                  label: 'Checked In',
                  valueLabel: '$checkedInCount bookings',
                  fraction: checkedInCount / totalBookings,
                  color: AppColors.success,
                ),
                AdminBarRow(
                  label: 'Checked Out',
                  valueLabel: '$checkedOutCount bookings',
                  fraction: checkedOutCount / totalBookings,
                  color: AppColors.slateMuted,
                ),
                AdminBarRow(
                  label: 'Cancelled',
                  valueLabel: '$cancelledCount bookings',
                  fraction: cancelledCount / totalBookings,
                  color: AppColors.crimson,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Customer Statistics',
            Column(
              children: [
                AdminBarRow(
                  label: 'Active Customers',
                  valueLabel: '$activeCustomers / ${admin.customers.length}',
                  fraction: activeCustomers / totalCustomers,
                  color: AppColors.success,
                ),
                AdminBarRow(
                  label: 'Inactive Customers',
                  valueLabel: '$inactiveCustomers / ${admin.customers.length}',
                  fraction: inactiveCustomers / totalCustomers,
                  color: AppColors.slateMuted,
                ),
                const Divider(height: AppSpacing.lg),
                for (final entry in nationalityCounts.entries)
                  AdminBarRow(
                    label: entry.key,
                    valueLabel: '${entry.value} guests',
                    fraction: entry.value / totalCustomers,
                    color: AppColors.goldHover,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

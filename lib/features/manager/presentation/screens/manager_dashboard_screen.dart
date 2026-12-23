import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/data/models/admin_models.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/models/service_request.dart';
import 'package:sumeya_hotel_app/data/models/restaurant_order.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/providers/admin_provider.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_shared_widgets.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/providers/authentication_provider.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/providers/bookings_provider.dart';
import 'package:sumeya_hotel_app/features/manager/presentation/providers/manager_provider.dart';
import 'package:sumeya_hotel_app/features/restaurant/presentation/providers/restaurant_provider.dart';
import 'package:sumeya_hotel_app/features/services/presentation/providers/services_provider.dart';

/// Module 12: Manager Dashboard.
class ManagerDashboardScreen extends ConsumerStatefulWidget {
  const ManagerDashboardScreen({super.key});

  @override
  ConsumerState<ManagerDashboardScreen> createState() => _ManagerDashboardScreenState();
}

class _ManagerDashboardScreenState extends ConsumerState<ManagerDashboardScreen> {
  static const _tabs = <({String label, IconData icon})>[
    (label: 'Overview', icon: Icons.dashboard_outlined),
    (label: 'Reports', icon: Icons.bar_chart_rounded),
    (label: 'Staff', icon: Icons.badge_outlined),
    (label: 'Operations', icon: Icons.monitor_heart_outlined),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(adminProvider.notifier).loadRemoteData();
      ref.read(bookingsProvider.notifier).loadRemoteBookings();
      ref.read(servicesProvider.notifier).loadRemoteData();
      ref.read(restaurantProvider.notifier).loadRemoteData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedTab = ref.watch(managerProvider.select((s) => s.selectedTab));
    final notifier = ref.read(managerProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Manager Dashboard', style: AppTypography.titleLarge()),
            Text(
              'Performance & Hotel Operations',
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
              ref.read(servicesProvider.notifier).loadRemoteData();
              ref.read(restaurantProvider.notifier).loadRemoteData();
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
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(bottom: BorderSide(color: AppColors.borderWarm)),
              ),
              child: SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _tabs.length,
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final tab = _tabs[index];
                    final selected = index == selectedTab;
                    return ChoiceChip(
                      avatar: Icon(
                        tab.icon,
                        size: 16,
                        color: selected ? AppColors.emerald : AppColors.slateMuted,
                      ),
                      label: Text(
                        tab.label,
                        style: AppTypography.labelLarge(
                          color: selected ? AppColors.emerald : AppColors.slateMuted,
                        ).copyWith(fontSize: 13),
                      ),
                      selected: selected,
                      selectedColor: AppColors.goldPale,
                      backgroundColor: AppColors.ivory,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      side: BorderSide(
                        color: selected ? AppColors.gold : AppColors.borderWarm,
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
                  ref.read(servicesProvider.notifier).loadRemoteData();
                  ref.read(restaurantProvider.notifier).loadRemoteData();
                },
                child: switch (selectedTab) {
                  0 => _ManagerOverviewTab(onNavigateToTab: notifier.setTab),
                  1 => const _ManagerReportsTab(),
                  2 => const _ManagerStaffTab(),
                  3 => const _ManagerOperationsTab(),
                  _ => _ManagerOverviewTab(onNavigateToTab: notifier.setTab),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManagerOverviewTab extends ConsumerWidget {
  final ValueChanged<int> onNavigateToTab;
  const _ManagerOverviewTab({required this.onNavigateToTab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(adminProvider);
    final bookings = admin.mergedBookings(ref.watch(bookingsProvider).bookings);
    final services = ref.watch(servicesProvider);
    final restaurant = ref.watch(restaurantProvider);

    final activeBookings = bookings.where((b) => b.status != BookingStatus.cancelled).toList();
    final revenue = activeBookings.fold<double>(0, (sum, b) => sum + b.totalAmountEtb);
    final activeCustomers = admin.customers.where((c) => c.status == AdminCustomerStatus.active).length;
    final serviceRequests = services.requests.length;
    final restaurantOrders = restaurant.orders.length;
    final restaurantRevenue = restaurant.orders.fold<double>(0, (sum, o) => sum + o.totalEtb);

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminSectionHeader(
            title: 'Manager Overview',
            subtitle: 'Hotel performance snapshot for Sumeya Hotel',
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              AdminMetricCard('Total Revenue', CurrencyFormatter.formatEtb(revenue), Icons.payments_outlined, subtitle: 'Booking revenue', accentColor: AppColors.goldHover),
              AdminMetricCard('Booking Count', '${bookings.length}', Icons.calendar_month_outlined, subtitle: '${activeBookings.length} active', accentColor: AppColors.emerald),
              AdminMetricCard('Occupancy Rate', '${admin.occupancyPercent}%', Icons.pie_chart_outline_rounded, subtitle: '${admin.occupiedRooms} occupied', accentColor: AppColors.info),
              AdminMetricCard('Available Rooms', '${admin.availableRooms}', Icons.hotel_outlined, subtitle: 'of ${admin.rooms.length} total', accentColor: AppColors.success),
              AdminMetricCard('Occupied Rooms', '${admin.occupiedRooms}', Icons.bed_outlined, accentColor: AppColors.goldHover),
              AdminMetricCard('Customers', '${admin.customers.length}', Icons.people_outline_rounded, subtitle: '$activeCustomers active', accentColor: AppColors.emerald),
              AdminMetricCard('Service Requests', '$serviceRequests', Icons.room_service_outlined, subtitle: 'Current session', accentColor: AppColors.info),
              AdminMetricCard('Restaurant Revenue', CurrencyFormatter.formatEtb(restaurantRevenue), Icons.restaurant_menu_rounded, subtitle: '$restaurantOrders orders', accentColor: AppColors.goldHover),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Performance Summary',
            Column(
              children: [
                AdminBarRow(label: 'Room Occupancy', valueLabel: '${admin.occupancyPercent}%', fraction: admin.occupancyPercent / 100, color: AppColors.emerald),
                AdminBarRow(label: 'Booking Completion', valueLabel: '${_percent(bookings.where((b) => b.status == BookingStatus.checkedOut).length, bookings.length)}%', fraction: _safeFraction(bookings.where((b) => b.status == BookingStatus.checkedOut).length, bookings.length), color: AppColors.success),
                AdminBarRow(label: 'Active Customers', valueLabel: '${_percent(activeCustomers, admin.customers.length)}%', fraction: _safeFraction(activeCustomers, admin.customers.length), color: AppColors.goldHover),
                AdminBarRow(label: 'Staff Active', valueLabel: '${_percent(admin.employees.where((e) => e.active).length, admin.employees.length)}%', fraction: _safeFraction(admin.employees.where((e) => e.active).length, admin.employees.length), color: AppColors.info),
              ],
            ),
            trailing: TextButton(onPressed: () => onNavigateToTab(1), child: const Text('View Reports')),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Recent Operations',
            _RecentOperations(bookings: bookings.take(4).toList(), requests: services.requests.take(3).toList()),
            trailing: TextButton(onPressed: () => onNavigateToTab(3), child: const Text('Operations')),
          ),
        ],
      ),
    );
  }
}

class _ManagerReportsTab extends ConsumerWidget {
  const _ManagerReportsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(adminProvider);
    final bookings = admin.mergedBookings(ref.watch(bookingsProvider).bookings);
    final services = ref.watch(servicesProvider);
    final restaurant = ref.watch(restaurantProvider);

    final activeBookings = bookings.where((b) => b.status != BookingStatus.cancelled).toList();
    final totalRevenue = activeBookings.fold<double>(0, (sum, b) => sum + b.totalAmountEtb);
    final avgBooking = activeBookings.isEmpty ? 0.0 : totalRevenue / activeBookings.length;
    final restaurantRevenue = restaurant.orders.fold<double>(0, (sum, o) => sum + o.totalEtb);
    final maxRevenue = totalRevenue <= 0 ? 1.0 : totalRevenue;
    final totalRooms = admin.rooms.isEmpty ? 1 : admin.rooms.length;
    final totalBookings = bookings.isEmpty ? 1 : bookings.length;
    final totalCustomers = admin.customers.isEmpty ? 1 : admin.customers.length;

    final statusCounts = <BookingStatus, int>{
      for (final s in BookingStatus.values) s: bookings.where((b) => b.status == s).length,
    };

    final nationalityCounts = <String, int>{};
    for (final c in admin.customers) {
      nationalityCounts[c.nationality] = (nationalityCounts[c.nationality] ?? 0) + 1;
    }

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminSectionHeader(title: 'Reports & Analytics', subtitle: 'Revenue, bookings, occupancy, customers, and service performance'),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              AdminMetricCard('Booking Revenue', CurrencyFormatter.formatEtb(totalRevenue), Icons.payments_outlined, accentColor: AppColors.goldHover),
              AdminMetricCard('Avg. Booking Value', CurrencyFormatter.formatEtb(avgBooking), Icons.receipt_long_outlined, accentColor: AppColors.emerald),
              AdminMetricCard('Restaurant Revenue', CurrencyFormatter.formatEtb(restaurantRevenue), Icons.restaurant_outlined, subtitle: '${restaurant.orders.length} orders', accentColor: AppColors.info),
              AdminMetricCard('Occupancy', '${admin.occupancyPercent}%', Icons.hotel_outlined, subtitle: '${admin.occupiedRooms}/${admin.rooms.length} rooms', accentColor: AppColors.emerald),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Revenue by Room Category (Chart)',
            Column(children: [
              for (final category in admin.categories)
                Builder(builder: (_) {
                  final value = activeBookings.where((b) => b.categoryId == category.id).fold<double>(0, (sum, b) => sum + b.totalAmountEtb);
                  return AdminBarRow(label: category.name, valueLabel: CurrencyFormatter.formatEtb(value), fraction: value / maxRevenue, color: AppColors.emerald);
                }),
            ]),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Booking Status Report (Chart)',
            Column(children: [
              AdminBarRow(label: 'Confirmed', valueLabel: '${statusCounts[BookingStatus.confirmed]}', fraction: (statusCounts[BookingStatus.confirmed] ?? 0) / totalBookings, color: AppColors.info),
              AdminBarRow(label: 'Checked In', valueLabel: '${statusCounts[BookingStatus.checkedIn]}', fraction: (statusCounts[BookingStatus.checkedIn] ?? 0) / totalBookings, color: AppColors.success),
              AdminBarRow(label: 'Checked Out', valueLabel: '${statusCounts[BookingStatus.checkedOut]}', fraction: (statusCounts[BookingStatus.checkedOut] ?? 0) / totalBookings, color: AppColors.slateMuted),
              AdminBarRow(label: 'Cancelled', valueLabel: '${statusCounts[BookingStatus.cancelled]}', fraction: (statusCounts[BookingStatus.cancelled] ?? 0) / totalBookings, color: AppColors.crimson),
            ]),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Room Occupancy Report (Chart)',
            Column(children: [
              AdminBarRow(label: 'Available', valueLabel: '${admin.availableRooms}', fraction: admin.availableRooms / totalRooms, color: AppColors.success),
              AdminBarRow(label: 'Occupied', valueLabel: '${admin.occupiedRooms}', fraction: admin.occupiedRooms / totalRooms, color: AppColors.goldHover),
              AdminBarRow(label: 'Reserved', valueLabel: '${admin.reservedRooms}', fraction: admin.reservedRooms / totalRooms, color: AppColors.info),
              AdminBarRow(label: 'Cleaning', valueLabel: '${admin.cleaningRooms}', fraction: admin.cleaningRooms / totalRooms, color: AppColors.warning),
              AdminBarRow(label: 'Maintenance', valueLabel: '${admin.maintenanceRooms}', fraction: admin.maintenanceRooms / totalRooms, color: AppColors.crimson),
            ]),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Customer Report',
            Column(children: [
              AdminBarRow(label: 'Active Customers', valueLabel: '${admin.customers.where((c) => c.status == AdminCustomerStatus.active).length}', fraction: admin.customers.where((c) => c.status == AdminCustomerStatus.active).length / totalCustomers, color: AppColors.success),
              AdminBarRow(label: 'Inactive Customers', valueLabel: '${admin.customers.where((c) => c.status == AdminCustomerStatus.inactive).length}', fraction: admin.customers.where((c) => c.status == AdminCustomerStatus.inactive).length / totalCustomers, color: AppColors.slateMuted),
              const Divider(height: AppSpacing.lg),
              for (final entry in nationalityCounts.entries)
                AdminBarRow(label: entry.key, valueLabel: '${entry.value} guests', fraction: entry.value / totalCustomers, color: AppColors.goldHover),
            ]),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Service & Restaurant Performance',
            Column(children: [
              AdminBarRow(label: 'Available Services', valueLabel: '${services.allServices.where((s) => s.available).length}/${services.allServices.length}', fraction: _safeFraction(services.allServices.where((s) => s.available).length, services.allServices.length), color: AppColors.emerald),
              AdminBarRow(label: 'Service Requests (session)', valueLabel: '${services.requests.length}', fraction: services.requests.isEmpty ? 0 : 1, color: AppColors.info),
              AdminBarRow(label: 'Restaurant Orders (session)', valueLabel: '${restaurant.orders.length}', fraction: restaurant.orders.isEmpty ? 0 : 1, color: AppColors.goldHover),
              AdminBarRow(label: 'Restaurant Revenue (session)', valueLabel: CurrencyFormatter.formatEtb(restaurantRevenue), fraction: restaurantRevenue <= 0 ? 0 : 1, color: AppColors.success),
            ]),
          ),
        ],
      ),
    );
  }
}

class _ManagerStaffTab extends ConsumerWidget {
  const _ManagerStaffTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employees = ref.watch(adminProvider).employees;
    final active = employees.where((e) => e.active).length;

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminSectionHeader(title: 'Staff Management', subtitle: '$active active of ${employees.length} employees'),
          const SizedBox(height: AppSpacing.md),
          AdminPanel(
            'Staff Performance Overview',
            Column(children: [
              AdminBarRow(label: 'Active Staff', valueLabel: '$active', fraction: _safeFraction(active, employees.length), color: AppColors.success),
              AdminBarRow(label: 'Inactive Staff', valueLabel: '${employees.length - active}', fraction: _safeFraction(employees.length - active, employees.length), color: AppColors.slateMuted),
            ]),
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final employee in employees)
            AdminRecordCard(
              employee.name,
              '${employee.role} · ${employee.department}\n${employee.email}',
              AdminBadge(employee.active ? 'Active' : 'Inactive', color: employee.active ? AppColors.success : AppColors.slateMuted),
              leading: CircleAvatar(
                backgroundColor: AppColors.emeraldSoft,
                foregroundColor: AppColors.emerald,
                child: Text(employee.name.isNotEmpty ? employee.name[0].toUpperCase() : '?'),
              ),
              badges: [
                AdminBadge(employee.role, color: AppColors.emerald),
                AdminBadge(employee.department, color: AppColors.goldHover),
              ],
              onTap: () => _showStaffDetails(context, employee),
            ),
        ],
      ),
    );
  }

  void _showStaffDetails(BuildContext context, AdminEmployee employee) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(employee.name, style: AppTypography.headlineMedium())),
              AdminBadge(employee.active ? 'Active' : 'Inactive', color: employee.active ? AppColors.success : AppColors.slateMuted),
            ]),
            const SizedBox(height: AppSpacing.md),
            _detail('Role', employee.role),
            _detail('Department', employee.department),
            _detail('Email', employee.email),
            _detail('Performance', employee.active ? 'On duty / available for operations' : 'Currently inactive'),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}

class _ManagerOperationsTab extends ConsumerWidget {
  const _ManagerOperationsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(adminProvider);
    final bookings = admin.mergedBookings(ref.watch(bookingsProvider).bookings);
    final requests = ref.watch(servicesProvider).requests;
    final orders = ref.watch(restaurantProvider).orders;

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminSectionHeader(title: 'Hotel Operations', subtitle: 'Room status, bookings, service and restaurant activity'),
          const SizedBox(height: AppSpacing.md),
          AdminPanel(
            'Room Status Overview',
            Column(children: [
              AdminBarRow(label: 'Available', valueLabel: '${admin.availableRooms}', fraction: _safeFraction(admin.availableRooms, admin.rooms.length), color: AppColors.success),
              AdminBarRow(label: 'Occupied', valueLabel: '${admin.occupiedRooms}', fraction: _safeFraction(admin.occupiedRooms, admin.rooms.length), color: AppColors.goldHover),
              AdminBarRow(label: 'Reserved', valueLabel: '${admin.reservedRooms}', fraction: _safeFraction(admin.reservedRooms, admin.rooms.length), color: AppColors.info),
              AdminBarRow(label: 'Cleaning', valueLabel: '${admin.cleaningRooms}', fraction: _safeFraction(admin.cleaningRooms, admin.rooms.length), color: AppColors.warning),
              AdminBarRow(label: 'Maintenance', valueLabel: '${admin.maintenanceRooms}', fraction: _safeFraction(admin.maintenanceRooms, admin.rooms.length), color: AppColors.crimson),
            ]),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel('Booking Overview', Column(children: [
            if (bookings.isEmpty)
              const AdminEmptyState('No bookings available.')
            else
              for (final booking in bookings.take(5))
                AdminRecordCard(
                  '${booking.reference} · ${booking.guestName}',
                  'Room ${booking.roomNumber} · ${CurrencyFormatter.formatMediumDate(booking.checkInDate)} → ${CurrencyFormatter.formatMediumDate(booking.checkOutDate)}',
                  AdminBadge(_bookingLabel(booking.status), color: _bookingColor(booking.status)),
                ),
          ])),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel('Service Activity', Column(children: [
            if (requests.isEmpty)
              const AdminEmptyState('No service requests in the current session.', icon: Icons.room_service_outlined)
            else
              for (final req in requests.take(5))
                AdminRecordCard(
                  '${req.reference} · ${req.serviceName}',
                  '${req.guestName} · Room ${req.roomNumber} · ${CurrencyFormatter.formatMediumDate(req.requestedFor)}',
                  const AdminBadge('Requested', color: AppColors.info),
                ),
          ])),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel('Restaurant Activity', Column(children: [
            if (orders.isEmpty)
              const AdminEmptyState('No restaurant orders in the current session.', icon: Icons.restaurant_outlined)
            else
              for (final order in orders.take(5))
                AdminRecordCard(
                  '${order.orderNumber} · ${order.guestName}',
                  '${order.deliveryType.label} · ${order.items.fold<int>(0, (sum, i) => sum + i.quantity)} items · ${CurrencyFormatter.formatEtb(order.totalEtb)}',
                  const AdminBadge('Received', color: AppColors.success),
                ),
          ])),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel('Recent Hotel Activities', _RecentOperations(bookings: bookings.take(4).toList(), requests: requests.take(3).toList())),
        ],
      ),
    );
  }
}

class _RecentOperations extends StatelessWidget {
  final List<Booking> bookings;
  final List<ServiceRequest> requests;
  const _RecentOperations({required this.bookings, required this.requests});

  @override
  Widget build(BuildContext context) {
    final items = <({IconData icon, String title, String subtitle})>[
      for (final b in bookings)
        (icon: Icons.calendar_month_outlined, title: 'Booking ${b.reference}', subtitle: '${b.guestName} · ${_bookingLabel(b.status)}'),
      for (final r in requests)
        (icon: Icons.room_service_outlined, title: 'Service ${r.reference}', subtitle: '${r.serviceName} · ${r.guestName}'),
      (icon: Icons.verified_outlined, title: 'Daily operations check', subtitle: 'Front desk, housekeeping, and kitchen active.'),
    ];
    return Column(children: [
      for (final item in items)
        AdminRecordCard(item.title, item.subtitle, const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted), leading: Icon(item.icon, color: AppColors.goldHover)),
    ]);
  }
}

Widget _detail(String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 110, child: Text(label, style: AppTypography.bodyMedium(color: AppColors.textMuted))),
      Expanded(child: Text(value, style: AppTypography.bodyMedium(color: AppColors.slate))),
    ]),
  );
}

double _safeFraction(int value, int total) => total <= 0 ? 0 : value / total;
int _percent(int value, int total) => total <= 0 ? 0 : ((value / total) * 100).round();

String _bookingLabel(BookingStatus status) {
  switch (status) {
    case BookingStatus.confirmed: return 'Confirmed';
    case BookingStatus.checkedIn: return 'Checked In';
    case BookingStatus.checkedOut: return 'Checked Out';
    case BookingStatus.cancelled: return 'Cancelled';
  }
}

Color _bookingColor(BookingStatus status) {
  switch (status) {
    case BookingStatus.confirmed: return AppColors.info;
    case BookingStatus.checkedIn: return AppColors.success;
    case BookingStatus.checkedOut: return AppColors.slateMuted;
    case BookingStatus.cancelled: return AppColors.crimson;
  }
}

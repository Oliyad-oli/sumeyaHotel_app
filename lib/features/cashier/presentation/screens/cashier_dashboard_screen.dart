import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/models/payment_models.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_shared_widgets.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/providers/authentication_provider.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/providers/bookings_provider.dart';
import 'package:sumeya_hotel_app/features/cashier/presentation/providers/cashier_provider.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

/// Module 11: Cashier Dashboard.
class CashierDashboardScreen extends ConsumerStatefulWidget {
  const CashierDashboardScreen({super.key});

  @override
  ConsumerState<CashierDashboardScreen> createState() => _CashierDashboardScreenState();
}

class _CashierDashboardScreenState extends ConsumerState<CashierDashboardScreen> {
  static const _tabs = <({String label, IconData icon})>[
    (label: 'Overview', icon: Icons.dashboard_outlined),
    (label: 'Payments', icon: Icons.payments_outlined),
    (label: 'Booking Payments', icon: Icons.receipt_long_outlined),
    (label: 'Receipts', icon: Icons.description_outlined),
    (label: 'History', icon: Icons.history_rounded),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(cashierProvider.notifier).loadRemotePayments();
      ref.read(bookingsProvider.notifier).loadRemoteBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedTab = ref.watch(cashierProvider.select((s) => s.selectedTab));
    final notifier = ref.read(cashierProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cashier Dashboard', style: AppTypography.titleLarge()),
            Text(
              'Payments & Front Desk Billing',
              style: AppTypography.labelSmall(color: AppColors.goldHover),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.read(cashierProvider.notifier).loadRemotePayments();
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
                  await ref.read(cashierProvider.notifier).loadRemotePayments();
                  await ref.read(bookingsProvider.notifier).loadRemoteBookings();
                },
                child: switch (selectedTab) {
                  0 => _CashierOverviewTab(onNavigateToTab: notifier.setTab),
                  1 => const _PaymentsTab(),
                  2 => const _BookingPaymentsTab(),
                  3 => const _ReceiptsTab(),
                  4 => const _TransactionHistoryTab(),
                  _ => _CashierOverviewTab(onNavigateToTab: notifier.setTab),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CashierOverviewTab extends ConsumerWidget {
  final ValueChanged<int> onNavigateToTab;
  const _CashierOverviewTab({required this.onNavigateToTab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cashier = ref.watch(cashierProvider);
    final recent = cashier.payments.take(5).toList();

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminSectionHeader(
            title: 'Cashier Overview',
            subtitle: 'Daily payment summary and front desk transactions',
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              AdminMetricCard(
                'Total Transactions',
                '${cashier.totalTransactions}',
                Icons.receipt_long_outlined,
                accentColor: AppColors.emerald,
              ),
              AdminMetricCard(
                "Today's Payments",
                CurrencyFormatter.formatEtb(cashier.todayCollected),
                Icons.today_outlined,
                accentColor: AppColors.goldHover,
              ),
              AdminMetricCard(
                'Pending Payments',
                CurrencyFormatter.formatEtb(cashier.pendingAmount),
                subtitle: '${cashier.pendingCount} pending',
                Icons.hourglass_bottom_rounded,
                accentColor: AppColors.warning,
              ),
              AdminMetricCard(
                'Completed Payments',
                '${cashier.completedCount}',
                Icons.check_circle_outline_rounded,
                accentColor: AppColors.success,
              ),
              AdminMetricCard(
                'Revenue Summary',
                CurrencyFormatter.formatEtb(cashier.totalCollected),
                Icons.payments_outlined,
                subtitle: 'Collected (paid)',
                accentColor: AppColors.emerald,
              ),
              AdminMetricCard(
                'Refunded',
                CurrencyFormatter.formatEtb(cashier.refundedAmount),
                Icons.undo_rounded,
                accentColor: AppColors.crimson,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Quick Actions',
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                OutlinedButton.icon(
                  onPressed: () => onNavigateToTab(1),
                  icon: const Icon(Icons.payments_outlined, size: 18),
                  label: const Text('Manage Payments'),
                ),
                OutlinedButton.icon(
                  onPressed: () => onNavigateToTab(2),
                  icon: const Icon(Icons.hotel_outlined, size: 18),
                  label: const Text('Booking Payments'),
                ),
                OutlinedButton.icon(
                  onPressed: () => onNavigateToTab(3),
                  icon: const Icon(Icons.description_outlined, size: 18),
                  label: const Text('View Receipts'),
                ),
                OutlinedButton.icon(
                  onPressed: () => onNavigateToTab(4),
                  icon: const Icon(Icons.history_rounded, size: 18),
                  label: const Text('Transaction History'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdminPanel(
            'Recent Transactions',
            recent.isEmpty
                ? const AdminEmptyState('No transactions recorded yet.')
                : Column(
                    children: [
                      for (final payment in recent)
                        AdminRecordCard(
                          '${payment.receiptNumber} · ${payment.guestName}',
                          '${payment.bookingReference} · ${CurrencyFormatter.formatEtb(payment.amountEtb)} · ${payment.method.label}',
                          AdminBadge(
                            payment.status.label,
                            color: _paymentStatusColor(payment.status),
                          ),
                          leading: Icon(
                            Icons.receipt_outlined,
                            color: _paymentStatusColor(payment.status),
                          ),
                          onTap: () => _showReceiptSheet(context, payment),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _PaymentsTab extends ConsumerStatefulWidget {
  const _PaymentsTab();

  @override
  ConsumerState<_PaymentsTab> createState() => _PaymentsTabState();
}

class _PaymentsTabState extends ConsumerState<_PaymentsTab> {
  String _query = '';
  PaymentStatus? _statusFilter;
  PaymentMethod? _methodFilter;

  @override
  Widget build(BuildContext context) {
    final cashier = ref.watch(cashierProvider);
    final payments = cashier.payments.where((p) {
      if (_statusFilter != null && p.status != _statusFilter) return false;
      if (_methodFilter != null && p.method != _methodFilter) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        return p.guestName.toLowerCase().contains(q) ||
            p.receiptNumber.toLowerCase().contains(q) ||
            p.bookingReference.toLowerCase().contains(q) ||
            p.guestEmail.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminSectionHeader(
            title: 'Payment Management',
            subtitle: '${cashier.payments.length} total transaction records',
          ),
          const SizedBox(height: AppSpacing.md),
          AdminSearchField(
            hintText: 'Search by guest, receipt, booking, or email',
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _filterChip('All Statuses', _statusFilter == null, () {
                  setState(() => _statusFilter = null);
                }),
                for (final status in PaymentStatus.values)
                  _filterChip(status.label, _statusFilter == status, () {
                    setState(() {
                      _statusFilter = _statusFilter == status ? null : status;
                    });
                  }),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _filterChip('All Methods', _methodFilter == null, () {
                  setState(() => _methodFilter = null);
                }, emerald: true),
                for (final method in PaymentMethod.values)
                  _filterChip(method.label, _methodFilter == method, () {
                    setState(() {
                      _methodFilter = _methodFilter == method ? null : method;
                    });
                  }, emerald: true),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (payments.isEmpty)
            const AdminEmptyState(
              'No payments match your current filters.',
              icon: Icons.payments_outlined,
            )
          else
            for (final payment in payments)
              AdminRecordCard(
                '${payment.receiptNumber} · ${payment.guestName}',
                '${payment.bookingReference} · Room ${payment.roomNumber} · '
                    '${CurrencyFormatter.formatEtb(payment.amountEtb)}\n'
                    '${payment.method.label} · ${CurrencyFormatter.formatDateTime(payment.createdAt)}',
                PopupMenuButton<String>(
                  onSelected: (value) => _handlePaymentAction(context, ref, payment, value),
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'receipt', child: Text('View Receipt')),
                    const PopupMenuDivider(),
                    for (final status in PaymentStatus.values)
                      PopupMenuItem(value: 'status:${status.name}', child: Text('Mark ${status.label}')),
                    const PopupMenuDivider(),
                    for (final method in PaymentMethod.values)
                      PopupMenuItem(value: 'method:${method.name}', child: Text('Set ${method.label}')),
                  ],
                ),
                leading: Icon(Icons.payments_outlined, color: _paymentStatusColor(payment.status)),
                badges: [
                  AdminBadge(payment.status.label, color: _paymentStatusColor(payment.status)),
                  AdminBadge(payment.method.label, color: AppColors.emerald),
                ],
                onTap: () => _showReceiptSheet(context, payment),
              ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, bool selected, VoidCallback onSelected, {bool emerald = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        selectedColor: emerald ? AppColors.emeraldSoft : AppColors.goldPale,
        onSelected: (_) => onSelected(),
      ),
    );
  }

  Future<void> _handlePaymentAction(
    BuildContext context,
    WidgetRef ref,
    PaymentRecord payment,
    String value,
  ) async {
    if (value == 'receipt') {
      _showReceiptSheet(context, payment);
      return;
    }
    if (value.startsWith('status:')) {
      final name = value.split(':').last;
      final status = PaymentStatus.values.where((s) => s.name == name).firstOrNull;
      if (status != null) {
        final error = await ref.read(cashierProvider.notifier).updatePaymentStatus(payment.id, status);
        if (context.mounted) {
          showAdminSnackBar(
            context,
            error ?? '${payment.receiptNumber} marked ${status.label}.',
            isError: error != null,
          );
        }
      }
      return;
    }
    if (value.startsWith('method:')) {
      final name = value.split(':').last;
      final method = PaymentMethod.values.where((m) => m.name == name).firstOrNull;
      if (method != null) {
        final error = await ref.read(cashierProvider.notifier).updatePaymentMethod(payment.id, method);
        if (context.mounted) {
          showAdminSnackBar(
            context,
            error ?? '${payment.receiptNumber} method updated.',
            isError: error != null,
          );
        }
      }
    }
  }
}

class _BookingPaymentsTab extends ConsumerWidget {
  const _BookingPaymentsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider).bookings;
    final cashier = ref.watch(cashierProvider);

    // When Supabase is configured, show real staff-visible bookings only.
    // In local demo mode, keep seeded examples for visibility.
    final displayBookings = SupabaseService.isInitialized
        ? bookings
        : [
            ...bookings,
            ..._demoBookingPayments().where(
              (b) => !bookings.map((x) => x.reference).contains(b.reference),
            ),
          ];

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminSectionHeader(
            title: 'Booking Payments',
            subtitle: 'Review booking balances and simulate payment confirmation',
          ),
          const SizedBox(height: AppSpacing.md),
          if (displayBookings.isEmpty)
            const AdminEmptyState(
              'No bookings available for payment review.',
              icon: Icons.hotel_outlined,
            )
          else
            for (final booking in displayBookings)
              _BookingPaymentCard(booking: booking, cashier: cashier),
        ],
      ),
    );
  }
}

class _BookingPaymentCard extends ConsumerWidget {
  final Booking booking;
  final CashierState cashier;
  const _BookingPaymentCard({required this.booking, required this.cashier});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payment = cashier.paymentForBooking(booking.reference);
    final outstanding = cashier.outstandingForBooking(booking);
    final isPaid = outstanding <= 0;

    return AdminRecordCard(
      '${booking.reference} · ${booking.guestName}',
      'Room ${booking.roomNumber} · ${booking.nights} night(s) · '
          'Total ${CurrencyFormatter.formatEtb(booking.totalAmountEtb)}\n'
          'Outstanding: ${CurrencyFormatter.formatEtb(outstanding)}',
      isPaid
          ? TextButton.icon(
              onPressed: payment == null
                  ? null
                  : () => _showReceiptSheet(context, payment),
              icon: const Icon(Icons.description_outlined, size: 18),
              label: const Text('Receipt'),
            )
          : ElevatedButton(
              onPressed: () => _confirmPayment(context, ref, booking),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 40),
                backgroundColor: AppColors.emerald,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: const Text('Collect Payment'),
            ),
      leading: Icon(
        isPaid ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
        color: isPaid ? AppColors.success : AppColors.warning,
      ),
      badges: [
        AdminBadge(
          isPaid ? 'Paid' : 'Outstanding',
          color: isPaid ? AppColors.success : AppColors.warning,
        ),
        if (payment != null)
          AdminBadge(payment.method.label, color: AppColors.emerald),
      ],
    );
  }

  Future<void> _confirmPayment(
    BuildContext context,
    WidgetRef ref,
    Booking booking,
  ) async {
    var method = PaymentMethod.cash;
    final noteController = TextEditingController(text: 'Front desk payment collected.');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Confirm Payment', style: AppTypography.titleLarge()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${booking.guestName} · ${booking.reference}',
                style: AppTypography.bodyMedium(),
              ),
              const SizedBox(height: 6),
              Text(
                'Amount due: ${CurrencyFormatter.formatEtb(booking.totalAmountEtb)}',
                style: AppTypography.titleMedium(color: AppColors.emerald),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<PaymentMethod>(
                initialValue: method,
                decoration: InputDecoration(
                  labelText: 'Payment Method',
                  filled: true,
                  fillColor: AppColors.ivory,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                ),
                items: PaymentMethod.values
                    .map((m) => DropdownMenuItem(value: m, child: Text(m.label)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setDialogState(() => method = value);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: noteController,
                decoration: InputDecoration(
                  labelText: 'Note (optional)',
                  filled: true,
                  fillColor: AppColors.ivory,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 42),
                backgroundColor: AppColors.emerald,
              ),
              child: const Text('Confirm Payment'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && context.mounted) {
      final result = await ref.read(cashierProvider.notifier).recordPaymentForBooking(
            booking: booking,
            method: method,
            note: noteController.text.trim(),
          );
      if (!context.mounted) return;
      if (result.error != null) {
        showAdminSnackBar(context, result.error!, isError: true);
      } else if (result.record != null) {
        showAdminSnackBar(
          context,
          'Payment confirmed. Receipt ${result.record!.receiptNumber} generated.',
        );
        _showReceiptSheet(context, result.record!);
      }
    }
    noteController.dispose();
  }
}

class _ReceiptsTab extends ConsumerWidget {
  const _ReceiptsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payments = ref.watch(cashierProvider).payments;
    final receipts = payments
        .where((p) => p.status == PaymentStatus.paid || p.status == PaymentStatus.refunded)
        .toList();

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminSectionHeader(
            title: 'Receipts',
            subtitle: 'Issued receipts for paid and refunded transactions',
          ),
          const SizedBox(height: AppSpacing.md),
          if (receipts.isEmpty)
            const AdminEmptyState(
              'No receipts issued yet. Confirm a payment to generate one.',
              icon: Icons.description_outlined,
            )
          else
            for (final payment in receipts)
              AdminRecordCard(
                payment.receiptNumber,
                '${payment.guestName} · ${payment.bookingReference}\n'
                    '${CurrencyFormatter.formatEtb(payment.amountEtb)} · ${payment.method.label}',
                TextButton(
                  onPressed: () => _showReceiptSheet(context, payment),
                  child: const Text('Preview'),
                ),
                leading: const Icon(Icons.description_outlined, color: AppColors.emerald),
                badges: [
                  AdminBadge(payment.status.label, color: _paymentStatusColor(payment.status)),
                ],
                onTap: () => _showReceiptSheet(context, payment),
              ),
        ],
      ),
    );
  }
}

class _TransactionHistoryTab extends ConsumerStatefulWidget {
  const _TransactionHistoryTab();

  @override
  ConsumerState<_TransactionHistoryTab> createState() =>
      _TransactionHistoryTabState();
}

class _TransactionHistoryTabState extends ConsumerState<_TransactionHistoryTab> {
  PaymentStatus? _statusFilter;
  DateTimeRange? _range;

  @override
  Widget build(BuildContext context) {
    final payments = ref.watch(cashierProvider).payments.where((p) {
      if (_statusFilter != null && p.status != _statusFilter) return false;
      if (_range != null) {
        final start = DateTime(_range!.start.year, _range!.start.month, _range!.start.day);
        final end = DateTime(_range!.end.year, _range!.end.month, _range!.end.day, 23, 59, 59);
        if (p.createdAt.isBefore(start) || p.createdAt.isAfter(end)) return false;
      }
      return true;
    }).toList();

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminSectionHeader(
            title: 'Transaction History',
            subtitle: 'Filter transaction records by date and payment status',
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2024),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    initialDateRange: _range,
                  );
                  if (picked != null) setState(() => _range = picked);
                },
                icon: const Icon(Icons.date_range_outlined, size: 18),
                label: Text(
                  _range == null
                      ? 'Filter by date'
                      : '${CurrencyFormatter.formatMediumDate(_range!.start)} - ${CurrencyFormatter.formatMediumDate(_range!.end)}',
                ),
              ),
              if (_range != null)
                TextButton(
                  onPressed: () => setState(() => _range = null),
                  child: const Text('Clear dates'),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _statusFilter == null,
                    selectedColor: AppColors.goldPale,
                    onSelected: (_) => setState(() => _statusFilter = null),
                  ),
                ),
                for (final status in PaymentStatus.values)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: FilterChip(
                      label: Text(status.label),
                      selected: _statusFilter == status,
                      selectedColor: AppColors.goldPale,
                      onSelected: (_) => setState(() {
                        _statusFilter = _statusFilter == status ? null : status;
                      }),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (payments.isEmpty)
            const AdminEmptyState(
              'No transactions match the selected filters.',
              icon: Icons.history_rounded,
            )
          else
            for (final payment in payments)
              AdminRecordCard(
                '${payment.receiptNumber} · ${CurrencyFormatter.formatEtb(payment.amountEtb)}',
                '${payment.guestName} · ${payment.bookingReference} · ${payment.method.label}\n'
                    '${CurrencyFormatter.formatDateTime(payment.createdAt)}',
                AdminBadge(payment.status.label, color: _paymentStatusColor(payment.status)),
                leading: Icon(Icons.history_rounded, color: _paymentStatusColor(payment.status)),
                onTap: () => _showReceiptSheet(context, payment),
              ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared helpers
// ---------------------------------------------------------------------------

Color _paymentStatusColor(PaymentStatus status) {
  switch (status) {
    case PaymentStatus.paid:
      return AppColors.success;
    case PaymentStatus.pending:
      return AppColors.warning;
    case PaymentStatus.refunded:
      return AppColors.info;
    case PaymentStatus.failed:
      return AppColors.crimson;
  }
}

void _showReceiptSheet(BuildContext context, PaymentRecord payment) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
    ),
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Receipt Preview', style: AppTypography.headlineMedium()),
              ),
              AdminBadge(payment.status.label, color: _paymentStatusColor(payment.status)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Sumeya Hotel · Harar, Ethiopia',
            style: AppTypography.bodyMedium(color: AppColors.textMuted),
          ),
          const Divider(height: AppSpacing.lg),
          _receiptLine('Receipt No.', payment.receiptNumber, mono: true),
          _receiptLine('Booking Ref.', payment.bookingReference, mono: true),
          _receiptLine('Guest', payment.guestName),
          _receiptLine('Email', payment.guestEmail),
          _receiptLine('Room', 'Room ${payment.roomNumber}'),
          _receiptLine('Payment Method', payment.method.label),
          _receiptLine('Date', CurrencyFormatter.formatDateTime(payment.createdAt)),
          if (payment.paidAt != null)
            _receiptLine('Paid At', CurrencyFormatter.formatDateTime(payment.paidAt!)),
          const Divider(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Amount', style: AppTypography.titleLarge()),
              Text(
                CurrencyFormatter.formatEtb(payment.amountEtb),
                style: AppTypography.headlineMedium(color: AppColors.emerald),
              ),
            ],
          ),
          if (payment.note != null && payment.note!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text('Note: ${payment.note}', style: AppTypography.bodyMedium()),
          ],
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    showAdminSnackBar(
                      context,
                      'Print/share is a frontend preview only (no printer connected).',
                    );
                  },
                  icon: const Icon(Icons.print_outlined),
                  label: const Text('Print / Share'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: AppColors.white,
                  ),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget _receiptLine(String label, String value, {bool mono = false}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(label, style: AppTypography.bodyMedium(color: AppColors.textMuted)),
        ),
        Expanded(
          child: Text(
            value,
            style: mono
                ? AppTypography.mono(color: AppColors.slate).copyWith(fontWeight: FontWeight.w600)
                : AppTypography.bodyMedium(color: AppColors.slate),
          ),
        ),
      ],
    ),
  );
}

/// Demo booking rows shown in Booking Payments when no live session bookings exist.
List<Booking> _demoBookingPayments() {
  final now = DateTime.now();
  return [
    Booking(
      id: 'demo-pay-bk-1',
      reference: 'SH-2026-1041',
      guestName: 'Abebe Bikila',
      guestEmail: 'guest@sumeyahotel.et',
      guestPhone: '+251 91 234 5678',
      nationality: 'Ethiopia',
      categoryId: 'standard',
      roomId: 'room-201',
      roomNumber: '201',
      checkInDate: now.add(const Duration(days: 2)),
      checkOutDate: now.add(const Duration(days: 5)),
      nights: 3,
      guests: 2,
      rooms: 1,
      roomRateEtb: 2500,
      roomSubtotalEtb: 7500,
      discountEtb: 0,
      serviceChargeEtb: 750,
      taxEtb: 1125,
      totalAmountEtb: 9375,
      status: BookingStatus.confirmed,
      createdAt: now.subtract(const Duration(days: 1)),
    ),
    Booking(
      id: 'demo-pay-bk-2',
      reference: 'SH-2026-1042',
      guestName: 'Marcus Lindqvist',
      guestEmail: 'marcus.l@nordictravel.se',
      guestPhone: '+46 70 312 4490',
      nationality: 'Sweden',
      categoryId: 'deluxe',
      roomId: 'room-302',
      roomNumber: '302',
      checkInDate: now.subtract(const Duration(days: 1)),
      checkOutDate: now.add(const Duration(days: 3)),
      nights: 4,
      guests: 2,
      rooms: 1,
      roomRateEtb: 4600,
      roomSubtotalEtb: 18400,
      discountEtb: 0,
      serviceChargeEtb: 1840,
      taxEtb: 2760,
      totalAmountEtb: 23000,
      status: BookingStatus.checkedIn,
      createdAt: now.subtract(const Duration(days: 2)),
    ),
    Booking(
      id: 'demo-pay-bk-3',
      reference: 'SH-2026-1045',
      guestName: 'Yared Tadesse',
      guestEmail: 'yared.t@example.com',
      guestPhone: '+251 91 555 1122',
      nationality: 'Ethiopia',
      categoryId: 'standard',
      roomId: 'room-105',
      roomNumber: '105',
      checkInDate: now.add(const Duration(days: 1)),
      checkOutDate: now.add(const Duration(days: 2)),
      nights: 1,
      guests: 1,
      rooms: 1,
      roomRateEtb: 2500,
      roomSubtotalEtb: 2500,
      discountEtb: 0,
      serviceChargeEtb: 250,
      taxEtb: 375,
      totalAmountEtb: 3125,
      status: BookingStatus.confirmed,
      createdAt: now.subtract(const Duration(hours: 6)),
    ),
  ];
}

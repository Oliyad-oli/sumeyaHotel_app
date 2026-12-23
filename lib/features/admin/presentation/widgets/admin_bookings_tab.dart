import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/providers/admin_provider.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_shared_widgets.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/providers/bookings_provider.dart';

/// Module 10C: View, search, filter, confirm, check in/out, and cancel bookings.
class AdminBookingsTab extends ConsumerStatefulWidget {
  const AdminBookingsTab({super.key});

  @override
  ConsumerState<AdminBookingsTab> createState() => _AdminBookingsTabState();
}

class _AdminBookingsTabState extends ConsumerState<AdminBookingsTab> {
  String _query = '';
  BookingStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final admin = ref.watch(adminProvider);
    final liveBookings = ref.watch(bookingsProvider).bookings;
    final allBookings = admin.mergedBookings(liveBookings);

    final filtered = allBookings.where((booking) {
      if (_statusFilter != null && booking.status != _statusFilter) {
        return false;
      }
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        return booking.guestName.toLowerCase().contains(q) ||
            booking.reference.toLowerCase().contains(q) ||
            booking.guestEmail.toLowerCase().contains(q) ||
            booking.roomNumber.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminSectionHeader(
            title: 'Booking Management',
            subtitle: '${allBookings.length} total reservations',
          ),
          const SizedBox(height: AppSpacing.md),
          AdminSearchField(
            hintText: 'Search by guest, reference, email, or room',
            onChanged: (value) => setState(() => _query = value),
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
                for (final status in BookingStatus.values)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: FilterChip(
                      label: Text(_bookingStatusLabel(status)),
                      selected: _statusFilter == status,
                      selectedColor: AppColors.goldPale,
                      onSelected: (_) => setState(
                        () => _statusFilter =
                            _statusFilter == status ? null : status,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (filtered.isEmpty)
            const AdminEmptyState(
              'No bookings match your search or status filter.',
              icon: Icons.calendar_month_outlined,
            )
          else
            for (final booking in filtered)
              AdminRecordCard(
                '${booking.reference} · ${booking.guestName}',
                'Room ${booking.roomNumber} · '
                    '${CurrencyFormatter.formatMediumDate(booking.checkInDate)} → '
                    '${CurrencyFormatter.formatMediumDate(booking.checkOutDate)} · '
                    '${CurrencyFormatter.formatEtb(booking.totalAmountEtb)}',
                PopupMenuButton<String>(
                  tooltip: 'Booking actions',
                  onSelected: (action) =>
                      _handleAction(context, booking, action),
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'details',
                      child: Text('View Details'),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: 'confirmed',
                      child: Text('Confirm Booking'),
                    ),
                    const PopupMenuItem(
                      value: 'checkedIn',
                      child: Text('Mark Checked In'),
                    ),
                    const PopupMenuItem(
                      value: 'checkedOut',
                      child: Text('Mark Checked Out'),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: 'cancel',
                      child: Text(
                        'Cancel Booking',
                        style: TextStyle(color: AppColors.crimson),
                      ),
                    ),
                  ],
                ),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _bookingStatusColor(booking.status)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(
                    Icons.calendar_today_outlined,
                    color: _bookingStatusColor(booking.status),
                    size: 20,
                  ),
                ),
                badges: [
                  AdminBadge(
                    _bookingStatusLabel(booking.status),
                    color: _bookingStatusColor(booking.status),
                  ),
                  AdminBadge(
                    '${booking.nights} night${booking.nights == 1 ? '' : 's'}',
                    color: AppColors.slateMuted,
                  ),
                ],
                onTap: () => _openDetails(context, booking),
              ),
        ],
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    Booking booking,
    String action,
  ) async {
    if (action == 'details') {
      _openDetails(context, booking);
      return;
    }
    if (action == 'cancel') {
      final confirmed = await showAdminConfirmDialog(
        context,
        title: 'Cancel ${booking.reference}?',
        message: 'Mark ${booking.guestName}\'s reservation as cancelled.',
        confirmLabel: 'Cancel Booking',
      );
      if (!confirmed || !context.mounted) return;
      final err = await _applyStatus(
        booking,
        BookingStatus.cancelled,
        cancellationReason: 'Cancelled by Admin.',
      );
      if (!context.mounted) return;
      showAdminSnackBar(
        context,
        err ?? '${booking.reference} cancelled.',
        isError: err != null,
      );
      return;
    }

    final status =
        BookingStatus.values.where((s) => s.name == action).firstOrNull;
    if (status == null) return;
    final err = await _applyStatus(booking, status);
    if (!context.mounted) return;
    showAdminSnackBar(
      context,
      err ?? '${booking.reference} updated to ${_bookingStatusLabel(status)}.',
      isError: err != null,
    );
  }

  Future<String?> _applyStatus(
    Booking booking,
    BookingStatus status, {
    String? cancellationReason,
  }) async {
    final adminNotifier = ref.read(adminProvider.notifier);
    if (adminNotifier.isSampleBooking(booking.id)) {
      adminNotifier.updateSampleBookingStatus(
        booking.id,
        status,
        cancellationReason: cancellationReason,
      );
      return null;
    }
    return ref.read(bookingsProvider.notifier).updateStatusSecure(
          booking.id,
          status,
          cancellationReason: cancellationReason,
          note: 'Updated by admin dashboard',
        );
  }

  void _openDetails(BuildContext context, Booking booking) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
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
                  child: Text(
                    booking.reference,
                    style: AppTypography.headlineMedium(),
                  ),
                ),
                AdminBadge(
                  _bookingStatusLabel(booking.status),
                  color: _bookingStatusColor(booking.status),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _DetailLine('Guest', booking.guestName),
            _DetailLine('Email', booking.guestEmail),
            _DetailLine('Phone', booking.guestPhone),
            _DetailLine('Nationality', booking.nationality),
            _DetailLine('Room', 'Room ${booking.roomNumber}'),
            _DetailLine(
              'Stay',
              '${CurrencyFormatter.formatMediumDate(booking.checkInDate)} → '
                  '${CurrencyFormatter.formatMediumDate(booking.checkOutDate)} '
                  '(${booking.nights} nights · ${booking.guests} guests)',
            ),
            const Divider(height: AppSpacing.lg),
            _DetailLine(
              'Room Subtotal',
              CurrencyFormatter.formatEtb(booking.roomSubtotalEtb),
            ),
            _DetailLine(
              'Service Charge (10%)',
              CurrencyFormatter.formatEtb(booking.serviceChargeEtb),
            ),
            _DetailLine(
              'VAT (15%)',
              CurrencyFormatter.formatEtb(booking.taxEtb),
            ),
            _DetailLine(
              'Total Amount',
              CurrencyFormatter.formatEtb(booking.totalAmountEtb),
              bold: true,
            ),
            if (booking.specialRequests != null &&
                booking.specialRequests!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              _DetailLine('Requests', booking.specialRequests!),
            ],
            if (booking.cancellationReason != null &&
                booking.cancellationReason!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              _DetailLine('Cancellation', booking.cancellationReason!),
            ],
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final status in BookingStatus.values)
                  ChoiceChip(
                    label: Text(_bookingStatusLabel(status)),
                    selected: booking.status == status,
                    selectedColor: AppColors.goldPale,
                    onSelected: (_) async {
                      final err = await _applyStatus(
                        booking,
                        status,
                        cancellationReason: status == BookingStatus.cancelled
                            ? 'Cancelled by Admin.'
                            : null,
                      );
                      if (!sheetContext.mounted) return;
                      Navigator.pop(sheetContext);
                      if (!context.mounted) return;
                      showAdminSnackBar(
                        context,
                        err ?? '${booking.reference} updated to ${_bookingStatusLabel(status)}.',
                        isError: err != null,
                      );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _DetailLine(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: AppTypography.bodyMedium(color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: bold
                  ? AppTypography.titleMedium(color: AppColors.emerald)
                  : AppTypography.bodyMedium(color: AppColors.slate),
            ),
          ),
        ],
      ),
    );
  }
}

String _bookingStatusLabel(BookingStatus status) {
  switch (status) {
    case BookingStatus.confirmed:
      return 'Confirmed';
    case BookingStatus.checkedIn:
      return 'Checked In';
    case BookingStatus.checkedOut:
      return 'Checked Out';
    case BookingStatus.cancelled:
      return 'Cancelled';
  }
}

Color _bookingStatusColor(BookingStatus status) {
  switch (status) {
    case BookingStatus.confirmed:
      return AppColors.info;
    case BookingStatus.checkedIn:
      return AppColors.success;
    case BookingStatus.checkedOut:
      return AppColors.slateMuted;
    case BookingStatus.cancelled:
      return AppColors.crimson;
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/providers/bookings_provider.dart';

class BookingDetailScreen extends ConsumerWidget {
  final String bookingId;

  const BookingDetailScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider).bookings;
    Booking? booking;
    for (final item in bookings) {
      if (item.id == bookingId) booking = item;
    }

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(title: const Text('Booking Details')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: booking == null
                ? const Center(child: Text('Booking not found.'))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: _BookingDetail(
                      booking: booking,
                      onCancel: () => _showCancelDialog(context, ref, booking!),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _showCancelDialog(
    BuildContext context,
    WidgetRef ref,
    Booking booking,
  ) async {
    final controller = TextEditingController(text: 'Plans changed');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel reservation?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Free online cancellation applies at least 24 hours before check-in.',
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Cancellation reason',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Stay'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Confirm Cancel'),
          ),
        ],
      ),
    );
    if (!context.mounted) {
      controller.dispose();
      return;
    }
    if (confirmed == true) {
      final result = await ref
          .read(bookingsProvider.notifier)
          .cancel(booking.id, controller.text);
      if (context.mounted && result.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error!),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
    controller.dispose();
  }
}

class _BookingDetail extends StatelessWidget {
  final Booking booking;
  final VoidCallback onCancel;

  const _BookingDetail({required this.booking, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final cancelled = booking.status == BookingStatus.cancelled;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            booking.reference,
            style: AppTypography.mono(color: AppColors.emerald)
                .copyWith(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            cancelled ? 'Cancelled' : 'Confirmed',
            style: AppTypography.labelLarge(
              color: cancelled ? AppColors.error : AppColors.success,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _DetailRow('Guest', booking.guestName),
          _DetailRow('Email', booking.guestEmail),
          _DetailRow('Phone', booking.guestPhone),
          _DetailRow('Room', 'Room ${booking.roomNumber}'),
          _DetailRow(
            'Stay',
            '${CurrencyFormatter.formatMediumDate(booking.checkInDate)} → '
                '${CurrencyFormatter.formatMediumDate(booking.checkOutDate)}',
          ),
          _DetailRow(
            'Occupancy',
            '${booking.guests} guests · ${booking.rooms} room(s)',
          ),
          _DetailRow('Nights', '${booking.nights}'),
          _DetailRow(
            'Total',
            CurrencyFormatter.formatEtb(booking.totalAmountEtb),
          ),
          if (booking.specialRequests != null)
            _DetailRow('Special requests', booking.specialRequests!),
          if (booking.cancellationReason != null)
            _DetailRow('Cancellation reason', booking.cancellationReason!),
          if (!cancelled) ...[
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                ),
                child: const Text('Cancel Reservation'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(label, style: AppTypography.bodyMedium()),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.titleMedium(color: AppColors.emerald)
                  .copyWith(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

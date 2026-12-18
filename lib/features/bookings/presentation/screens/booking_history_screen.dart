import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/providers/bookings_provider.dart';

class BookingHistoryScreen extends ConsumerWidget {
  final bool isEmbedded;

  const BookingHistoryScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider).bookings;

    final body = SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: bookings.isEmpty
              ? _EmptyHistory(
                  onStart: () => isEmbedded
                      ? context.push(AppRoutes.booking)
                      : context.go(AppRoutes.booking),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: bookings.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final booking = bookings[index];
                    return _BookingCard(
                      booking: booking,
                      onTap: () => context.push(
                        AppRoutes.bookingDetailsPath(booking.id),
                      ),
                    );
                  },
                ),
        ),
      ),
    );

    if (isEmbedded) {
      return ColoredBox(color: AppColors.ivory, child: body);
    }

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(title: const Text('Booking History')),
      body: body,
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onTap;

  const _BookingCard({required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final status = booking.status == BookingStatus.cancelled
        ? 'Cancelled'
        : 'Confirmed';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.borderWarm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.reference,
                    style: AppTypography.mono(color: AppColors.emerald)
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: booking.status == BookingStatus.cancelled
                        ? const Color(0xFFFFE7E7)
                        : AppColors.emeraldSoft,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    status,
                    style: AppTypography.labelSmall(
                      color: booking.status == BookingStatus.cancelled
                          ? AppColors.error
                          : AppColors.emerald,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${CurrencyFormatter.formatMediumDate(booking.checkInDate)} → '
              '${CurrencyFormatter.formatMediumDate(booking.checkOutDate)}',
              style: AppTypography.titleMedium(),
            ),
            const SizedBox(height: 4),
            Text(
              'Room ${booking.roomNumber} · ${booking.nights} nights · '
              '${booking.guests} guests',
              style: AppTypography.bodyMedium(),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              CurrencyFormatter.formatEtb(booking.totalAmountEtb),
              style: AppTypography.mono(color: AppColors.goldHover)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  final VoidCallback onStart;

  const _EmptyHistory({required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.hotel_outlined, size: 72, color: AppColors.emerald),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No reservations yet',
            style: AppTypography.headlineMedium(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Your confirmed reservations will appear here.',
            style: AppTypography.bodyMedium(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          ElevatedButton(
            onPressed: onStart,
            child: const Text('Make a Reservation'),
          ),
        ],
      ),
    );
  }
}

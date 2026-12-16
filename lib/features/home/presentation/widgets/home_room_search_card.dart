import 'package:flutter/material.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';

/// Interactive availability search widget for Check-in, Check-out, Guests, and Rooms.
class HomeRoomSearchCard extends StatelessWidget {
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int nights;
  final int guests;
  final int roomsCount;
  final ValueChanged<DateTime> onCheckInSelected;
  final ValueChanged<DateTime> onCheckOutSelected;
  final VoidCallback onIncrementGuests;
  final VoidCallback onDecrementGuests;
  final VoidCallback onIncrementRooms;
  final VoidCallback onDecrementRooms;
  final VoidCallback onSearchTap;

  const HomeRoomSearchCard({
    super.key,
    required this.checkInDate,
    required this.checkOutDate,
    required this.nights,
    required this.guests,
    required this.roomsCount,
    required this.onCheckInSelected,
    required this.onCheckOutSelected,
    required this.onIncrementGuests,
    required this.onDecrementGuests,
    required this.onIncrementRooms,
    required this.onDecrementRooms,
    required this.onSearchTap,
  });

  Future<void> _pickDate(
    BuildContext context, {
    required DateTime initialDate,
    required DateTime firstDate,
    required ValueChanged<DateTime> onSelected,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.emerald,
                  secondary: AppColors.gold,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      onSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.borderWarm),
        boxShadow: [
          BoxShadow(
            color: AppColors.emeraldDeep.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.search_rounded,
                size: 18,
                color: AppColors.goldHover,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Check Room Availability',
                  style: AppTypography.titleLarge().copyWith(fontSize: 17),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.goldPale,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  '$nights ${nights == 1 ? 'Night' : 'Nights'}',
                  style: AppTypography.mono(
                    color: AppColors.goldHover,
                  ).copyWith(fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Dates Row
          Row(
            children: [
              Expanded(
                child: _DateFieldTile(
                  label: 'Check-In (2:00 PM)',
                  value: CurrencyFormatter.formatShortDate(checkInDate),
                  onTap: () => _pickDate(
                    context,
                    initialDate: checkInDate,
                    firstDate: today,
                    onSelected: onCheckInSelected,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DateFieldTile(
                  label: 'Check-Out (11:00 AM)',
                  value: CurrencyFormatter.formatShortDate(checkOutDate),
                  onTap: () => _pickDate(
                    context,
                    initialDate: checkOutDate,
                    firstDate: checkInDate.add(const Duration(days: 1)),
                    onSelected: onCheckOutSelected,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Guests & Rooms Steppers Row
          Row(
            children: [
              Expanded(
                child: _StepperTile(
                  label: 'Guests',
                  value: guests,
                  icon: Icons.people_outline_rounded,
                  onIncrement: onIncrementGuests,
                  onDecrement: onDecrementGuests,
                  canDecrement: guests > 1,
                  canIncrement: guests < 8,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StepperTile(
                  label: 'Rooms',
                  value: roomsCount,
                  icon: Icons.bed_outlined,
                  onIncrement: onIncrementRooms,
                  onDecrement: onDecrementRooms,
                  canDecrement: roomsCount > 1,
                  canIncrement: roomsCount < 4,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SumeyaPrimaryButton(
            label: 'Search Availability',
            backgroundColor: AppColors.emerald,
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: onSearchTap,
          ),
        ],
      ),
    );
  }
}

class _DateFieldTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateFieldTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.ivory,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.borderWarm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.bodyMedium(
                color: AppColors.textMuted,
              ).copyWith(fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  size: 15,
                  color: AppColors.goldHover,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    value,
                    style: AppTypography.titleMedium(
                      color: AppColors.emerald,
                    ).copyWith(fontSize: 13.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperTile extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool canIncrement;
  final bool canDecrement;

  const _StepperTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onIncrement,
    required this.onDecrement,
    required this.canIncrement,
    required this.canDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: AppColors.goldHover),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppTypography.bodyMedium(
                  color: AppColors.textMuted,
                ).copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StepperIconButton(
                icon: Icons.remove_rounded,
                enabled: canDecrement,
                onTap: onDecrement,
              ),
              Text(
                '$value',
                style: AppTypography.mono(
                  color: AppColors.emerald,
                ).copyWith(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              _StepperIconButton(
                icon: Icons.add_rounded,
                enabled: canIncrement,
                onTap: onIncrement,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepperIconButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepperIconButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: enabled ? AppColors.white : AppColors.sand,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(
            color: enabled ? AppColors.border : AppColors.borderWarm,
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? AppColors.emerald : AppColors.textMuted,
        ),
      ),
    );
  }
}

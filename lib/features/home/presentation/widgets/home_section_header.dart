import 'package:flutter/material.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';

/// Reusable section heading with eyebrow, serif title, and optional action link.
class HomeSectionHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final bool darkBackground;

  const HomeSectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.actionLabel,
    this.onActionTap,
    this.darkBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: AppTypography.labelSmall(
                  color: darkBackground ? AppColors.goldSoft : AppColors.goldHover,
                ).copyWith(letterSpacing: 0.6),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: AppTypography.headlineMedium(
                  color: darkBackground ? AppColors.white : AppColors.emerald,
                ),
              ),
            ],
          ),
        ),
        if (actionLabel != null && onActionTap != null)
          TextButton(
            onPressed: onActionTap,
            style: TextButton.styleFrom(
              foregroundColor:
                  darkBackground ? AppColors.goldLight : AppColors.emerald,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel!,
                  style: AppTypography.labelLarge(
                    color: darkBackground
                        ? AppColors.goldLight
                        : AppColors.emerald,
                  ).copyWith(fontSize: 13),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_rounded, size: 15),
              ],
            ),
          ),
      ],
    );
  }
}

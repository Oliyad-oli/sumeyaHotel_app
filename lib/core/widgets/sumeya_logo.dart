import 'package:flutter/material.dart';
import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';

/// Official Sumeya Hotel emblem framed in an ivory medallion with a subtle gold border.
/// Reuses the exact double-crescent mark from the website favicon and logo.
class SumeyaLogo extends StatelessWidget {
  final double size;
  final bool showGoldRing;
  final bool elevated;

  const SumeyaLogo({
    super.key,
    this.size = 88,
    this.showGoldRing = true,
    this.elevated = true,
  });

  @override
  Widget build(BuildContext context) {
    final padding = size * 0.14;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white,
        border: showGoldRing
            ? Border.all(
                color: AppColors.gold.withValues(alpha: 0.75),
                width: size > 64 ? 2.5 : 1.5,
              )
            : Border.all(color: AppColors.borderWarm),
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: AppColors.emeraldDeep.withValues(alpha: 0.28),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.18),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      padding: EdgeInsets.all(padding),
      child: ClipOval(
        child: Image.asset(
          AppAssets.logo,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.apartment_rounded,
              size: size * 0.5,
              color: AppColors.crimson,
            );
          },
        ),
      ),
    );
  }
}

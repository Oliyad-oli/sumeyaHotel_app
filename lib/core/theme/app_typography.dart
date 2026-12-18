import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';

/// Typography system matching Sumeya Hotel's Fraunces serif headings
/// and Plus Jakarta Sans UI/body text.
///
/// Every style is memoized per (variant, color) so rebuilds reuse cached
/// TextStyle objects instead of re-running GoogleFonts loaders on each
/// widget build. This keeps large screens such as the admin dashboard and
/// DevicePreview device switches responsive.
class AppTypography {
  AppTypography._();

  static final Map<String, TextStyle> _cache = {};

  static TextStyle _cached(
    String key,
    TextStyle Function() build,
  ) =>
      _cache.putIfAbsent(key, build);

  /// Warms every cached style once so GoogleFonts registers its font loaders
  /// a single time during startup rather than during scrolling.
  static void warmUp() {
    displayLarge();
    headlineLarge();
    headlineMedium();
    titleLarge();
    titleMedium();
    bodyLarge();
    bodyMedium();
    labelLarge();
    labelSmall();
    mono();
  }

  static TextStyle displayLarge({Color color = AppColors.emerald}) {
    return _cached(
      'displayLarge:${color.toARGB32()}',
      () => GoogleFonts.fraunces(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.12,
        letterSpacing: -0.4,
        color: color,
      ),
    );
  }

  static TextStyle headlineLarge({Color color = AppColors.emerald}) {
    return _cached(
      'headlineLarge:${color.toARGB32()}',
      () => GoogleFonts.fraunces(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 1.18,
        letterSpacing: -0.3,
        color: color,
      ),
    );
  }

  static TextStyle headlineMedium({Color color = AppColors.emerald}) {
    return _cached(
      'headlineMedium:${color.toARGB32()}',
      () => GoogleFonts.fraunces(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.22,
        color: color,
      ),
    );
  }

  static TextStyle titleLarge({Color color = AppColors.emerald}) {
    return _cached(
      'titleLarge:${color.toARGB32()}',
      () => GoogleFonts.fraunces(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.28,
        color: color,
      ),
    );
  }

  static TextStyle titleMedium({Color color = AppColors.slate}) {
    return _cached(
      'titleMedium:${color.toARGB32()}',
      () => GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: color,
      ),
    );
  }

  static TextStyle bodyLarge({Color color = AppColors.slate}) {
    return _cached(
      'bodyLarge:${color.toARGB32()}',
      () => GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: color,
      ),
    );
  }

  static TextStyle bodyMedium({Color color = AppColors.slateMuted}) {
    return _cached(
      'bodyMedium:${color.toARGB32()}',
      () => GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color,
      ),
    );
  }

  static TextStyle labelLarge({Color color = AppColors.white}) {
    return _cached(
      'labelLarge:${color.toARGB32()}',
      () => GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: color,
      ),
    );
  }

  static TextStyle labelSmall({Color color = AppColors.gold}) {
    return _cached(
      'labelSmall:${color.toARGB32()}',
      () => GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: color,
      ),
    );
  }

  static TextStyle mono({Color color = AppColors.emerald}) {
    return _cached(
      'mono:${color.toARGB32()}',
      () => GoogleFonts.jetBrainsMono(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: color,
      ),
    );
  }
}

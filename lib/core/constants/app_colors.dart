import 'package:flutter/material.dart';

/// Brand color palette derived directly from the Sumeya Hotel website CSS theme.
class AppColors {
  AppColors._();

  // Primary Brand Emerald
  static const Color emerald = Color(0xFF0F3D3E);
  static const Color emeraldDeep = Color(0xFF0A292A);
  static const Color emeraldRich = Color(0xFF134E4F);
  static const Color emeraldSoft = Color(0xFFE6EEEE);

  // Signature Warm Gold
  static const Color gold = Color(0xFFC59B27);
  static const Color goldHover = Color(0xFFAD861E);
  static const Color goldSoft = Color(0xFFE2BE5B);
  static const Color goldLight = Color(0xFFF2D77E);
  static const Color goldPale = Color(0xFFFBF5E4);

  // Facade & Logo Crimson Accent
  static const Color crimson = Color(0xFF7E1D28);
  static const Color crimsonLight = Color(0xFFB91C1C);

  // Neutral Surfaces & Text
  static const Color ivory = Color(0xFFFAF8F5);
  static const Color sand = Color(0xFFF2EFE9);
  static const Color white = Color(0xFFFFFFFF);
  static const Color slate = Color(0xFF1E293B);
  static const Color slateMuted = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderWarm = Color(0xFFE7E2D8);

  // Semantic Status Colors
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF0284C7);
}

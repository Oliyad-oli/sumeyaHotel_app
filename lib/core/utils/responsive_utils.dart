import 'package:flutter/widgets.dart';

/// Breakpoint helpers for adapting layouts across compact phones, standard phones, and tablets.
class ResponsiveUtils {
  ResponsiveUtils._();

  static bool isCompactHeight(BuildContext context) =>
      MediaQuery.sizeOf(context).height < 700;

  static bool isTabletOrLarger(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 600;

  static double maxContentWidth(BuildContext context) =>
      isTabletOrLarger(context) ? 560.0 : double.infinity;
}

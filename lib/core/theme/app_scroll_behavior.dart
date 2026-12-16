import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Custom scroll behavior enabling mouse drag, trackpad, touch, and stylus
/// scrolling across Flutter Web and desktop platforms alongside wheel scrolling.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}

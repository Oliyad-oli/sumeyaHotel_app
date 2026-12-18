import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sumeya_hotel_app/app.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Avoid per-widget network font fetch storms in debug sessions; cached or
  // bundled fonts are used instead so the UI thread stays responsive.
  GoogleFonts.config.allowRuntimeFetching = kReleaseMode;
  AppTypography.warmUp();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const ProviderScope(
        child: SumeyaHotelApp(),
      ),
    ),
  );
}

import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sumeya_hotel_app/app.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Allow runtime font fetching so GoogleFonts can load Plus Jakarta Sans
  // cleanly in debug/dev builds when fonts are not bundled locally.
  GoogleFonts.config.allowRuntimeFetching = true;
  try {
    AppTypography.warmUp();
  } catch (_) {
    // Fall back to default typography if font loading fails.
  }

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

  try {
    await SupabaseService.initialize();
  } catch (e, st) {
    debugPrint('Supabase initialization failed: $e');
    debugPrint('$st');
  }

  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const ProviderScope(
        child: SumeyaHotelApp(),
      ),
    ),
  );
}

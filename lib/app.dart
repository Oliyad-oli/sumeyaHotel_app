import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_strings.dart';
import 'package:sumeya_hotel_app/core/routing/app_router.dart';
import 'package:sumeya_hotel_app/core/theme/app_scroll_behavior.dart';
import 'package:sumeya_hotel_app/core/theme/app_theme.dart';

/// Root widget for the Sumeya Hotel mobile application.
class SumeyaHotelApp extends ConsumerWidget {
  const SumeyaHotelApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppStrings.hotelName,
      debugShowCheckedModeBanner: false,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      scrollBehavior: const AppScrollBehavior(),
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}

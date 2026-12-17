/// Centralized route path constants for Sumeya Hotel navigation.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String rooms = '/rooms';
  static const String roomDetails = '/rooms/:id';

  static String roomDetailsPath(String categoryId) => '/rooms/$categoryId';
}

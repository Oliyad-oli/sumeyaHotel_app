/// Centralized route path constants for Sumeya Hotel navigation.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String rooms = '/rooms';
  static const String roomDetails = '/rooms/:id';
  static const String booking = '/bookings';
  static const String bookingHistory = '/bookings/history';
  static const String bookingDetails = '/bookings/details/:id';

  static String roomDetailsPath(String categoryId) => '/rooms/$categoryId';
  static String bookingPath(String categoryId) =>
      '/bookings?categoryId=$categoryId';
  static String bookingDetailsPath(String bookingId) =>
      '/bookings/details/$bookingId';
}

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
  static const String auth = '/auth';
  static const String login = '/login';
  static const String register = '/register';
  static const String profile = '/profile';
  static const String services = '/services';
  static const String serviceDetails = '/services/:id';
  static const String restaurant = '/restaurant';
  static const String notifications = '/notifications';
  static const String adminDashboard = '/admin';
  static const String cashierDashboard = '/cashier';
  static const String managerDashboard = '/manager';
  static const String contact = '/contact';
  static const String settings = '/settings';
  static const String resetPassword = '/auth/reset-password';
  static const String roleAccess = '/role-access/:role';

  static String roomDetailsPath(String categoryId) => '/rooms/$categoryId';
  static String bookingPath(String categoryId) =>
      '/bookings?categoryId=$categoryId';
  static String bookingDetailsPath(String bookingId) =>
      '/bookings/details/$bookingId';
  static String roleAccessPath(String role) => '/role-access/$role';
  static String serviceDetailsPath(String serviceId) => '/services/$serviceId';
}

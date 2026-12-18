import 'package:intl/intl.dart';

/// Formatting helpers for ETB prices and reservation dates.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _etbFormat = NumberFormat('#,##0', 'en_US');
  static final DateFormat _shortDateFormat = DateFormat('EEE, MMM d');
  static final DateFormat _mediumDateFormat = DateFormat('MMM d, yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('MMM d, yyyy · h:mm a');

  static String formatEtb(num amount) => 'ETB ${_etbFormat.format(amount)}';

  static String formatShortDate(DateTime date) => _shortDateFormat.format(date);

  static String formatMediumDate(DateTime date) => _mediumDateFormat.format(date);

  static String formatDateTime(DateTime date) => _dateTimeFormat.format(date);
}

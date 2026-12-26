import 'package:intl/intl.dart';

abstract final class AppFormatters {
  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _inrDecimalFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static String inr(num amount, {bool showDecimals = false}) {
    if (showDecimals && amount % 1 != 0) {
      return _inrDecimalFormat.format(amount);
    }
    return _inrFormat.format(amount.round());
  }

  static String shortDay(DateTime date) => DateFormat('EEE').format(date);

  static String dayMonth(DateTime date) => DateFormat('d MMM').format(date);

  static String fullDate(DateTime date) => DateFormat('EEE, d MMM').format(date);

  static String dateTime(DateTime date) => DateFormat('d MMM, h:mm a').format(date);

  static String timeOnly(DateTime date) => DateFormat('h:mm a').format(date);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

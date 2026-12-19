import 'package:intl/intl.dart';

/// Common formatting helpers for currency and date/time display.
class Converters {
  /// Formats [number] as Kuwaiti Dinar (`د.ك.`) with one decimal place.
  static String formatCurrency(double number) {
    return NumberFormat.currency(
      locale: 'en_US',
      symbol: 'د.ك.',
      customPattern: '#,##0.0 ¤',
    ).format(number);
  }

  /// Formats [dateTime] using the pattern `yyyy-MM-dd – kk:mm`.
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('yyyy-MM-dd – kk:mm').format(dateTime);
  }
}

import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _formatter = NumberFormat('#,##0.00', 'en_US');
  static final NumberFormat _formatterNoDecimal =
      NumberFormat('#,##0', 'en_US');

  /// Format amount with comma separators and 2 decimal places
  /// Example: 1234567.89 -> "1,234,567.89"
  static String format(double amount, {bool showDecimals = true}) {
    if (showDecimals) {
      return _formatter.format(amount);
    }
    return _formatterNoDecimal.format(amount);
  }

  /// Format amount with currency symbol
  /// Example: 1234567.89 -> "₦1,234,567.89"
  static String formatWithSymbol(double amount, {bool showDecimals = true}) {
    return '₦${format(amount, showDecimals: showDecimals)}';
  }
}

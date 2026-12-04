import 'package:intl/intl.dart';

/// Locale-aware formatting helpers powered by `intl`.
abstract final class AppFormatters {
  static String shortDate(DateTime date, String localeCode) =>
      DateFormat.yMMMd(localeCode).format(date);

  static String currency(
    num amount,
    String localeCode, {
    String symbol = 'EGP',
  }) => NumberFormat.currency(
    locale: localeCode,
    symbol: '$symbol ',
    decimalDigits: amount % 1 == 0 ? 0 : 2,
  ).format(amount);
}

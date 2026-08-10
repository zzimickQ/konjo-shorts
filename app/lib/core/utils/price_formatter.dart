import 'package:intl/intl.dart';

/// Formats an integer price stored in cents (e.g. 499 -> "$4.99").
String formatPrice(int cents) {
  final currency = NumberFormat.simpleCurrency(locale: 'en_US');
  return currency.format(cents / 100);
}

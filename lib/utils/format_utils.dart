import 'package:intl/intl.dart';

String formatMonetary(double amount) {
  final format = NumberFormat.currency(
    locale: 'fr_FR',
    symbol: 'F CFA',
    decimalDigits: 0,
  );
  return format.format(amount);
}

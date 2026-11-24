import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final NumberFormat _decimalFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 2,
  );

  /// Format angka ke Rupiah tanpa desimal jika bulat: Rp 50.000
  static String format(num? amount, {bool showDecimals = false}) {
    if (amount == null) return 'Rp 0';
    if (showDecimals || (amount % 1 != 0)) {
      return _decimalFormatter.format(amount);
    }
    return _formatter.format(amount);
  }

  /// Format angka murni tanpa symbol: 50.000
  static String formatWithoutSymbol(num? amount) {
    if (amount == null) return '0';
    final f = NumberFormat('#,###', 'id_ID');
    return f.format(amount);
  }
}

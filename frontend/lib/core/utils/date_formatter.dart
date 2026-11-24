import 'package:intl/intl.dart';

class DateFormatter {
  static final DateFormat _shortDate = DateFormat('dd MMM yyyy', 'id_ID');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy', 'id_ID');
  static final DateFormat _dayMonth = DateFormat('dd MMM', 'id_ID');

  /// Format: 24 Nov 2026
  static String formatShort(DateTime? date) {
    if (date == null) return '-';
    return _shortDate.format(date);
  }

  /// Format string ISO: 2026-11-24 -> 24 Nov 2026
  static String formatString(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return _shortDate.format(date);
    } catch (_) {
      return dateStr;
    }
  }

  /// Format: November 2026
  static String formatMonthYear(DateTime? date) {
    if (date == null) return '-';
    return _monthYear.format(date);
  }

  /// Format: 24 Nov
  static String formatDayMonth(DateTime? date) {
    if (date == null) return '-';
    return _dayMonth.format(date);
  }
}

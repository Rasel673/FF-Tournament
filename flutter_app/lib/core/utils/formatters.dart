import 'package:intl/intl.dart';

class Formatters {
  static String formatCurrency(num amount) {
    return '${NumberFormat('#,##0').format(amount)} BDT';
  }

  static String formatCurrencyTaka(num amount) {
    return '৳${NumberFormat('#,##0').format(amount)}';
  }

  static String currency(num amount) {
    return formatCurrencyTaka(amount);
  }

  static String formatDate(DateTime? dateTime) {
    if (dateTime == null) return '';
    return DateFormat('d MMM yyyy, h:mm a').format(dateTime);
  }

  static String date(DateTime? dateTime) {
    return formatDate(dateTime);
  }

  static String formatShortDate(DateTime? dateTime) {
    if (dateTime == null) return '';
    return DateFormat('d MMM, h:mm a').format(dateTime);
  }

  static String shortDate(DateTime? dateTime) {
    return formatShortDate(dateTime);
  }

  static String formatTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    return DateFormat('h:mm a').format(dateTime);
  }

  static String time(DateTime? dateTime) {
    return formatTime(dateTime);
  }

  static String formatDuration(int totalSeconds) {
    if (totalSeconds <= 0) return 'Live Now / Started';
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    return '${hours}h : ${minutes.toString().padLeft(2, '0')}m : ${seconds.toString().padLeft(2, '0')}s';
  }
}

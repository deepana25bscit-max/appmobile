import 'package:intl/intl.dart';

abstract final class AppFormatters {
  static final DateFormat _shortDate = DateFormat('dd MMM yyyy');
  static final DateFormat _dateTime = DateFormat('dd MMM yyyy, hh:mm a');

  static String shortDate(DateTime date) => _shortDate.format(date);

  static String dateTime(DateTime date) => _dateTime.format(date);

  static String fee(double amount) =>
      amount == 0 ? 'Free' : '₹${amount.toStringAsFixed(0)}';

  static String fileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

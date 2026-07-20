import 'package:intl/intl.dart';

/// Small date/time formatting helpers used across the app.
class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _date = DateFormat('yyyy-MM-dd');
  static final DateFormat _dateTime = DateFormat('yyyy-MM-dd HH:mm');

  static String formatDate(DateTime? value) =>
      value == null ? '—' : _date.format(value);

  static String formatDateTime(DateTime? value) =>
      value == null ? '—' : _dateTime.format(value);

  /// Whole-day difference used for relative labels.
  static String relativeShort(DateTime? value) {
    if (value == null) return '—';
    final diff = DateTime.now().difference(value);
    if (diff.inDays >= 1) return '${diff.inDays}d ago';
    if (diff.inHours >= 1) return '${diff.inHours}h ago';
    if (diff.inMinutes >= 1) return '${diff.inMinutes}m ago';
    return 'just now';
  }
}

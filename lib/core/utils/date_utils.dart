import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayDate = DateFormat('EEE, dd MMM yyyy');
  static final DateFormat _shortDate = DateFormat('dd MMM yyyy');
  static final DateFormat _liveTime = DateFormat('hh:mm:ss a');
  static final DateFormat _shortTime = DateFormat('hh:mm a');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy');

  static String toIsoDate(DateTime date) => _isoDate.format(date);

  static DateTime parseIsoDate(String value) => _isoDate.parseStrict(value);

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String formatDisplayDate(DateTime date) => _displayDate.format(date);

  static String formatShortDate(DateTime date) => _shortDate.format(date);

  static String formatLiveTime(DateTime date) => _liveTime.format(date);

  static String formatShortTime(DateTime date) => _shortTime.format(date);

  static String formatMonthYear(DateTime date) => _monthYear.format(date);

  static bool isUpcomingOrToday(DateTime date) {
    final today = dateOnly(DateTime.now());
    final target = dateOnly(date);
    return !target.isBefore(today);
  }
}

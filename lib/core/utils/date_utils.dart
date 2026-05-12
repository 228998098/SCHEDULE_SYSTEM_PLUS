import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static String toIsoDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String toIsoDateTime(DateTime dateTime) {
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime);
  }

  static DateTime? parseIsoDate(String value) {
    try {
      return DateFormat('yyyy-MM-dd').parse(value);
    } catch (_) {
      return null;
    }
  }

  static DateTime? parseIsoDateTime(String value) {
    try {
      return DateFormat('yyyy-MM-dd HH:mm:ss').parse(value);
    } catch (_) {
      return null;
    }
  }

  static String formatTime(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
  }

  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String formatChineseDate(DateTime date) {
    return DateFormat('M月d日').format(date);
  }

  static String formatChineseWeekday(DateTime date) {
    const weekdays = ['一', '二', '三', '四', '五', '六', '日'];
    return '周${weekdays[date.weekday - 1]}';
  }

  static String formatChineseDateTime(DateTime dateTime) {
    return '${formatChineseDate(dateTime)} ${formatTime(dateTime)}';
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool isToday(DateTime date) {
    return isSameDay(date, DateTime.now());
  }

  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59);
  }

  static DateTime startOfWeek(DateTime date) {
    final daysToSubtract = date.weekday - DateTime.monday;
    return startOfDay(date.subtract(Duration(days: daysToSubtract)));
  }

  static DateTime endOfWeek(DateTime date) {
    final daysToAdd = DateTime.sunday - date.weekday;
    return endOfDay(date.add(Duration(days: daysToAdd)));
  }

  static List<DateTime> getWeekDays(DateTime date) {
    final start = startOfWeek(date);
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }

  static int daysBetween(DateTime a, DateTime b) {
    return b.difference(a).inDays.abs();
  }

  static int minutesBetween(DateTime a, DateTime b) {
    return b.difference(a).inMinutes.abs();
  }

  static Duration timeBetween(String startTime, String endTime) {
    final format = DateFormat('HH:mm');
    final start = format.parse(startTime);
    final end = format.parse(endTime);
    return end.difference(start);
  }

  static bool isTimeInRange(String time, String start, String end) {
    final format = DateFormat('HH:mm');
    final t = format.parse(time);
    final s = format.parse(start);
    final e = format.parse(end);
    return t.isAfter(s) && t.isBefore(e);
  }

  static List<String> generateTimeSlots({
    required String startTime,
    required String endTime,
    required int intervalMinutes,
  }) {
    final format = DateFormat('HH:mm');
    final start = format.parse(startTime);
    final end = format.parse(endTime);
    final slots = <String>[];
    var current = start;
    while (!current.isAfter(end)) {
      slots.add(format.format(current));
      current = current.add(Duration(minutes: intervalMinutes));
    }
    return slots;
  }

  static bool isValidTimeRange(String start, String end) {
    final format = DateFormat('HH:mm');
    try {
      final s = format.parse(start);
      final e = format.parse(end);
      return e.isAfter(s);
    } catch (_) {
      return false;
    }
  }
}
import 'package:intl/intl.dart';

class DateHelpers {
  static String formatDay(DateTime date) => DateFormat('EEE').format(date);

  static String formatFullDate(DateTime date) =>
      DateFormat('EEEE, MMM d').format(date);

  static String formatMonthYear(DateTime date) =>
      DateFormat('MMMM yyyy').format(date);

  static DateTime getWeekStart(DateTime date) {
    final weekday = date.weekday;
    return DateTime(date.year, date.month, date.day - (weekday - 1));
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isToday(DateTime date) => isSameDay(date, DateTime.now());

  static DateTime getDateKey(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static int getDaysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;

  static DateTime getFirstDayOfMonth(int year, int month) =>
      DateTime(year, month, 1);

  static List<DateTime> getMonthDays(int year, int month) {
    final daysInMonth = getDaysInMonth(year, month);
    return List.generate(
      daysInMonth,
      (index) => DateTime(year, month, index + 1),
    );
  }

  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }
}

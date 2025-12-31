class WeekUtils {
  static DateTime getStartOfWeek(DateTime date) {
    final weekday = date.weekday;
    return DateTime(date.year, date.month, date.day)
        .subtract(Duration(days: weekday - 1));
  }

  static bool isFromPreviousWeek(DateTime entryDate, DateTime now) {
    final currentWeekStart = getStartOfWeek(now);
    return entryDate.isBefore(currentWeekStart);
  }

  static Duration getTimeUntilNextWeek(DateTime now) {
    final nextWeekStart =
        getStartOfWeek(now).add(const Duration(days: 7));
    return nextWeekStart.difference(now);
  }

  static String formatCountdown(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    
    if (days > 0) {
      return '$days day${days != 1 ? 's' : ''}, $hours hour${hours != 1 ? 's' : ''}';
    } else if (hours > 0) {
      return '$hours hour${hours != 1 ? 's' : ''}, $minutes minute${minutes != 1 ? 's' : ''}';
    } else {
      return '$minutes minute${minutes != 1 ? 's' : ''}';
    }
  }
}
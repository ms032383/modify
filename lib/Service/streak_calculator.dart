import 'package:modify/Models/model.dart';

class StreakCalculator {
  // Calculate current streak from list of entries
  static int calculateStreak(List<MoodEntry> entries) {
    if (entries.isEmpty) return 0;

    // Sort entries by date (newest first)
    entries.sort((a, b) => b.date.compareTo(a.date));

    int streak = 0;
    DateTime currentDate = DateTime.now();

    // Check if the most recent entry is from today
    if (_isSameDay(entries.first.date, currentDate)) {
      streak = 1;
      currentDate = currentDate.subtract(const Duration(days: 1));
    } else if (_isSameDay(entries.first.date, currentDate.subtract(const Duration(days: 1)))) {
      streak = 1;
      currentDate = currentDate.subtract(const Duration(days: 2));
    } else {
      // Most recent entry is older than yesterday, no streak
      return 0;
    }

    // Check previous days for consecutive entries
    for (int i = 1; i < entries.length; i++) {
      if (_isSameDay(entries[i].date, currentDate)) {
        streak++;
        currentDate = currentDate.subtract(const Duration(days: 1));
      } else if (entries[i].date.isBefore(currentDate)) {
        // There's a gap in the streak
        break;
      }
    }

    return streak;
  }

  // Helper function to check if two dates are the same day
  static bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  // Check if user has already submitted an entry today
  static bool hasSubmittedToday(List<MoodEntry> entries) {
    if (entries.isEmpty) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Sort entries by date (newest first)
    entries.sort((a, b) => b.date.compareTo(a.date));

    return _isSameDay(entries.first.date, today);
  }
}
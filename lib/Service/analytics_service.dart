import 'package:modify/Models/model.dart';

class AnalyticsService {
  static Map<String, dynamic> generateMoodInsights(List<MoodEntry> entries) {
    if (entries.isEmpty) return {};

    // Mood frequency analysis
    Map<String, int> moodFrequency = {};
    for (var entry in entries) {
      moodFrequency.update(
          entry.PredictedMood,
              (value) => value + 1,
          ifAbsent: () => 1
      );
    }

    // Correlation analysis
    Map<String, double> moodCorrelations = {};
    if (entries.length > 5) {
      moodCorrelations['Sleep Impact'] = _calculateCorrelation(entries, (e) => e.sleepQuality);
      moodCorrelations['Stress Impact'] = _calculateCorrelation(entries, (e) => e.StressLevel);
      moodCorrelations['Activity Impact'] = _calculateCorrelation(entries, (e) => e.physicalQulity);
    }

    // Weekly patterns
    Map<String, int> weeklyPatterns = _analyzeWeeklyPatterns(entries);

    return {
      'moodFrequency': moodFrequency,
      'correlations': moodCorrelations,
      'weeklyPatterns': weeklyPatterns,
      'totalEntries': entries.length,
    };
  }

  static double _calculateCorrelation(List<MoodEntry> entries, int Function(MoodEntry) getValue) {
    if (entries.length < 2) return 0.0;

    double total = 0.0;
    for (var entry in entries) {
      total += getValue(entry);
    }

    return total / entries.length;
  }

  static Map<String, int> _analyzeWeeklyPatterns(List<MoodEntry> entries) {
    Map<String, int> patterns = {
      'Monday': 0, 'Tuesday': 0, 'Wednesday': 0,
      'Thursday': 0, 'Friday': 0, 'Saturday': 0, 'Sunday': 0
    };

    for (var entry in entries) {
      String day = _getDayName(entry.date.weekday);
      patterns.update(day, (value) => value + 1, ifAbsent: () => 1);
    }

    return patterns;
  }

  static String _getDayName(int weekday) {
    switch (weekday) {
      case 1: return 'Monday';
      case 2: return 'Tuesday';
      case 3: return 'Wednesday';
      case 4: return 'Thursday';
      case 5: return 'Friday';
      case 6: return 'Saturday';
      case 7: return 'Sunday';
      default: return 'Unknown';
    }
  }

// Remove the prepareChartData method since we're using fl_chart now
}
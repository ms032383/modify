import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:modify/Models/model.dart';

class ChartService {
  static LineChartData createMoodTrendChart(List<MoodEntry> entries, bool isDark) {
    if (entries.isEmpty) {
      return _createEmptyChart(isDark);
    }

    // Process data for chart
    final spots = _processMoodData(entries);

    return LineChartData(
      gridData: FlGridData(show: false),
      titlesData: FlTitlesData(show: false),
      borderData: FlBorderData(show: false),
      minX: 0,
      maxX: spots.length > 1 ? spots.length - 1 : 1,
      minY: 0,
      maxY: 10,
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: isDark ? const Color(0xFF9C89FF) : const Color(0xFF7B61FF),
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(show: false),
          belowBarData: BarAreaData(show: false),
        ),
      ],
    );
  }

  static List<FlSpot> _processMoodData(List<MoodEntry> entries) {
    // Sort entries by date
    entries.sort((a, b) => a.date.compareTo(b.date));

    List<FlSpot> spots = [];

    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final moodValue = _moodToValue(entry.PredictedMood);
      spots.add(FlSpot(i.toDouble(), moodValue.toDouble()));
    }

    return spots;
  }

  static int _moodToValue(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy': return 8;
      case 'calm': return 7;
      case 'energetic': return 6;
      case 'anxious': return 4;
      case 'sad': return 3;
      default: return 5;
    }
  }

  static LineChartData _createEmptyChart(bool isDark) {
    return LineChartData(
      gridData: FlGridData(show: false),
      titlesData: FlTitlesData(show: false),
      borderData: FlBorderData(show: false),
      minX: 0,
      maxX: 1,
      minY: 0,
      maxY: 10,
      lineBarsData: [
        LineChartBarData(
          spots: [FlSpot(0, 5), FlSpot(1, 5)],
          isCurved: true,
          color: Colors.grey,
          barWidth: 2,
          isStrokeCapRound: true,
          dotData: FlDotData(show: false),
        ),
      ],
    );
  }

  static PieChartData createMoodDistributionChart(List<MoodEntry> entries, bool isDark) {
    if (entries.isEmpty) {
      return _createEmptyPieChart();
    }

    final moodCounts = _countMoodDistribution(entries);
    final sections = _createPieSections(moodCounts, isDark);

    return PieChartData(
      sections: sections,
      centerSpaceRadius: 40,
      sectionsSpace: 2,
    );
  }

  static Map<String, int> _countMoodDistribution(List<MoodEntry> entries) {
    Map<String, int> counts = {
      'happy': 0,
      'calm': 0,
      'energetic': 0,
      'anxious': 0,
      'sad': 0,
    };

    for (var entry in entries) {
      final mood = entry.PredictedMood.toLowerCase();
      if (counts.containsKey(mood)) {
        counts[mood] = counts[mood]! + 1;
      }
    }

    return counts;
  }

  static List<PieChartSectionData> _createPieSections(Map<String, int> counts, bool isDark) {
    final colors = [
      const Color(0xFF4CAF50), // happy - green
      const Color(0xFF2196F3), // calm - blue
      const Color(0xFFFF9800), // energetic - orange
      const Color(0xFFF44336), // anxious - red
      const Color(0xFF9C27B0), // sad - purple
    ];

    List<PieChartSectionData> sections = [];
    int colorIndex = 0;
    int total = counts.values.fold(0, (sum, count) => sum + count);

    counts.forEach((mood, count) {
      if (count > 0) {
        sections.add(
          PieChartSectionData(
            color: colors[colorIndex],
            value: count.toDouble(),
            title: '${((count / total) * 100).round()}%',
            radius: 20,
            titleStyle: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        );
        colorIndex = (colorIndex + 1) % colors.length;
      }
    });

    return sections;
  }

  static PieChartData _createEmptyPieChart() {
    return PieChartData(
      sections: [
        PieChartSectionData(
          color: Colors.grey,
          value: 1,
          title: 'No data',
          radius: 20,
          titleStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
      centerSpaceRadius: 40,
    );
  }
}
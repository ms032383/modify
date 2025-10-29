import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:modify/Service/chart_service.dart';
import 'package:modify/Service/analytics_service.dart';
import 'package:modify/Models/model.dart';
import 'package:provider/provider.dart';

import 'package:hive/hive.dart';

import '../Theme/theme_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  List<MoodEntry> _entries = [];
  Map<String, dynamic> _insights = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    var box = Hive.box<MoodEntry>('modify');
    final entries = box.values.toList();

    setState(() {
      _entries = entries;
      _insights = AnalyticsService.generateMoodInsights(entries);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics & Insights'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: _entries.isEmpty
          ? const Center(child: Text('No data available yet. Start tracking your mood!'))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mood Trend Chart
            Text('Mood Trend', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
            const SizedBox(height: 10),
            Container(
              height: 200,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: LineChart(ChartService.createMoodTrendChart(_entries, isDark)),
            ),

            const SizedBox(height: 20),

            // Mood Distribution Chart
            Text('Mood Distribution', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
            const SizedBox(height: 10),
            Container(
              height: 200,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: PieChart(ChartService.createMoodDistributionChart(_entries, isDark)),
            ),

            const SizedBox(height: 20),

            // Insights
            Text('Insights', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
            const SizedBox(height: 10),
            _buildInsightsCard(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightsCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_insights['correlations'] != null)
            ..._buildCorrelationInsights(_insights['correlations'] as Map<String, double>, isDark),

          if (_insights['weeklyPatterns'] != null)
            ..._buildWeeklyPatternInsights(_insights['weeklyPatterns'] as Map<String, int>, isDark),
        ],
      ),
    );
  }

  List<Widget> _buildCorrelationInsights(Map<String, double> correlations, bool isDark) {
    return [
      Text('Correlation Insights', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
      const SizedBox(height: 8),
      for (var entry in correlations.entries)
        Text('• ${entry.key}: ${entry.value.toStringAsFixed(1)}/10', style: TextStyle(color: isDark ? Colors.grey[300] : Colors.grey[700])),
      const SizedBox(height: 16),
    ];
  }

  List<Widget> _buildWeeklyPatternInsights(Map<String, int> patterns, bool isDark) {
    final mostFrequent = patterns.entries.reduce((a, b) => a.value > b.value ? a : b);
    final leastFrequent = patterns.entries.reduce((a, b) => a.value < b.value ? a : b);

    return [
      Text('Weekly Patterns', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
      const SizedBox(height: 8),
      Text('• Most entries on: $mostFrequent', style: TextStyle(color: isDark ? Colors.grey[300] : Colors.grey[700])),
      Text('• Least entries on: $leastFrequent', style: TextStyle(color: isDark ? Colors.grey[300] : Colors.grey[700])),
    ];
  }
}
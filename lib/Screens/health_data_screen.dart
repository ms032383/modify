import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Theme/theme_provider.dart';
import '../Service/demo_health_service.dart';

class HealthDataScreen extends StatefulWidget {
  const HealthDataScreen({super.key});

  @override
  State<HealthDataScreen> createState() => _HealthDataScreenState();
}

class _HealthDataScreenState extends State<HealthDataScreen> {
  Map<String, dynamic> _healthData = {};
  bool _isLoading = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadHealthData();
  }

  Future<void> _loadHealthData() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final data = await DemoHealthService.fetchHealthData();

      setState(() {
        _healthData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to load health data: $e';
      });
    }
  }

  // Since we're using demo data, permissions are not needed
  // but we'll keep this for the UI consistency
  Future<void> _requestPermissions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate permission request for demo purposes
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _isLoading = false;
        _error = 'Health permissions not available in demo mode';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Data'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadHealthData,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: _buildBody(isDark),
    );
  }

  Widget _buildBody(bool isDark) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error.isNotEmpty && !_healthData.containsKey('isDemo')) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Error: $_error',
              style: TextStyle(
                color: Colors.red,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadHealthData,
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Always show demo warning since we're only using demo data
          _buildDemoWarning(isDark),

          Text(
            'Health Summary',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 20),

          _buildHealthCard(
            icon: Icons.directions_walk,
            title: 'Steps',
            value: '${_healthData['steps'] ?? 0}',
            subtitle: 'steps today',
            color: Colors.blue,
            isDark: isDark,
          ),
          const SizedBox(height: 16),

          _buildHealthCard(
            icon: Icons.nightlight_round,
            title: 'Sleep',
            value: '${(_healthData['sleepHours'] ?? 0.0).toStringAsFixed(1)}',
            subtitle: 'hours last night',
            color: Colors.purple,
            isDark: isDark,
          ),
          const SizedBox(height: 16),

          _buildHealthCard(
            icon: Icons.favorite,
            title: 'Heart Rate',
            value: '${(_healthData['avgHeartRate'] ?? 0.0).toStringAsFixed(0)}',
            subtitle: 'bpm average',
            color: Colors.red,
            isDark: isDark,
          ),

          const SizedBox(height: 30),
          _buildInsights(_healthData, isDark),

          // Optionally show a "simulate real data" button instead of permissions
          _buildSimulateButton(),
        ],
      ),
    );
  }

  Widget _buildDemoWarning(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: isDark ? Colors.orange[800]?.withOpacity(0.2) : Colors.orange[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange),
      ),
      child: Row(
        children: [
          const Icon(Icons.info, color: Colors.orange),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Realistic demo data shown. In a production app, this would connect to actual health sensors.',
              style: TextStyle(
                color: isDark ? Colors.orange[300] : Colors.orange[800],
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimulateButton() {
    return Center(
      child: ElevatedButton.icon(
        onPressed: _loadHealthData,
        icon: const Icon(Icons.autorenew),
        label: const Text('Generate New Data'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildHealthCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required bool isDark,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    color: isDark ? Colors.grey[400] : Colors.grey[700],
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[500] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsights(Map<String, dynamic> data, bool isDark) {
    final steps = data['steps'] as int? ?? 0;
    final sleepHours = data['sleepHours'] as double? ?? 0.0;
    final heartRate = data['avgHeartRate'] as double? ?? 0.0;

    List<Widget> insights = [];

    if (steps > 8000) {
      insights.add(Text(
        '🎉 Excellent step count! You\'re very active today.',
        style: TextStyle(
          color: isDark ? Colors.green[300] : Colors.green[700],
          fontSize: 16,
        ),
      ));
    } else if (steps > 5000) {
      insights.add(Text(
        '👍 Good activity level. Keep moving throughout the day!',
        style: TextStyle(
          color: isDark ? Colors.blue[300] : Colors.blue[700],
          fontSize: 16,
        ),
      ));
    }

    if (sleepHours >= 7) {
      insights.add(const SizedBox(height: 8));
      insights.add(Text(
        '😴 Great sleep duration! Your body is well-rested.',
        style: TextStyle(
          color: isDark ? Colors.green[300] : Colors.green[700],
          fontSize: 16,
        ),
      ));
    } else if (sleepHours > 0) {
      insights.add(const SizedBox(height: 8));
      insights.add(Text(
        '💤 Consider getting more sleep for better mood and health.',
        style: TextStyle(
          color: isDark ? Colors.orange[300] : Colors.orange[700],
          fontSize: 16,
        ),
      ));
    }

    insights.add(const SizedBox(height: 8));
    insights.add(Text(
      '❤️ Your heart rate is ${heartRate < 70 ? 'excellent' : 'normal'} for resting state.',
      style: TextStyle(
        color: isDark ? Colors.pink[300] : Colors.pink[700],
        fontSize: 16,
      ),
    ));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Health Insights',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        ...insights,
      ],
    );
  }
}
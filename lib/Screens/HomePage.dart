import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:lottie/lottie.dart';
import 'package:modify/Models/model.dart';
import 'package:modify/Service/moodAnimation.dart';
import 'package:modify/Service/predict_mood.dart';
import 'package:modify/Service/streak_calculator.dart';
import 'package:provider/provider.dart';

import '../Theme/theme_provider.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  int sleepValue = 0;
  int _stresslevel = 0;
  int _phyActivity = 0;
  String _currentMood = '';
  bool _isSubmitted = false;
  int _currentStreak = 0;
  bool _hasSubmittedToday = false;

  @override
  void initState() {
    super.initState();
    _updateStreak();
  }

  void _updateStreak() async {
    var box = Hive.box<MoodEntry>('modify');
    List<MoodEntry> allEntries = box.values.toList();

    setState(() {
      _currentStreak = StreakCalculator.calculateStreak(allEntries);
      _hasSubmittedToday = StreakCalculator.hasSubmittedToday(allEntries);
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final bool isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF8F4FF),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Theme toggle at the top
              SizedBox(height: 20,),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Theme toggle (your existing code)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Light',
                        style: TextStyle(
                          color: isDark ? Colors.grey : Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Transform.scale(
                        scale: 0.8,
                        child: Switch(
                          value: isDark,
                          onChanged: (value) {
                            themeProvider.setThemeMode(
                                value ? ThemeMode.dark : ThemeMode.light
                            );
                          },
                          activeColor: const Color(0xFF7B61FF),
                          activeTrackColor: const Color(0xFF9C89FF).withOpacity(0.5),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Dark',
                        style: TextStyle(
                          color: isDark ? Colors.purple : Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  // Navigation buttons to Community and Health screens
                  Row(
                    children: [
                      // Health Data Button
                      IconButton(
                        icon: Icon(Icons.favorite, color: isDark ? Colors.white : Colors.red),
                        onPressed: () {
                          Navigator.pushNamed(context, '/health');
                        },
                        tooltip: 'Health Data',
                      ),

                      // Community Button
                      IconButton(
                        icon: Icon(Icons.group, color: isDark ? Colors.white : Colors.blue),
                        onPressed: () {
                          Navigator.pushNamed(context, '/community');
                        },
                        tooltip: 'Community',
                      ),
                    ],
                  ),
                ],
              ),


              // Streak display
              Center(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFEDE7FF),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_fire_department,
                        color: _currentStreak > 0 ? Colors.orange : Colors.grey,
                        size: 28,
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_currentStreak} day streak',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.deepPurple,
                            ),
                          ),
                          Text(
                            _hasSubmittedToday ? 'Today completed!' : 'Submit today to keep your streak!',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.grey[400] : Colors.deepPurple[300],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Header with anime-style title
              Center(
                child: Column(
                  children: [
                    Text(
                      'Mood Tracker',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.deepPurple,
                        shadows: [
                          Shadow(
                            blurRadius: 8.0,
                            color: (isDark ? Colors.purple : Colors.deepPurple).withOpacity(0.3),
                            offset: const Offset(2, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Track your daily feelings',
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark ? Colors.grey[400] : Colors.deepPurple[300],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),

              // Sleep Quality Card
              _buildAnimeCard(
                title: 'Sleep Quality 😴',
                value: sleepValue,
                icon: Icons.nightlight_round,
                color: const Color(0xFF9C89FF),
                isDark: isDark,
                onChanged: (double newValue) {
                  setState(() {
                    sleepValue = newValue.toInt();
                  });
                },
              ),

              const SizedBox(height: 20),

              // Stress Level Card
              _buildAnimeCard(
                title: 'Stress Level 😫',
                value: _stresslevel,
                icon: Icons.psychology_outlined,
                color: const Color(0xFFFF89A3),
                isDark: isDark,
                onChanged: (double newValue) {
                  setState(() {
                    _stresslevel = newValue.toInt();
                  });
                },
              ),

              const SizedBox(height: 20),

              // Physical Activity Card
              _buildAnimeCard(
                title: 'Physical Activity 🏃‍♂️',
                value: _phyActivity,
                icon: Icons.directions_run,
                color: const Color(0xFF89D0FF),
                isDark: isDark,
                onChanged: (double newValue) {
                  setState(() {
                    _phyActivity = newValue.toInt();
                  });
                },
              ),

              const SizedBox(height: 30),

              // Submit Button
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    var box = Hive.box<MoodEntry>('modify');
                    MoodEntry entry = MoodEntry(
                      date: DateTime.now(),
                      sleepQuality: sleepValue,
                      StressLevel: _stresslevel,
                      physicalQulity: _phyActivity,
                      PredictedMood: predictMood(
                          sleep: sleepValue,
                          stresslevel: _stresslevel,
                          phy: _phyActivity
                      ),
                    );
                    await box.add(entry);
                    setState(() {
                      _currentMood = predictMood(
                          sleep: sleepValue,
                          stresslevel: _stresslevel,
                          phy: _phyActivity
                      );
                      _isSubmitted = true;
                    });
                    _updateStreak(); // Update streak after saving
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Mood Entry Saved! Your mood: $_currentMood'),
                        backgroundColor: isDark ? const Color(0xFF7B61FF) : Colors.deepPurple,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? const Color(0xFF7B61FF) : Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 5,
                    shadowColor: (isDark ? const Color(0xFF7B61FF) : Colors.deepPurple).withOpacity(0.5),
                  ),
                  child: const Text(
                    'Submit Your Mood',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Mood Animation Display
              if (_isSubmitted)
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Your Current Mood:',
                        style: TextStyle(
                          fontSize: 20,
                          color: isDark ? Colors.white : Colors.deepPurple[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _currentMood.toUpperCase(),
                        style: TextStyle(
                          fontSize: 24,
                          color: _getMoodColor(_currentMood, isDark),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(isDark ? 0.2 : 0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: SizedBox(
                            height: 200,
                            width: 200,
                            child: moodAnimation(_currentMood),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimeCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
    required bool isDark,
    required Function(double) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(isDark ? 0.2 : 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 2,
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 8,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
              activeTrackColor: color,
              inactiveTrackColor: color.withOpacity(0.3),
              thumbColor: Colors.white,
              overlayColor: color.withOpacity(0.3),
              valueIndicatorColor: color,
              showValueIndicator: ShowValueIndicator.always,
            ),
            child: Slider(
              value: value.toDouble(),
              min: 0,
              max: 10,
              divisions: 10,
              label: value.toString(),
              onChanged: onChanged,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '0',
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : color.withOpacity(0.7),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '10',
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : color.withOpacity(0.7),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getMoodColor(String mood, bool isDark) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return isDark ? const Color(0xFF4CAF50) : Colors.green;
      case 'sad':
        return isDark ? const Color(0xFF64B5F6) : Colors.blue;
      case 'energetic':
        return isDark ? const Color(0xFFFFB74D) : Colors.orange;
      case 'calm':
        return isDark ? const Color(0xFFBA68C8) : Colors.purple;
      case 'anxious':
        return isDark ? const Color(0xFFE57373) : Colors.red;
      default:
        return isDark ? const Color(0xFF7B61FF) : Colors.deepPurple;
    }
  }
}
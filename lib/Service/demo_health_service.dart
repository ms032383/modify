import 'dart:math';

class DemoHealthService {
  static final Random _random = Random();

  static Future<Map<String, dynamic>> fetchHealthData() async {
    // Simulate loading delay
    await Future.delayed(const Duration(seconds: 2));

    return _generateRealisticData();
  }

  static Map<String, dynamic> _generateRealisticData() {
    final now = DateTime.now();
    final hour = now.hour;
    final minute = now.minute;

    // Steps increase throughout the day
    int steps = 1000 + (hour * 400) + (minute * 5);
    if (hour > 12) steps = 8000 - ((hour - 12) * 300) + (minute * 3);
    steps = steps.clamp(500, 15000);

    // Sleep based on time of day
    double sleepHours = 7.2 + (_random.nextDouble() - 0.5);
    if (hour < 6) sleepHours = 5.5 + (hour / 2); // Early morning
    if (hour > 22) sleepHours = 8.5; // Late night
    sleepHours = sleepHours.clamp(4.0, 10.0);

    // Heart rate with normal variation
    double heartRate = 68.0 + (hour / 4) + (_random.nextDouble() * 8 - 4);
    heartRate = heartRate.clamp(55.0, 90.0);

    return {
      'steps': steps,
      'sleepHours': double.parse(sleepHours.toStringAsFixed(1)),
      'avgHeartRate': double.parse(heartRate.toStringAsFixed(1)),
      'isDemo': true,
      'timestamp': now,
      'message': 'Realistic health data simulation',
    };
  }

  static Future<bool> requestPermissions() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return false; // Always false for demo
  }

  static Future<bool> isAvailable() async {
    return false; // Always false for demo
  }
}
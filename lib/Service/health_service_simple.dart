import 'package:flutter/services.dart';

class HealthServiceSimple {
  static Future<Map<String, dynamic>> fetchHealthData() async {
    try {
      // Try to use the health package if available
      const platform = MethodChannel('health');
      final result = await platform.invokeMethod('getHealthData');
      return Map<String, dynamic>.from(result);
    } catch (e) {
      print('Health package not available, using demo data: $e');
      return getDemoHealthData(); // Changed to public method
    }
  }

  // Changed from private to public method
  static Map<String, dynamic> getDemoHealthData() {
    return {
      'steps': 7520 + (DateTime.now().millisecond % 1000),
      'sleepHours': 6.5 + (DateTime.now().millisecond % 300) / 100,
      'avgHeartRate': 68.0 + (DateTime.now().millisecond % 20),
      'isDemo': true,
      'timestamp': DateTime.now(),
    };
  }

  static Future<bool> requestPermissions() async {
    try {
      const platform = MethodChannel('health');
      return await platform.invokeMethod('requestPermissions') ?? false;
    } catch (e) {
      print('Cannot request health permissions: $e');
      return false;
    }
  }
}
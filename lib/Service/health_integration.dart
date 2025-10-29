// import 'package:health/health.dart';
//
// class HealthService {
//   // For health package 13.1.1 - completely different API
//   static final HealthFactory health = HealthFactory();
//
//   static Future<Map<String, dynamic>> fetchHealthData() async {
//     try {
//       // Check availability
//       final available = await HealthFactory.isDataTypeAvailable(HealthDataType.STEPS);
//       if (!available) {
//         return _getDemoHealthData();
//       }
//
//       // Request permissions
//       final types = [
//         HealthDataType.STEPS,
//         HealthDataType.SLEEP_IN_BED,
//         HealthDataType.HEART_RATE,
//       ];
//
//       final permissions = await health.requestPermissions(types);
//       if (!permissions) {
//         return _getDemoHealthData();
//       }
//
//       // Fetch data
//       final now = DateTime.now();
//       final start = DateTime(now.year, now.month, now.day);
//
//       final steps = await _getStepCount(start, now);
//       final sleepHours = await _getSleepHours(start, now);
//       final heartRate = await _getHeartRate(start, now);
//
//       return {
//         'steps': steps,
//         'sleepHours': sleepHours,
//         'avgHeartRate': heartRate,
//         'isDemo': false,
//         'timestamp': DateTime.now(),
//       };
//     } catch (e) {
//       print('Health data error: $e');
//       return _getDemoHealthData();
//     }
//   }
//
//   static Future<int> _getStepCount(DateTime start, DateTime end) async {
//     try {
//       final steps = await health.getTotalStepsInInterval(start, end);
//       return steps ?? 0;
//     } catch (e) {
//       print('Error getting steps: $e');
//       return 0;
//     }
//   }
//
//   static Future<double> _getSleepHours(DateTime start, DateTime end) async {
//     try {
//       final sleepData = await health.getHealthDataFromType(
//         HealthDataType.SLEEP_IN_BED,
//         start,
//         end,
//       );
//
//       if (sleepData.isEmpty) return 0.0;
//
//       double totalHours = 0;
//       for (var point in sleepData) {
//         final duration = point.dateTo.difference(point.dateFrom);
//         totalHours += duration.inMinutes / 60.0;
//       }
//
//       return totalHours;
//     } catch (e) {
//       print('Error getting sleep: $e');
//       return 0.0;
//     }
//   }
//
//   static Future<double> _getHeartRate(DateTime start, DateTime end) async {
//     try {
//       final heartRateData = await health.getHealthDataFromType(
//         HealthDataType.HEART_RATE,
//         start,
//         end,
//       );
//
//       if (heartRateData.isEmpty) return 0.0;
//
//       double total = 0;
//       int count = 0;
//
//       for (var point in heartRateData) {
//         try {
//           final value = point.value;
//           if (value is num) {
//             total += value.toDouble();
//             count++;
//           }
//         } catch (e) {
//           print('Error processing heart rate: $e');
//         }
//       }
//
//       return count > 0 ? total / count : 0.0;
//     } catch (e) {
//       print('Error getting heart rate: $e');
//       return 0.0;
//     }
//   }
//
//   static Map<String, dynamic> _getDemoHealthData() {
//     final now = DateTime.now();
//     final hour = now.hour;
//
//     int steps = 2000 + (hour * 300);
//     if (hour > 14) steps = 8000 - ((hour - 14) * 200);
//     steps = steps.clamp(1000, 10000);
//
//     double sleepHours = 7.5;
//     if (hour < 7) sleepHours = 6.0 + (hour / 10);
//     if (hour > 22) sleepHours = 8.0;
//
//     double heartRate = 65.0 + (hour / 3);
//     heartRate = heartRate.clamp(60.0, 80.0);
//
//     return {
//       'steps': steps,
//       'sleepHours': sleepHours,
//       'avgHeartRate': heartRate,
//       'isDemo': true,
//       'timestamp': now,
//     };
//   }
// }
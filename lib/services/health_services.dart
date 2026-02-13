

// class HealthService {
//   final Health _health = Health();

//   final List<HealthDataType> types = [
//     HealthDataType.HEART_RATE,
//     HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
//     HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
//   ];

//   Future<bool> requestPermission() async {
//     return await _health.requestAuthorization(
//       types,
//       permissions: types
//           .map((type) => HealthDataAccess.READ)
//           .toList(),
//     );
//   }

//   Future<Map<String, dynamic>?> fetchLatestVitals() async {
//     DateTime now = DateTime.now();
//     DateTime yesterday = now.subtract(const Duration(days: 1));

//     List<HealthDataPoint> healthData =
//         await _health.getHealthDataFromTypes(
//             yesterday, now, types);

//     int? systolic;
//     int? diastolic;
//     int? pulse;

//     for (var point in healthData) {
//       if (point.value is num) {
//         final value = (point.value as num).toInt();

//         if (point.type ==
//             HealthDataType.BLOOD_PRESSURE_SYSTOLIC) {
//           systolic = value;
//         } else if (point.type ==
//             HealthDataType.BLOOD_PRESSURE_DIASTOLIC) {
//           diastolic = value;
//         } else if (point.type ==
//             HealthDataType.HEART_RATE) {
//           pulse = value;
//         }
//       }
//     }

//     if (systolic != null && diastolic != null) {
//       return {
//         "systolic": systolic,
//         "diastolic": diastolic,
//         "pulse": pulse ?? 0,
//       };
//     }

//     return null;
//   }
// }

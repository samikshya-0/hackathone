// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import '../models/vital.dart';

// class VitalsAPI {
//   static const _base = 'https://your-backend.com/api/v1';

//   static Future<void> postVitals({
//     required int systolic,
//     required int diastolic,
//     required int pulse,
//     String? userId,               // could be taken from auth provider
//   }) async {
//     final resp = await http.post(
//       Uri.parse('$_base/vitals'),
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode({
//         'user_id': userId ?? 'demo_user',
//         'systolic': systolic,
//         'diastolic': diastolic,
//         'pulse': pulse,
//       }),
//     );

//     if (resp.statusCode != 201) throw Exception('Server error ${resp.statusCode}');
//   }

//   static Future<List<Vital>> fetchLast7Days({required String userId}) async {
//     final resp = await http.get(Uri.parse('$_base/vitals/last7days?user_id=$userId'));
//     if (resp.statusCode != 200) throw Exception('Failed to load');
//     final List data = jsonDecode(resp.body);
//     return data.map((e) => Vital.fromJson(e)).toList();
//   }
// }

import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  Future<void> sendVitals({
    required int systolic,
    required int diastolic,
    required int pulse,
    required String token,
  }) async {
    final url = Uri.parse("https://your-backend.com/api/vitals");

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "systolic": systolic,
        "diastolic": diastolic,
        "pulse": pulse,
        "measuredAt": DateTime.now().toIso8601String(),
      }),
    );

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw Exception("Failed to send data");
    }
  }
}

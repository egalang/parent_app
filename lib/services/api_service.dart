import 'dart:convert';
import 'package:http/http.dart' as http;
import 'session_service.dart';

class ApiService {
  // -----------------------------
  // HEADERS
  // -----------------------------
  static Future<Map<String, String>> _headers() async {
    final token = await SessionService.getToken();

    return {
      "Content-Type": "application/json",
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  // -----------------------------
  // GET
  // -----------------------------
  static Future<dynamic> get(
    String endpoint, {
    Map<String, dynamic>? query,
  }) async {
    final baseUrl = await SessionService.getServerUrl();

    if (baseUrl == null) {
      throw Exception("Server URL not set");
    }

    final uri = Uri.parse("$baseUrl$endpoint").replace(queryParameters: query);

    final response = await http.get(uri, headers: await _headers());

    print("API GET: $endpoint");
    print("STATUS: ${response.statusCode}");
    print("RESPONSE: ${response.body}");

    // if (response.statusCode != 200) {
    //   throw Exception("GET failed: ${response.body}");
    // }
    if (response.statusCode == 401) {
      throw Exception("UNAUTHORIZED");
    } else if (response.statusCode >= 500) {
      throw Exception("SERVER_ERROR");
    } else if (response.statusCode != 200) {
      throw Exception("GET failed: ${response.body}");
    }

    if (!response.body.trim().startsWith("{")) {
      throw Exception("Invalid response (HTML instead of JSON)");
    }

    return jsonDecode(response.body);
  }

  // -----------------------------
  // POST  ✅ (RESTORED — REQUIRED)
  // -----------------------------
  static Future<dynamic> post(String endpoint, Map body) async {
    final baseUrl = await SessionService.getServerUrl();

    if (baseUrl == null) {
      throw Exception("Server URL not set");
    }

    final response = await http.post(
      Uri.parse("$baseUrl$endpoint"),
      headers: await _headers(),
      body: jsonEncode(body),
    );

    print("API POST: $endpoint");
    print("RESPONSE: ${response.body}");

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("POST failed: ${response.body}");
    }

    if (!response.body.trim().startsWith("{")) {
      throw Exception("Invalid response (HTML instead of JSON)");
    }

    return jsonDecode(response.body);
  }

  // -----------------------------
  // DASHBOARD
  // -----------------------------
  static Future<Map<String, dynamic>> getDashboard() async {
    final res = await get("/api/v1/my/dashboard");
    return res;
  }

  // -----------------------------
  // ATTENDANCE
  // -----------------------------
  // static Future<Map<String, dynamic>> getAttendance({
  //   int limit = 20,
  //   int offset = 0,
  // }) async {
  //   final res = await get(
  //     "/api/v1/my/attendance",
  //     query: {
  //       "limit": "$limit",
  //       "offset": "$offset",
  //     },
  //   );

  //   return res;
  // }
  static Future<Map<String, dynamic>> getAttendance({
    int limit = 20,
    int offset = 0,
    int? enrollmentId,
  }) async {
    final queryParams = {"limit": "$limit", "offset": "$offset"};

    if (enrollmentId != null) {
      queryParams["enrollment_id"] = "$enrollmentId";
    }

    final res = await get("/api/v1/my/attendance", query: queryParams);

    return res;
  }
}

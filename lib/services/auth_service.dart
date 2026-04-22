import 'dart:convert';
import 'package:http/http.dart' as http;
import 'session_service.dart';

class AuthService {
  static String normalizeUrl(String url) {
    url = url.trim();

    if (!url.startsWith("http://") && !url.startsWith("https://")) {
      url = "https://$url";
    }

    if (url.endsWith("/")) {
      url = url.substring(0, url.length - 1);
    }

    return url;
  }

  static Future<bool> login({
    required String serverUrl,
    required String email,
    required String password,
  }) async {
    final fixedUrl = normalizeUrl(serverUrl);

    final response = await http.post(
      Uri.parse("$fixedUrl/api/v1/auth/login"),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode({
        "login": email,
        "password": password,
      }),
    );

    print("LOGIN STATUS: ${response.statusCode}");
    print("LOGIN BODY: ${response.body}");

    // ❗ Prevent HTML crash
    if (!response.body.trim().startsWith("{")) {
      throw Exception("Server returned HTML instead of JSON.");
    }

    final data = jsonDecode(response.body);

    // ✅ SAFE VALIDATION
    if (response.statusCode == 200 &&
        data["success"] == true &&
        data["token"] != null &&
        data["partner_id"] != null) {

      final token = data["token"].toString();
      final partnerId = data["partner_id"];
      final name = data["name"]?.toString() ?? "";

      await SessionService.saveSession(
        token: token,
        partnerId: partnerId,
        userName: name,
        serverUrl: fixedUrl,
      );

      return true;
    }

    throw Exception(data["detail"] ?? "Login failed");
  }
}
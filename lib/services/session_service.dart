import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionService {
  static const _storage = FlutterSecureStorage();

  static const _keyToken = "auth_token";
  static const _keyPartnerId = "partner_id";
  static const _keyUserName = "user_name";
  static const _keyServerUrl = "server_url";

  static Future<void> saveSession({
    required String token,
    required int partnerId,
    required String userName,
    required String serverUrl,
  }) async {
    if (token.isEmpty) {
      throw Exception("Token cannot be empty");
    }

    await _storage.write(key: _keyToken, value: token);
    await _storage.write(key: _keyPartnerId, value: partnerId.toString());
    await _storage.write(key: _keyUserName, value: userName);
    await _storage.write(key: _keyServerUrl, value: serverUrl);
  }

  static Future<String?> getToken() => _storage.read(key: _keyToken);

  static Future<int?> getPartnerId() async {
    final value = await _storage.read(key: _keyPartnerId);
    return value != null ? int.tryParse(value) : null;
  }

  static Future<String?> getUserName() async {
    final value = await _storage.read(key: _keyUserName);
    return value ?? "";
  }

  static Future<String?> getServerUrl() => _storage.read(key: _keyServerUrl);

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<void> clear() async {
    await _storage.deleteAll();
  }
}
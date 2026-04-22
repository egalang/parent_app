import 'package:firebase_messaging/firebase_messaging.dart';
import 'api_service.dart';
import 'session_service.dart';

class PushService {
  static Future<void> registerDevice() async {
    final token = await FirebaseMessaging.instance.getToken();
    final partnerId = await SessionService.getPartnerId();

    if (token == null || partnerId == null) {
      print("PushService: Missing token or partnerId");
      return;
    }

    final response = await ApiService.post(
      "/api/v1/device/register",
      {
        "fcm_token": token,
        "partner_id": partnerId,
      },
    );

    print("PushService registered: $response");
  }
}
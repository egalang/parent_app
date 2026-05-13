import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'screens/attendance_page.dart';
import 'screens/login_page.dart';
import 'screens/dashboard_page.dart';
import 'services/session_service.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// 🔔 Notification Channel (Android 13+ fix)
const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'attendance_channel',
  'Attendance Notifications',
  description: 'This channel is used for attendance alerts.',
  importance: Importance.max,
);

/// 🔔 Handle navigation centrally
void handleNavigation(Map<String, dynamic> data) {
  final type = data["type"];

  if (type == "attendance") {
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => AttendancePage(
          studentName: data["student_name"] ?? "",
          logType: data["log_type"] ?? "",
          time: data["time"] ?? "",
        ),
      ),
    );
  }
}

/// 🔔 Background handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  await flutterLocalNotificationsPlugin.show(
    0,
    message.data['title'] ?? 'Notification',
    message.data['body'] ?? '',
    NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: Importance.max,
        priority: Priority.high,
      ),
    ),
  );

  print("📩 Background message: ${message.data}");
}

/// 🔥 INIT FCM (moved from HomePage)
Future<void> initFCM() async {
  try {
    final messaging = FirebaseMessaging.instance;

    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    print("🔐 Permission: ${settings.authorizationStatus}");

    final token = await messaging.getToken();
    print("🔥 FCM TOKEN: $token");
  } catch (e) {
    print("❌ FCM init error: $e");
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  /// 🔥 Create notification channel
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(channel);

  /// 🔔 Init local notifications
  await flutterLocalNotificationsPlugin.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
    onDidReceiveNotificationResponse: (details) {
      print("📲 Local notification tapped");
    },
  );

  /// 🔥 INIT FCM HERE (IMPORTANT FIX)
  await initFCM();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  /// 🔥 HANDLE TAP (BACKGROUND → FOREGROUND)
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print("📲 Notification tapped: ${message.data}");
    handleNavigation(message.data);
  });

  /// 🔥 HANDLE TERMINATED STATE
  final initialMessage = await FirebaseMessaging.instance.getInitialMessage();

  if (initialMessage != null) {
    print("🚀 Opened from terminated state");

    Future.delayed(const Duration(milliseconds: 500), () {
      handleNavigation(initialMessage.data);
    });
  }

  /// 🔥 FOREGROUND MESSAGE
  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    print("🔔 Foreground message: ${message.data}");

    await flutterLocalNotificationsPlugin.show(
      0,
      message.data['title'] ?? 'Notification',
      message.data['body'] ?? '',
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<Widget> _getStartPage() async {
    final loggedIn = await SessionService.isLoggedIn();

    /// 🔥 FIX: Go directly to Dashboard
    return loggedIn ? const DashboardPage() : const LoginPage();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parent App',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      home: FutureBuilder<Widget>(
        future: _getStartPage(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.data!;
        },
      ),
      routes: {
        "/attendance": (_) => const AttendancePage(),
        "/login": (_) => const LoginPage(),
        "/dashboard": (_) => const DashboardPage(),
      },
    );
  }
}

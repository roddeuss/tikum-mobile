import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../firebase_options.dart';
import '../network/api_client.dart';

class FcmService {
  static final FcmService _instance = FcmService._();
  factory FcmService() => _instance;
  FcmService._();

  final _messaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

    final settings = await _messaging.requestPermission(
      alert: true, badge: true, sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      final token = await _messaging.getToken();
      if (token != null) await _registerToken(token);
    }

    _messaging.onTokenRefresh.listen(_registerToken);

    FirebaseMessaging.onMessage.listen(_handleMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleOpened);
  }

  Future<void> _registerToken(String token) async {
    try {
      await ApiClient.instance.dio.post('/notifications/token', data: {'token': token});
    } catch (_) {}
  }

  void _handleMessage(RemoteMessage msg) {
    // Foreground: handled by Flutter.
    // For now just log - UI could show in-app notification banner.
  }

  void _handleOpened(RemoteMessage msg) {
    // User tapped notification when app was backgrounded.
  }

  static void Function(RemoteMessage)? onMessage;
  static void Function(RemoteMessage)? onMessageOpened;

  Future<void> unregister() async {
    try {
      final token = await _messaging.getToken();
      if (token != null) {
        await ApiClient.instance.dio.delete('/notifications/token', data: {'token': token});
      }
    } catch (_) {}
  }
}

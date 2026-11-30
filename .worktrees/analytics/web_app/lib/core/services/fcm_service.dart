import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/api_client.dart';
import '../constants/api_constants.dart';
import '../../firebase_options.dart';

/// Handles Firebase Cloud Messaging for the web app.
/// All methods fail silently — push errors must never crash the app.
class FcmService {
  static final _messaging = FirebaseMessaging.instance;

  /// Call once after the user is authenticated.
  static Future<void> initialize(Ref ref) async {
    try {
      // Request permission (web shows a browser prompt)
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      // Get token and register with backend.
      // vapidKey is required on web — set DefaultFirebaseOptions.vapidKey
      // (Firebase Console → Project Settings → Cloud Messaging → Web Push certificates).
      const vapid = DefaultFirebaseOptions.vapidKey;
      if (vapid == 'REPLACE_WITH_VAPID_KEY') {
        debugPrint('FCM: vapidKey not configured — skipping web token registration');
        return;
      }
      final token = await _messaging.getToken(vapidKey: vapid);
      if (token != null) await _uploadToken(ref, token);

      // Keep token fresh
      _messaging.onTokenRefresh.listen((t) => _uploadToken(ref, t));

      // Foreground messages — log only on web (no native notification channel)
      FirebaseMessaging.onMessage.listen((msg) {
        debugPrint('FCM foreground: ${msg.notification?.title}');
      });

      // Background/terminated tap — navigate when app is opened from notification
      FirebaseMessaging.onMessageOpenedApp.listen((msg) {
        debugPrint('FCM tap: ${msg.data}');
      });

      // Check for initial message (app opened from terminated state via notification)
      final initial = await _messaging.getInitialMessage();
      if (initial != null) {
        debugPrint('FCM initial: ${initial.data}');
      }
    } catch (e) {
      // Fail silently — push is not critical
      debugPrint('FCM init error: $e');
    }
  }

  static Future<void> _uploadToken(Ref ref, String token) async {
    try {
      final api = ref.read(apiClientProvider);
      await api.post(
        ApiConstants.registerFcmToken,
        data: {'token': token},
      );
    } catch (_) {
      // Fail silently
    }
  }
}

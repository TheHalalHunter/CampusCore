import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import '../network/api_client.dart';
import '../constants/api_constants.dart';

class FcmService {
  static final _messaging = FirebaseMessaging.instance;

  /// Call once after the user is authenticated.
  /// [ref] can be a `Ref` (provider/notifier) or a `WidgetRef` (widget) —
  /// both expose `read()`. Passed as a closure so this works from any context.
  static Future<void> init({
    required ApiClient Function() api,
    required GoRouter Function() router,
  }) async {
    if (kIsWeb) return;
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      final token = await _messaging.getToken();
      if (token != null) await _uploadToken(api, token);
      _messaging.onTokenRefresh.listen((t) => _uploadToken(api, t));

      // Foreground messages
      FirebaseMessaging.onMessage.listen((msg) {
        debugPrint('FCM foreground: ${msg.notification?.title}');
      });

      // Background tap — navigate using router
      FirebaseMessaging.onMessageOpenedApp.listen((msg) => _navigate(router, msg));

      // Terminated app tap
      final initial = await _messaging.getInitialMessage();
      if (initial != null) _navigate(router, initial);
    } catch (e) {
      // Fail silently — push is not critical
      debugPrint('FCM init error: $e');
    }
  }

  static Future<void> _uploadToken(
    ApiClient Function() api,
    String token,
  ) async {
    try {
      await api().post(ApiConstants.updateFcmToken, data: {'token': token});
    } catch (_) {}
  }

  static void _navigate(
    GoRouter Function() router,
    RemoteMessage message,
  ) {
    try {
      final type = message.data['type'] ?? '';
      final relatedId = message.data['relatedId'] ?? '';

      switch (type) {
        case 'question_answered':
        case 'answer_verified':
          if (relatedId.isNotEmpty) {
            router().push('/community/questions/$relatedId');
          }
          break;
        case 'upload_approved':
        case 'upload_rejected':
          if (relatedId.isNotEmpty) {
            router().push('/resources/$relatedId/view');
          }
          break;
        case 'badge_earned':
          router().push('/profile');
          break;
        case 'new_resource':
          router().push('/courses');
          break;
        default:
          router().push('/notifications');
      }
    } catch (_) {}
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('FCM background: ${message.notification?.title}');
}

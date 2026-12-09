import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationActionPayload {
  const NotificationActionPayload({
    required this.title,
    required this.body,
    this.internalRoute,
    this.announcementId,
    this.externalUrl,
  });

  final String title;
  final String body;
  final String? internalRoute;
  final String? announcementId;
  final String? externalUrl;

  /// Restricts external links strictly to trusted HTTPS domains.
  static bool isTrustedExternalUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return false;
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'https') return false;
    const allowedHosts = <String>{
      'github.com',
      'www.github.com',
      'leetcode.com',
      'www.leetcode.com',
    };
    return allowedHosts.contains(uri.host.toLowerCase());
  }

  factory NotificationActionPayload.fromRemoteMessage(RemoteMessage msg) {
    final data = msg.data;
    final ext = data['external_url']?.toString();
    return NotificationActionPayload(
      title: msg.notification?.title ?? data['title']?.toString() ?? 'CODE CLASH',
      body: msg.notification?.body ?? data['body']?.toString() ?? '',
      internalRoute: data['internal_route']?.toString(),
      announcementId: data['announcement_id']?.toString(),
      externalUrl: isTrustedExternalUrl(ext) ? ext : null,
    );
  }
}

/// Firebase Cloud Messaging wrapper that degrades gracefully when Firebase is
/// not yet configured (`google-services.json` absent or offline test runner).
class PushNotificationService {
  String? _cachedToken;
  bool _initialized = false;

  String? get cachedToken => _cachedToken;
  bool get isInitialized => _initialized;

  Future<void> initialize({
    required bool enabled,
    required ValueChanged<NotificationActionPayload> onForegroundMessage,
    required ValueChanged<NotificationActionPayload> onNotificationTap,
    ValueChanged<String>? onTokenRefresh,
  }) async {
    if (!enabled) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      messaging.onRegistered.listen((newToken) {
        _cachedToken = newToken;
        onTokenRefresh?.call(newToken);
      });
      await messaging.register();
      _initialized = true;

      FirebaseMessaging.onMessage.listen((msg) {
        onForegroundMessage(NotificationActionPayload.fromRemoteMessage(msg));
      });

      FirebaseMessaging.onMessageOpenedApp.listen((msg) {
        onNotificationTap(NotificationActionPayload.fromRemoteMessage(msg));
      });

      final initial = await messaging.getInitialMessage();
      if (initial != null) {
        onNotificationTap(NotificationActionPayload.fromRemoteMessage(initial));
      }
    } catch (_) {
      // Safe fallback when google-services.json / FirebaseOptions is absent.
      _initialized = false;
    }
  }
}

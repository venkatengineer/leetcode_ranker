import 'dart:convert';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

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

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title,
        'body': body,
        'internal_route': internalRoute,
        'announcement_id': announcementId,
        'external_url': externalUrl,
      };

  factory NotificationActionPayload.fromJson(Map<String, dynamic> data) {
    final ext = data['external_url']?.toString();
    return NotificationActionPayload(
      title: data['title']?.toString() ?? 'CODE CLASH',
      body: data['body']?.toString() ?? '',
      internalRoute: data['internal_route']?.toString(),
      announcementId: data['announcement_id']?.toString(),
      externalUrl: isTrustedExternalUrl(ext) ? ext : null,
    );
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

/// Hybrid notification service:
/// - Always initializes local system notifications so announcements & backend
///   admin notifications display in the Android notification shade even without
///   a Firebase `google-services.json` bundle.
/// - Also binds Firebase Cloud Messaging when FirebaseOptions / `google-services.json`
///   is configured.
class PushNotificationService {
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  String? _cachedToken;
  bool _fcmInitialized = false;
  bool _localInitialized = false;
  ValueChanged<NotificationActionPayload>? _onTapCallback;

  String? get cachedToken => _cachedToken;
  bool get isInitialized => _fcmInitialized;
  bool get isLocalInitialized => _localInitialized;

  Future<void> initLocalNotifications({
    required bool enabled,
    required ValueChanged<NotificationActionPayload> onNotificationTap,
  }) async {
    _onTapCallback = onNotificationTap;
    if (!enabled) return;
    await _initLocalNotifications(onNotificationTap);
  }

  Future<void> initializeFcm({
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
      _fcmInitialized = true;

      FirebaseMessaging.onMessage.listen((msg) {
        final payload = NotificationActionPayload.fromRemoteMessage(msg);
        onForegroundMessage(payload);
        showLocalNotification(payload);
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
      _fcmInitialized = false;
    }
  }

  Future<void> initialize({
    required bool enabled,
    required ValueChanged<NotificationActionPayload> onForegroundMessage,
    required ValueChanged<NotificationActionPayload> onNotificationTap,
    ValueChanged<String>? onTokenRefresh,
  }) async {
    await initLocalNotifications(
      enabled: enabled,
      onNotificationTap: onNotificationTap,
    );
    await initializeFcm(
      enabled: enabled,
      onForegroundMessage: onForegroundMessage,
      onNotificationTap: onNotificationTap,
      onTokenRefresh: onTokenRefresh,
    );
  }

  Future<void> _initLocalNotifications(
    ValueChanged<NotificationActionPayload> onNotificationTap,
  ) async {
    if (_localInitialized || kIsWeb) return;
    try {
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings();
      const linuxInit = LinuxInitializationSettings(
        defaultActionName: 'Open notification',
      );
      const settings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
        macOS: darwinInit,
        linux: linuxInit,
      );

      await _local.initialize(
        settings,
        onDidReceiveNotificationResponse: (resp) {
          if (resp.payload == null || resp.payload!.isEmpty) return;
          try {
            final map = jsonDecode(resp.payload!);
            if (map is Map<String, dynamic>) {
              onNotificationTap(NotificationActionPayload.fromJson(map));
            }
          } catch (_) {}
        },
      );

      if (Platform.isAndroid) {
        final androidPlugin = _local.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.createNotificationChannel(
          const AndroidNotificationChannel(
            'code_clash_community',
            'CODE CLASH Bulletins',
            description: 'Official announcements and release notifications',
            importance: Importance.high,
          ),
        );
        await androidPlugin?.requestNotificationsPermission();
      }
      _localInitialized = true;
    } catch (_) {
      _localInitialized = false;
    }
  }

  Future<void> showLocalNotification(NotificationActionPayload payload) async {
    if (kIsWeb) return;
    if (!_localInitialized && _onTapCallback != null) {
      await _initLocalNotifications(_onTapCallback!);
    }
    if (!_localInitialized) return;
    try {
      const androidDetails = AndroidNotificationDetails(
        'code_clash_community',
        'CODE CLASH Bulletins',
        channelDescription: 'Official announcements and release notifications',
        importance: Importance.high,
        priority: Priority.high,
      );
      const details = NotificationDetails(android: androidDetails);
      final notifId =
          DateTime.now().millisecondsSinceEpoch.remainder(0x7fffffff);
      await _local.show(
        notifId,
        payload.title,
        payload.body,
        details,
        payload: jsonEncode(payload.toJson()),
      );
    } catch (_) {}
  }
}

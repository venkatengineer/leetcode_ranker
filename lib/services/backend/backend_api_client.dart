import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/announcement.dart';

class BackendApiClient {
  BackendApiClient({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 10),
  })  : _client = httpClient ?? http.Client(),
        _ownsClient = httpClient == null;

  final http.Client _client;
  final bool _ownsClient;
  final Duration timeout;

  String _cleanBase(String baseUrl) {
    final trimmed = baseUrl.trim();
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  Future<bool> registerInstallation({
    required String baseUrl,
    required String installationId,
    required String appVersion,
    required String platform,
    String? osVersion,
    String? fcmToken,
    bool analyticsOptOut = false,
  }) async {
    if (baseUrl.trim().isEmpty) return false;
    try {
      final resp = await _client
          .post(
            Uri.parse('${_cleanBase(baseUrl)}/api/v1/installations/register'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(<String, dynamic>{
              'installation_id': installationId,
              'app_version': appVersion,
              'platform': platform,
              'os_version': osVersion,
              'fcm_token': fcmToken,
              'analytics_opt_out': analyticsOptOut,
            }),
          )
          .timeout(timeout);
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<bool> sendHeartbeat({
    required String baseUrl,
    required String installationId,
    required String appVersion,
    required String platform,
    String? fcmToken,
    bool analyticsOptOut = false,
  }) async {
    if (baseUrl.trim().isEmpty) return false;
    try {
      final resp = await _client
          .post(
            Uri.parse('${_cleanBase(baseUrl)}/api/v1/installations/heartbeat'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(<String, dynamic>{
              'installation_id': installationId,
              'app_version': appVersion,
              'platform': platform,
              'fcm_token': fcmToken,
              'analytics_opt_out': analyticsOptOut,
            }),
          )
          .timeout(timeout);
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<void> logAnalyticsEvent({
    required String baseUrl,
    required String installationId,
    required String eventName,
    Map<String, dynamic>? properties,
  }) async {
    if (baseUrl.trim().isEmpty) return;
    try {
      await _client
          .post(
            Uri.parse('${_cleanBase(baseUrl)}/api/v1/analytics/event'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(<String, dynamic>{
              'installation_id': installationId,
              'event_name': eventName,
              'properties': properties ?? const <String, dynamic>{},
            }),
          )
          .timeout(timeout);
    } catch (_) {}
  }

  Future<List<AnnouncementItem>?> fetchAnnouncements({
    required String baseUrl,
  }) async {
    if (baseUrl.trim().isEmpty) return null;
    try {
      final resp = await _client
          .get(Uri.parse('${_cleanBase(baseUrl)}/api/v1/announcements'))
          .timeout(timeout);
      if (resp.statusCode != 200) return null;
      final decoded = jsonDecode(resp.body);
      final list = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? decoded['items'] : null);
      if (list is! List) return null;
      return list
          .whereType<Map<String, dynamic>>()
          .map(AnnouncementItem.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> markAnnouncementRead({
    required String baseUrl,
    required String announcementId,
    required String installationId,
  }) async {
    if (baseUrl.trim().isEmpty) return;
    try {
      await _client
          .post(
            Uri.parse(
              '${_cleanBase(baseUrl)}/api/v1/announcements/${Uri.encodeComponent(announcementId)}/read',
            ),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'installation_id': installationId}),
          )
          .timeout(timeout);
    } catch (_) {}
  }

  Future<AppUpdateInfo?> checkForUpdates({
    required String baseUrl,
    required String currentVersion,
  }) async {
    if (baseUrl.trim().isEmpty) return null;
    try {
      final resp = await _client
          .get(
            Uri.parse(
              '${_cleanBase(baseUrl)}/api/v1/updates/check?version=${Uri.encodeComponent(currentVersion)}',
            ),
          )
          .timeout(timeout);
      if (resp.statusCode != 200) return null;
      final decoded = jsonDecode(resp.body);
      if (decoded is! Map<String, dynamic>) return null;
      return AppUpdateInfo.fromJson(decoded, currentVersion: currentVersion);
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>?> fetchNotificationFeed({
    required String baseUrl,
    required String installationId,
  }) async {
    if (baseUrl.trim().isEmpty) return null;
    try {
      final resp = await _client
          .get(
            Uri.parse(
              '${_cleanBase(baseUrl)}/api/v1/notifications/feed?installation_id=${Uri.encodeComponent(installationId)}',
            ),
          )
          .timeout(timeout);
      if (resp.statusCode != 200) return null;
      final decoded = jsonDecode(resp.body);
      if (decoded is! List) return null;
      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    if (_ownsClient) _client.close();
  }
}

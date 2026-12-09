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
  String? _lastError;

  String? get lastError => _lastError;

  static const Map<String, String> _baseHeaders = <String, String>{
    'Accept': 'application/json',
    'User-Agent': 'CodeClashApp/1.3.0 (Android)',
  };

  static const Map<String, String> _jsonHeaders = <String, String>{
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'User-Agent': 'CodeClashApp/1.3.0 (Android)',
  };

  String _cleanBase(String baseUrl) {
    var trimmed = baseUrl.trim();
    if (trimmed.isNotEmpty &&
        !trimmed.startsWith('https://') &&
        !trimmed.startsWith('http://')) {
      trimmed = 'https://$trimmed';
    }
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
    _lastError = null;
    try {
      final resp = await _client
          .post(
            Uri.parse('${_cleanBase(baseUrl)}/api/v1/installations/register'),
            headers: _jsonHeaders,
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
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        _lastError = 'Server returned HTTP ${resp.statusCode}.';
        return false;
      }
      return true;
    } catch (e) {
      _lastError = 'Connection error: $e';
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
    _lastError = null;
    try {
      final resp = await _client
          .post(
            Uri.parse('${_cleanBase(baseUrl)}/api/v1/installations/heartbeat'),
            headers: _jsonHeaders,
            body: jsonEncode(<String, dynamic>{
              'installation_id': installationId,
              'app_version': appVersion,
              'platform': platform,
              'fcm_token': fcmToken,
              'analytics_opt_out': analyticsOptOut,
            }),
          )
          .timeout(timeout);
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        _lastError = 'Heartbeat HTTP ${resp.statusCode}.';
        return false;
      }
      return true;
    } catch (e) {
      _lastError = 'Heartbeat error: $e';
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
            headers: _jsonHeaders,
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
    _lastError = null;
    try {
      final resp = await _client
          .get(
            Uri.parse('${_cleanBase(baseUrl)}/api/v1/announcements'),
            headers: _baseHeaders,
          )
          .timeout(timeout);
      if (resp.statusCode != 200) {
        _lastError = 'Announcements failed (HTTP ${resp.statusCode}).';
        return null;
      }
      final decoded = jsonDecode(resp.body);
      final list = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? decoded['items'] : null);
      if (list is! List) {
        _lastError = 'Invalid response format from announcements server.';
        return null;
      }
      return list
          .whereType<Map<String, dynamic>>()
          .map(AnnouncementItem.fromJson)
          .toList();
    } catch (e) {
      _lastError = 'Unable to reach announcements server ($e).';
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
            headers: _jsonHeaders,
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
            headers: _baseHeaders,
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
            headers: _baseHeaders,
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

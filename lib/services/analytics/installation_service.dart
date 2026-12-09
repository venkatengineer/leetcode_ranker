import 'dart:io';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../data/local_database/app_database.dart';
import '../backend/backend_api_client.dart';

class InstallationService {
  InstallationService({
    required AppDatabase database,
    required BackendApiClient apiClient,
  })  : _db = database,
        _api = apiClient;

  static const String currentAppVersion = '1.3.0';

  final AppDatabase _db;
  final BackendApiClient _api;
  final Uuid _uuid = const Uuid();

  String get _platformName {
    if (kIsWeb) return 'web';
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    if (Platform.isLinux) return 'linux';
    if (Platform.isMacOS) return 'macos';
    if (Platform.isWindows) return 'windows';
    return 'unknown';
  }

  String? get _osVersion {
    if (kIsWeb) return null;
    try {
      final raw = Platform.operatingSystemVersion.trim();
      if (raw.isEmpty) return null;
      return raw.length > 120 ? raw.substring(0, 120) : raw;
    } catch (_) {
      return null;
    }
  }

  Future<InstallationInfo> ensureInstallationId() async {
    final existing = await _db.getInstallationInfo();
    if (existing != null) return existing;

    final now = DateTime.now();
    final id = _uuid.v4();
    await _db.upsertInstallationInfo(
      InstallationInfosCompanion(
        id: const Value(1),
        installationId: Value(id),
        registeredWithBackend: const Value(false),
        createdAt: Value(now),
      ),
    );
    return (await _db.getInstallationInfo())!;
  }

  Future<void> syncRegistrationAndHeartbeat({
    required String backendBaseUrl,
    required bool analyticsOptOut,
    String? fcmToken,
  }) async {
    final info = await ensureInstallationId();
    if (backendBaseUrl.trim().isEmpty) return;

    final effectiveToken = analyticsOptOut ? null : (fcmToken ?? info.fcmToken);

    if (!info.registeredWithBackend) {
      final ok = await _api.registerInstallation(
        baseUrl: backendBaseUrl,
        installationId: info.installationId,
        appVersion: currentAppVersion,
        platform: _platformName,
        osVersion: _osVersion,
        fcmToken: effectiveToken,
        analyticsOptOut: analyticsOptOut,
      );
      if (ok) {
        await _db.upsertInstallationInfo(
          InstallationInfosCompanion(
            id: const Value(1),
            installationId: Value(info.installationId),
            registeredWithBackend: const Value(true),
            fcmToken: Value(effectiveToken),
            createdAt: Value(info.createdAt),
            lastHeartbeatAt: Value(DateTime.now()),
          ),
        );
      }
      return;
    }

    if (analyticsOptOut) return;

    final ok = await _api.sendHeartbeat(
      baseUrl: backendBaseUrl,
      installationId: info.installationId,
      appVersion: currentAppVersion,
      platform: _platformName,
      fcmToken: effectiveToken,
      analyticsOptOut: analyticsOptOut,
    );
    if (ok) {
      await _db.upsertInstallationInfo(
        InstallationInfosCompanion(
          id: const Value(1),
          installationId: Value(info.installationId),
          registeredWithBackend: const Value(true),
          fcmToken: Value(effectiveToken),
          createdAt: Value(info.createdAt),
          lastHeartbeatAt: Value(DateTime.now()),
        ),
      );
    }
  }

  Future<void> trackEvent({
    required String backendBaseUrl,
    required bool analyticsOptOut,
    required String eventName,
    Map<String, dynamic>? properties,
  }) async {
    if (analyticsOptOut || backendBaseUrl.trim().isEmpty) return;
    final info = await ensureInstallationId();
    await _api.logAnalyticsEvent(
      baseUrl: backendBaseUrl,
      installationId: info.installationId,
      eventName: eventName,
      properties: properties,
    );
  }
}

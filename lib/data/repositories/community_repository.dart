import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/announcement.dart';
import '../../services/analytics/installation_service.dart';
import '../../services/backend/backend_api_client.dart';
import '../../services/notifications/push_notification_service.dart';
import '../local_database/app_database.dart';

class CommunitySyncResult {
  const CommunitySyncResult({
    required this.announcements,
    this.newNotifications = const [],
    this.errorMessage,
  });

  final List<AnnouncementItem> announcements;
  final List<NotificationActionPayload> newNotifications;
  final String? errorMessage;
}

class CommunityRepository {
  CommunityRepository({
    required AppDatabase database,
    required BackendApiClient apiClient,
    required InstallationService installationService,
  })  : _db = database,
        _api = apiClient,
        _install = installationService;

  static const _kSeenNotifKeys = 'cc_seen_notif_keys';

  final AppDatabase _db;
  final BackendApiClient _api;
  final InstallationService _install;

  Future<List<AnnouncementItem>> loadCachedAnnouncements() async {
    final rows = await _db.getCachedAnnouncements();
    return rows
        .map(
          (r) => AnnouncementItem(
            id: r.id,
            title: r.title,
            summary: r.summary,
            body: r.body,
            category: AnnouncementCategory.fromApi(r.category),
            priority: AnnouncementPriority.fromApi(r.priority),
            publishedAt: r.publishedAt,
            imageUrl: r.imageUrl,
            externalUrl: r.externalUrl,
            internalRoute: r.internalRoute,
            versionTag: r.versionTag,
            isRead: r.isRead,
          ),
        )
        .toList();
  }

  Future<CommunitySyncResult> syncWithBackend({
    required String backendBaseUrl,
  }) async {
    final cached = await loadCachedAnnouncements();
    final readIds = {for (final c in cached) if (c.isRead) c.id};
    final knownIds = {for (final c in cached) c.id};

    final newNotifications = <NotificationActionPayload>[];
    final prefs = await SharedPreferences.getInstance();
    final seenKeys = (prefs.getStringList(_kSeenNotifKeys) ?? const []).toSet();

    final remote = await _api.fetchAnnouncements(baseUrl: backendBaseUrl);
    final errorMessage = remote == null ? _api.lastError : null;
    if (remote != null) {
      await _db.replaceAnnouncements(
        remote
            .map(
              (item) => CachedAnnouncementsCompanion(
                id: Value(item.id),
                title: Value(item.title),
                summary: Value(item.summary),
                body: Value(item.body),
                category: Value(item.category.name),
                priority: Value(item.priority.name),
                publishedAt: Value(item.publishedAt),
                imageUrl: Value(item.imageUrl),
                externalUrl: Value(item.externalUrl),
                internalRoute: Value(item.internalRoute),
                versionTag: Value(item.versionTag),
                isRead: Value(readIds.contains(item.id)),
              ),
            )
            .toList(),
      );

      for (final item in remote) {
        final key = 'ann_${item.id}';
        if (!knownIds.contains(item.id) && !seenKeys.contains(key)) {
          seenKeys.add(key);
          newNotifications.add(
            NotificationActionPayload(
              title: item.title,
              body: item.summary,
              internalRoute: item.internalRoute ?? 'announcements',
              announcementId: item.id,
              externalUrl: NotificationActionPayload.isTrustedExternalUrl(
                      item.externalUrl)
                  ? item.externalUrl
                  : null,
            ),
          );
        }
      }
    }

    // Also pull dedicated admin notifications feed when available on server
    try {
      final info = await _install.ensureInstallationId();
      final feed = await _api.fetchNotificationFeed(
        baseUrl: backendBaseUrl,
        installationId: info.installationId,
      );
      if (feed != null) {
        for (final item in feed) {
          final id = item['id']?.toString() ?? '';
          if (id.isEmpty) continue;
          final key = 'notif_$id';
          if (!seenKeys.contains(key)) {
            seenKeys.add(key);
            final ext = item['external_url']?.toString();
            newNotifications.add(
              NotificationActionPayload(
                title: item['title']?.toString() ?? 'CODE CLASH',
                body: item['body']?.toString() ?? '',
                internalRoute: item['internal_route']?.toString(),
                externalUrl: NotificationActionPayload.isTrustedExternalUrl(ext)
                    ? ext
                    : null,
              ),
            );
          }
        }
      }
    } catch (_) {}

    if (seenKeys.isNotEmpty) {
      await prefs.setStringList(
        _kSeenNotifKeys,
        seenKeys.take(200).toList(),
      );
    }

    return CommunitySyncResult(
      announcements: await loadCachedAnnouncements(),
      newNotifications: newNotifications,
      errorMessage: errorMessage,
    );
  }

  Future<List<AnnouncementItem>> refreshAnnouncements({
    required String backendBaseUrl,
  }) async {
    final res = await syncWithBackend(backendBaseUrl: backendBaseUrl);
    return res.announcements;
  }

  Future<void> markAsRead({
    required String id,
    required String backendBaseUrl,
  }) async {
    await _db.markAnnouncementRead(id);
    if (backendBaseUrl.trim().isNotEmpty) {
      final info = await _install.ensureInstallationId();
      await _api.markAnnouncementRead(
        baseUrl: backendBaseUrl,
        announcementId: id,
        installationId: info.installationId,
      );
    }
  }

  Future<AppUpdateInfo?> checkForUpdates({
    required String backendBaseUrl,
  }) {
    return _api.checkForUpdates(
      baseUrl: backendBaseUrl,
      currentVersion: InstallationService.currentAppVersion,
    );
  }
}

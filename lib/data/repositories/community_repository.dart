import 'package:drift/drift.dart';
import '../../models/announcement.dart';
import '../../services/analytics/installation_service.dart';
import '../../services/backend/backend_api_client.dart';
import '../local_database/app_database.dart';

class CommunityRepository {
  CommunityRepository({
    required AppDatabase database,
    required BackendApiClient apiClient,
    required InstallationService installationService,
  })  : _db = database,
        _api = apiClient,
        _install = installationService;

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

  Future<List<AnnouncementItem>> refreshAnnouncements({
    required String backendBaseUrl,
  }) async {
    final cached = await loadCachedAnnouncements();
    final readIds = {for (final c in cached) if (c.isRead) c.id};

    final remote = await _api.fetchAnnouncements(baseUrl: backendBaseUrl);
    if (remote == null) return cached;

    for (final item in remote) {
      await _db.upsertAnnouncement(
        CachedAnnouncementsCompanion(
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
      );
    }

    return loadCachedAnnouncements();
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

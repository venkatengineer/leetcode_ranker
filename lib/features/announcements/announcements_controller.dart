import 'package:flutter/foundation.dart';
import '../../data/repositories/community_repository.dart';
import '../../models/announcement.dart';
import '../../services/notifications/push_notification_service.dart';

class AnnouncementsController extends ChangeNotifier {
  AnnouncementsController({
    required CommunityRepository repository,
    this.onNewNotification,
  }) : _repo = repository;

  final CommunityRepository _repo;
  ValueChanged<NotificationActionPayload>? onNewNotification;

  List<AnnouncementItem> _items = const [];
  AppUpdateInfo? _updateInfo;
  bool _isLoading = false;
  String? _statusMessage;

  List<AnnouncementItem> get items => _items;
  AppUpdateInfo? get updateInfo => _updateInfo;
  bool get isLoading => _isLoading;
  String? get statusMessage => _statusMessage;

  int get unreadCount => _items.where((e) => !e.isRead).length;

  Future<void> initialize({required String backendBaseUrl}) async {
    _items = await _repo.loadCachedAnnouncements();
    notifyListeners();
    if (backendBaseUrl.trim().isNotEmpty) {
      await refresh(backendBaseUrl: backendBaseUrl);
    }
  }

  Future<void> refresh({required String backendBaseUrl}) async {
    if (_isLoading) return;
    _isLoading = true;
    _statusMessage = null;
    notifyListeners();

    if (backendBaseUrl.trim().isEmpty) {
      _isLoading = false;
      _statusMessage = 'Community backend URL not configured.';
      notifyListeners();
      return;
    }

    final syncResult = await _repo.syncWithBackend(
      backendBaseUrl: backendBaseUrl,
    );
    final update = await _repo.checkForUpdates(backendBaseUrl: backendBaseUrl);

    _items = syncResult.announcements;
    _updateInfo = update;
    _statusMessage = syncResult.errorMessage;
    _isLoading = false;
    notifyListeners();

    for (final notif in syncResult.newNotifications) {
      onNewNotification?.call(notif);
    }
  }

  Future<void> markRead(
    String id, {
    required String backendBaseUrl,
  }) async {
    await _repo.markAsRead(id: id, backendBaseUrl: backendBaseUrl);
    _items = _items
        .map((e) => e.id == id ? e.copyWith(isRead: true) : e)
        .toList();
    notifyListeners();
  }
}

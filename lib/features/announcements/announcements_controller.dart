import 'package:flutter/foundation.dart';
import '../../data/repositories/community_repository.dart';
import '../../models/announcement.dart';

class AnnouncementsController extends ChangeNotifier {
  AnnouncementsController({required CommunityRepository repository})
      : _repo = repository;

  final CommunityRepository _repo;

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
      _statusMessage =
          'Self-hosted backend URL not configured. Set it in Settings to fetch live announcements & updates.';
      notifyListeners();
      return;
    }

    final refreshed = await _repo.refreshAnnouncements(
      backendBaseUrl: backendBaseUrl,
    );
    final update = await _repo.checkForUpdates(backendBaseUrl: backendBaseUrl);

    _items = refreshed;
    _updateInfo = update;
    _isLoading = false;
    notifyListeners();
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

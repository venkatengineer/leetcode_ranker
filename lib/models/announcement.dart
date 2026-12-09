enum AnnouncementCategory {
  general,
  featureRelease,
  maintenance,
  competition,
  importantNotice,
  appUpdate;

  static AnnouncementCategory fromApi(String raw) {
    switch (raw.toLowerCase()) {
      case 'feature_release':
      case 'featurerelease':
        return AnnouncementCategory.featureRelease;
      case 'maintenance':
        return AnnouncementCategory.maintenance;
      case 'competition':
        return AnnouncementCategory.competition;
      case 'important_notice':
      case 'importantnotice':
        return AnnouncementCategory.importantNotice;
      case 'app_update':
      case 'appupdate':
        return AnnouncementCategory.appUpdate;
      default:
        return AnnouncementCategory.general;
    }
  }

  String get displayLabel {
    switch (this) {
      case AnnouncementCategory.general:
        return 'GENERAL';
      case AnnouncementCategory.featureRelease:
        return 'FEATURE RELEASE';
      case AnnouncementCategory.maintenance:
        return 'MAINTENANCE';
      case AnnouncementCategory.competition:
        return 'COMPETITION';
      case AnnouncementCategory.importantNotice:
        return 'IMPORTANT NOTICE';
      case AnnouncementCategory.appUpdate:
        return 'APP UPDATE';
    }
  }
}

enum AnnouncementPriority {
  low,
  normal,
  high,
  critical;

  static AnnouncementPriority fromApi(String raw) {
    switch (raw.toLowerCase()) {
      case 'low':
        return AnnouncementPriority.low;
      case 'high':
        return AnnouncementPriority.high;
      case 'critical':
        return AnnouncementPriority.critical;
      default:
        return AnnouncementPriority.normal;
    }
  }
}

class AnnouncementItem {
  const AnnouncementItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
    required this.category,
    required this.priority,
    required this.publishedAt,
    this.imageUrl,
    this.externalUrl,
    this.internalRoute,
    this.versionTag,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String summary;
  final String body;
  final AnnouncementCategory category;
  final AnnouncementPriority priority;
  final DateTime publishedAt;
  final String? imageUrl;
  final String? externalUrl;
  final String? internalRoute;
  final String? versionTag;
  final bool isRead;

  AnnouncementItem copyWith({bool? isRead}) {
    return AnnouncementItem(
      id: id,
      title: title,
      summary: summary,
      body: body,
      category: category,
      priority: priority,
      publishedAt: publishedAt,
      imageUrl: imageUrl,
      externalUrl: externalUrl,
      internalRoute: internalRoute,
      versionTag: versionTag,
      isRead: isRead ?? this.isRead,
    );
  }

  factory AnnouncementItem.fromJson(Map<String, dynamic> json,
      {bool isRead = false}) {
    return AnnouncementItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      category: AnnouncementCategory.fromApi(
          json['category']?.toString() ?? 'general'),
      priority: AnnouncementPriority.fromApi(
          json['priority']?.toString() ?? 'normal'),
      publishedAt: DateTime.tryParse(json['published_at']?.toString() ?? '') ??
          DateTime.now(),
      imageUrl: json['image_url']?.toString(),
      externalUrl: json['external_url']?.toString(),
      internalRoute: json['internal_route']?.toString(),
      versionTag: json['version_tag']?.toString(),
      isRead: isRead,
    );
  }
}

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.minimumSupportedVersion,
    required this.releaseTitle,
    required this.releaseNotes,
    required this.githubReleaseUrl,
    required this.apkDownloadUrl,
    required this.isMandatory,
    required this.updateAvailable,
    this.publishedAt,
  });

  final String currentVersion;
  final String latestVersion;
  final String minimumSupportedVersion;
  final String releaseTitle;
  final String releaseNotes;
  final String githubReleaseUrl;
  final String apkDownloadUrl;
  final bool isMandatory;
  final bool updateAvailable;
  final DateTime? publishedAt;

  bool get isBelowMinimum =>
      compareSemver(currentVersion, minimumSupportedVersion) < 0;

  static int compareSemver(String a, String b) {
    List<int> parse(String v) {
      final clean = v.split('+').first.trim().replaceFirst('v', '');
      final parts = clean.split('.');
      return List<int>.generate(
        3,
        (i) => i < parts.length ? (int.tryParse(parts[i]) ?? 0) : 0,
      );
    }

    final pa = parse(a);
    final pb = parse(b);
    for (var i = 0; i < 3; i++) {
      if (pa[i] != pb[i]) return pa[i].compareTo(pb[i]);
    }
    return 0;
  }

  factory AppUpdateInfo.fromJson(
    Map<String, dynamic> json, {
    required String currentVersion,
  }) {
    final latest = json['latest_version']?.toString() ?? currentVersion;
    final minVer = json['minimum_supported_version']?.toString() ?? '1.0.0';
    final mandatory = json['is_mandatory'] == true ||
        compareSemver(currentVersion, minVer) < 0;
    return AppUpdateInfo(
      currentVersion: currentVersion,
      latestVersion: latest,
      minimumSupportedVersion: minVer,
      releaseTitle: json['release_title']?.toString() ?? 'CODE CLASH $latest',
      releaseNotes: json['release_notes']?.toString() ?? '',
      githubReleaseUrl: json['github_release_url']?.toString() ??
          'https://github.com/venkatengineer/leetcode_ranker/releases',
      apkDownloadUrl: json['apk_download_url']?.toString() ?? '',
      isMandatory: mandatory,
      updateAvailable: compareSemver(currentVersion, latest) < 0,
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'].toString())
          : null,
    );
  }
}

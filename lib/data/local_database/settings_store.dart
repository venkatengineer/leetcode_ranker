import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsData {
  const AppSettingsData({
    this.reducedMotionOverride = false,
    this.hapticsEnabled = true,
    this.showComparisonAlerts = true,
    this.weeklyTarget = '20 PROBLEMS',
    this.backendBaseUrl = SettingsStore.defaultCompiledApiUrl,
    this.analyticsOptOut = false,
    this.notificationsEnabled = true,
    this.leetCodeWeightPercent = 50,
    this.gitHubWeightPercent = 50,
  });

  final bool reducedMotionOverride;
  final bool hapticsEnabled;
  final bool showComparisonAlerts;
  final String weeklyTarget;
  final String backendBaseUrl;
  final bool analyticsOptOut;
  final bool notificationsEnabled;
  final int leetCodeWeightPercent;
  final int gitHubWeightPercent;

  AppSettingsData copyWith({
    bool? reducedMotionOverride,
    bool? hapticsEnabled,
    bool? showComparisonAlerts,
    String? weeklyTarget,
    String? backendBaseUrl,
    bool? analyticsOptOut,
    bool? notificationsEnabled,
    int? leetCodeWeightPercent,
    int? gitHubWeightPercent,
  }) {
    return AppSettingsData(
      reducedMotionOverride:
          reducedMotionOverride ?? this.reducedMotionOverride,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      showComparisonAlerts: showComparisonAlerts ?? this.showComparisonAlerts,
      weeklyTarget: weeklyTarget ?? this.weeklyTarget,
      backendBaseUrl: backendBaseUrl ?? this.backendBaseUrl,
      analyticsOptOut: analyticsOptOut ?? this.analyticsOptOut,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      leetCodeWeightPercent:
          leetCodeWeightPercent ?? this.leetCodeWeightPercent,
      gitHubWeightPercent: gitHubWeightPercent ?? this.gitHubWeightPercent,
    );
  }
}

class SettingsStore {
  static const _kReducedMotion = 'cc_reduced_motion';
  static const _kHaptics = 'cc_haptics';
  static const _kAlerts = 'cc_rank_alerts';
  static const _kWeeklyTarget = 'cc_weekly_target';
  static const _kBackendUrl = 'cc_backend_url';
  static const _kAnalyticsOptOut = 'cc_analytics_opt_out';
  static const _kNotifications = 'cc_notifications_enabled';
  static const _kLcWeight = 'cc_lc_weight';
  static const _kGhWeight = 'cc_gh_weight';

  static const String defaultCompiledApiUrl = String.fromEnvironment(
    'CODE_CLASH_API_URL',
    defaultValue: 'https://codeclash.venkatengineer.site',
  );

  Future<AppSettingsData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString(_kBackendUrl)?.trim() ?? '';
    final effectiveUrl = defaultCompiledApiUrl.isNotEmpty
        ? defaultCompiledApiUrl
        : savedUrl;
    return AppSettingsData(
      reducedMotionOverride: prefs.getBool(_kReducedMotion) ?? false,
      hapticsEnabled: prefs.getBool(_kHaptics) ?? true,
      showComparisonAlerts: prefs.getBool(_kAlerts) ?? true,
      weeklyTarget: prefs.getString(_kWeeklyTarget) ?? '20 PROBLEMS',
      backendBaseUrl: effectiveUrl,
      analyticsOptOut: prefs.getBool(_kAnalyticsOptOut) ?? false,
      notificationsEnabled: prefs.getBool(_kNotifications) ?? true,
      leetCodeWeightPercent: prefs.getInt(_kLcWeight) ?? 50,
      gitHubWeightPercent: prefs.getInt(_kGhWeight) ?? 50,
    );
  }

  Future<void> save(AppSettingsData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kReducedMotion, data.reducedMotionOverride);
    await prefs.setBool(_kHaptics, data.hapticsEnabled);
    await prefs.setBool(_kAlerts, data.showComparisonAlerts);
    await prefs.setString(_kWeeklyTarget, data.weeklyTarget);
    await prefs.setString(_kBackendUrl, data.backendBaseUrl);
    await prefs.setBool(_kAnalyticsOptOut, data.analyticsOptOut);
    await prefs.setBool(_kNotifications, data.notificationsEnabled);
    await prefs.setInt(_kLcWeight, data.leetCodeWeightPercent);
    await prefs.setInt(_kGhWeight, data.gitHubWeightPercent);
  }
}

import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsData {
  const AppSettingsData({
    this.reducedMotionOverride = false,
    this.hapticsEnabled = true,
    this.showComparisonAlerts = true,
    this.weeklyTarget = '20 PROBLEMS',
  });

  final bool reducedMotionOverride;
  final bool hapticsEnabled;
  final bool showComparisonAlerts;
  final String weeklyTarget;

  AppSettingsData copyWith({
    bool? reducedMotionOverride,
    bool? hapticsEnabled,
    bool? showComparisonAlerts,
    String? weeklyTarget,
  }) {
    return AppSettingsData(
      reducedMotionOverride:
          reducedMotionOverride ?? this.reducedMotionOverride,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      showComparisonAlerts: showComparisonAlerts ?? this.showComparisonAlerts,
      weeklyTarget: weeklyTarget ?? this.weeklyTarget,
    );
  }
}

class SettingsStore {
  static const _kReducedMotion = 'cc_reduced_motion';
  static const _kHaptics = 'cc_haptics';
  static const _kAlerts = 'cc_rank_alerts';
  static const _kWeeklyTarget = 'cc_weekly_target';

  Future<AppSettingsData> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettingsData(
      reducedMotionOverride: prefs.getBool(_kReducedMotion) ?? false,
      hapticsEnabled: prefs.getBool(_kHaptics) ?? true,
      showComparisonAlerts: prefs.getBool(_kAlerts) ?? true,
      weeklyTarget: prefs.getString(_kWeeklyTarget) ?? '20 PROBLEMS',
    );
  }

  Future<void> save(AppSettingsData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kReducedMotion, data.reducedMotionOverride);
    await prefs.setBool(_kHaptics, data.hapticsEnabled);
    await prefs.setBool(_kAlerts, data.showComparisonAlerts);
    await prefs.setString(_kWeeklyTarget, data.weeklyTarget);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract final class MotionUtils {
  static bool reduceMotion(BuildContext context, {bool override = false}) {
    if (override) return true;
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  static Duration duration(
    BuildContext context,
    Duration normal, {
    bool override = false,
  }) {
    return reduceMotion(context, override: override) ? Duration.zero : normal;
  }

  static void lightTap({bool enabled = true}) {
    if (enabled) HapticFeedback.lightImpact();
  }

  static void mediumImpact({bool enabled = true}) {
    if (enabled) HapticFeedback.mediumImpact();
  }

  static void heavyClash({bool enabled = true}) {
    if (enabled) HapticFeedback.heavyImpact();
  }
}

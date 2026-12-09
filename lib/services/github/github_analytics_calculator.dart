class StreakStats {
  const StreakStats({
    required this.currentStreak,
    required this.longestStreak,
    required this.activeDays,
    required this.mostActiveDay,
    required this.averagePerActiveDay,
  });

  final int currentStreak;
  final int longestStreak;
  final int activeDays;
  final String? mostActiveDay;
  final double averagePerActiveDay;
}

abstract final class GitHubAnalyticsCalculator {
  /// Calculates real streak statistics from a daily contribution map (`yyyy-MM-dd` -> count).
  static StreakStats computeStreaks(
    Map<String, int> daily, {
    DateTime? referenceNow,
  }) {
    if (daily.isEmpty) {
      return const StreakStats(
        currentStreak: 0,
        longestStreak: 0,
        activeDays: 0,
        mostActiveDay: null,
        averagePerActiveDay: 0,
      );
    }

    final now = (referenceNow ?? DateTime.now()).toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);

    final parsedDates = <DateTime, int>{};
    String? bestDay;
    var bestCount = 0;
    var totalActiveSum = 0;
    var activeDays = 0;

    daily.forEach((dateStr, count) {
      final dt = DateTime.tryParse(dateStr);
      if (dt != null) {
        final utc = DateTime.utc(dt.year, dt.month, dt.day);
        parsedDates[utc] = count;
        if (count > 0) {
          activeDays++;
          totalActiveSum += count;
          if (count > bestCount) {
            bestCount = count;
            bestDay = dateStr;
          }
        }
      }
    });

    if (parsedDates.isEmpty) {
      return const StreakStats(
        currentStreak: 0,
        longestStreak: 0,
        activeDays: 0,
        mostActiveDay: null,
        averagePerActiveDay: 0,
      );
    }

    final sortedDays = parsedDates.keys.toList()..sort();
    var longest = 0;
    var run = 0;
    DateTime? prev;
    for (final day in sortedDays) {
      final count = parsedDates[day] ?? 0;
      if (count > 0) {
        if (prev != null && day.difference(prev).inDays == 1) {
          run++;
        } else {
          run = 1;
        }
        if (run > longest) longest = run;
        prev = day;
      } else {
        run = 0;
        prev = null;
      }
    }

    // Current streak counts backwards from today, or yesterday if today has 0 yet.
    var current = 0;
    var cursor = (parsedDates[today] ?? 0) > 0
        ? today
        : today.subtract(const Duration(days: 1));
    while ((parsedDates[cursor] ?? 0) > 0) {
      current++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    final avg = activeDays > 0 ? totalActiveSum / activeDays : 0.0;

    return StreakStats(
      currentStreak: current,
      longestStreak: longest,
      activeDays: activeDays,
      mostActiveDay: bestDay,
      averagePerActiveDay: avg,
    );
  }
}

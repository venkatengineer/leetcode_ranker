import 'dart:convert';

class LeetCodeSubmission {
  const LeetCodeSubmission({
    required this.id,
    required this.title,
    required this.titleSlug,
    required this.timestampSeconds,
    required this.language,
  });

  final String id;
  final String title;
  final String titleSlug;
  final int timestampSeconds;
  final String language;

  DateTime get timestamp =>
      DateTime.fromMillisecondsSinceEpoch(timestampSeconds * 1000);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'titleSlug': titleSlug,
        'timestamp': timestampSeconds,
        'lang': language,
      };

  factory LeetCodeSubmission.fromJson(Map<String, dynamic> json) {
    final rawTs = json['timestamp'];
    final ts = rawTs is int
        ? rawTs
        : int.tryParse(rawTs?.toString() ?? '') ?? 0;
    return LeetCodeSubmission(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Unknown Problem',
      titleSlug: json['titleSlug']?.toString() ?? '',
      timestampSeconds: ts,
      language: json['lang']?.toString() ?? 'Unknown',
    );
  }

  static List<LeetCodeSubmission> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(LeetCodeSubmission.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static String encodeList(List<LeetCodeSubmission> list) {
    return jsonEncode(list.map((e) => e.toJson()).toList());
  }
}

/// Real public profile payload retrieved from LeetCode GraphQL.
/// Any field not returned by LeetCode remains null instead of fabricated.
class LeetCodeProfile {
  const LeetCodeProfile({
    required this.username,
    required this.easySolved,
    required this.mediumSolved,
    required this.hardSolved,
    required this.totalSolved,
    this.realName,
    this.avatarUrl,
    this.globalRanking,
    this.totalSubmissions,
    this.streakDays,
    this.totalActiveDays,
    this.submissionCalendar,
    this.recentSubmissions = const [],
  });

  final String username;
  final String? realName;
  final String? avatarUrl;
  final int? globalRanking;
  final int easySolved;
  final int mediumSolved;
  final int hardSolved;
  final int totalSolved;
  final int? totalSubmissions;
  final int? streakDays;
  final int? totalActiveDays;
  final Map<int, int>? submissionCalendar;
  final List<LeetCodeSubmission> recentSubmissions;

  /// CODE CLASH scoring: Easy = 1, Medium = 3, Hard = 5.
  int get clashPoints => easySolved * 1 + mediumSolved * 3 + hardSolved * 5;

  /// Parses LeetCode's JSON-string submissionCalendar (`{"1767398400": 3}`).
  static Map<int, int>? parseCalendarJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final out = <int, int>{};
      decoded.forEach((key, value) {
        final epoch = int.tryParse(key.toString());
        final count = value is int ? value : int.tryParse(value.toString());
        if (epoch != null && count != null) {
          out[epoch] = count;
        }
      });
      return out;
    } catch (_) {
      return null;
    }
  }

  static String? encodeCalendarMap(Map<int, int>? calendar) {
    if (calendar == null) return null;
    final stringMap = <String, int>{
      for (final entry in calendar.entries) entry.key.toString(): entry.value,
    };
    return jsonEncode(stringMap);
  }
}

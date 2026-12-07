import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../models/leetcode_profile.dart';
import 'leetcode_exceptions.dart';

abstract class LeetCodeService {
  Future<LeetCodeProfile> fetchProfile(String username);
}

/// Real public LeetCode GraphQL service.
///
/// Queries undocumented public profile endpoints defensively:
/// - Treats optional fields (`userCalendar`, `recentAcSubmissionList`,
///   `profile.ranking`, `profile.realName`) as nullable.
/// - Falls back to a core `submitStatsGlobal` query if extended fields
///   fail due to schema changes.
class LeetCodeGraphqlService implements LeetCodeService {
  LeetCodeGraphqlService({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 12),
  })  : _client = httpClient ?? http.Client(),
        _ownsClient = httpClient == null;

  static final Uri _endpoint = Uri.parse('https://leetcode.com/graphql');

  final http.Client _client;
  final bool _ownsClient;
  final Duration timeout;

  static const String _fullQuery = r'''
query getUserProfile($username: String!) {
  matchedUser(username: $username) {
    username
    profile {
      realName
      userAvatar
      ranking
    }
    submitStats: submitStatsGlobal {
      acSubmissionNum {
        difficulty
        count
        submissions
      }
    }
    userCalendar {
      streak
      totalActiveDays
      submissionCalendar
    }
  }
  recentAcSubmissionList(username: $username, limit: 10) {
    id
    title
    titleSlug
    timestamp
    lang
  }
}
''';

  static const String _coreQuery = r'''
query getCoreProfile($username: String!) {
  matchedUser(username: $username) {
    username
    profile {
      realName
      userAvatar
      ranking
    }
    submitStats: submitStatsGlobal {
      acSubmissionNum {
        difficulty
        count
        submissions
      }
    }
  }
}
''';

  @override
  Future<LeetCodeProfile> fetchProfile(String rawUsername) async {
    final username = rawUsername.trim();
    if (username.isEmpty) {
      throw const LeetCodeUserNotFoundException('');
    }

    try {
      final fullPayload = await _postGraphql(_fullQuery, username);
      return _parseResponse(fullPayload, username);
    } on LeetCodeUserNotFoundException {
      rethrow;
    } on LeetCodeRateLimitException {
      rethrow;
    } on LeetCodeNetworkException {
      rethrow;
    } on LeetCodeInvalidResponseException {
      // Fallback to minimal core query in case extended fields changed on LeetCode
      final corePayload = await _postGraphql(_coreQuery, username);
      return _parseResponse(corePayload, username);
    }
  }

  Future<Map<String, dynamic>> _postGraphql(
    String query,
    String username,
  ) async {
    http.Response response;
    try {
      response = await _client
          .post(
            _endpoint,
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Referer': 'https://leetcode.com',
              'User-Agent': 'CodeClashApp/1.0',
            },
            body: jsonEncode(<String, dynamic>{
              'query': query,
              'variables': <String, dynamic>{'username': username},
            }),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const LeetCodeNetworkException(
        'Request to LeetCode timed out. Please try again.',
      );
    } on SocketException {
      throw const LeetCodeNetworkException(
        'No internet connection. Unable to reach LeetCode.',
      );
    } on http.ClientException catch (e) {
      throw LeetCodeNetworkException('Network error: ${e.message}');
    }

    if (response.statusCode == 429) {
      throw const LeetCodeRateLimitException();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw LeetCodeNetworkException(
        'LeetCode returned status ${response.statusCode}.',
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const LeetCodeInvalidResponseException();
      }
      return decoded;
    } on FormatException {
      throw const LeetCodeInvalidResponseException();
    }
  }

  LeetCodeProfile _parseResponse(
    Map<String, dynamic> payload,
    String requestedUsername,
  ) {
    final errors = payload['errors'];
    final data = payload['data'];

    if (data is! Map<String, dynamic>) {
      if (errors is List && errors.isNotEmpty) {
        final msg = errors.first is Map
            ? errors.first['message']?.toString() ?? ''
            : '';
        if (msg.toLowerCase().contains('does not exist')) {
          throw LeetCodeUserNotFoundException(requestedUsername);
        }
      }
      throw const LeetCodeInvalidResponseException();
    }

    final matchedUser = data['matchedUser'];
    if (matchedUser == null) {
      throw LeetCodeUserNotFoundException(requestedUsername);
    }
    if (matchedUser is! Map<String, dynamic>) {
      throw const LeetCodeInvalidResponseException();
    }

    final canonicalUsername =
        matchedUser['username']?.toString().trim().isNotEmpty == true
            ? matchedUser['username'].toString().trim()
            : requestedUsername;

    final profileMap = matchedUser['profile'] is Map<String, dynamic>
        ? matchedUser['profile'] as Map<String, dynamic>
        : null;

    final realNameRaw = profileMap?['realName']?.toString().trim();
    final realName =
        (realNameRaw != null && realNameRaw.isNotEmpty) ? realNameRaw : null;
    final avatarRaw = profileMap?['userAvatar']?.toString().trim();
    final avatarUrl =
        (avatarRaw != null && avatarRaw.isNotEmpty) ? avatarRaw : null;
    final globalRanking = _asInt(profileMap?['ranking']);

    var easy = 0;
    var medium = 0;
    var hard = 0;
    var total = 0;
    int? totalSubmissions;

    final submitStats = matchedUser['submitStats'];
    if (submitStats is Map<String, dynamic>) {
      final acList = submitStats['acSubmissionNum'];
      if (acList is List) {
        for (final entry in acList) {
          if (entry is! Map<String, dynamic>) continue;
          final diff = entry['difficulty']?.toString() ?? '';
          final count = _asInt(entry['count']) ?? 0;
          final subs = _asInt(entry['submissions']);
          switch (diff) {
            case 'All':
              total = count;
              totalSubmissions = subs;
              break;
            case 'Easy':
              easy = count;
              break;
            case 'Medium':
              medium = count;
              break;
            case 'Hard':
              hard = count;
              break;
          }
        }
      }
    }

    if (total == 0 && (easy + medium + hard) > 0) {
      total = easy + medium + hard;
    }

    int? streakDays;
    int? totalActiveDays;
    Map<int, int>? calendar;
    final userCalendar = matchedUser['userCalendar'];
    if (userCalendar is Map<String, dynamic>) {
      streakDays = _asInt(userCalendar['streak']);
      totalActiveDays = _asInt(userCalendar['totalActiveDays']);
      calendar = LeetCodeProfile.parseCalendarJson(
        userCalendar['submissionCalendar']?.toString(),
      );
    }

    final recentList = <LeetCodeSubmission>[];
    final rawRecent = data['recentAcSubmissionList'];
    if (rawRecent is List) {
      for (final item in rawRecent) {
        if (item is Map<String, dynamic>) {
          recentList.add(LeetCodeSubmission.fromJson(item));
        }
      }
    }

    return LeetCodeProfile(
      username: canonicalUsername,
      realName: realName,
      avatarUrl: avatarUrl,
      globalRanking: (globalRanking != null && globalRanking > 0)
          ? globalRanking
          : null,
      easySolved: easy,
      mediumSolved: medium,
      hardSolved: hard,
      totalSolved: total,
      totalSubmissions: totalSubmissions,
      streakDays: streakDays,
      totalActiveDays: totalActiveDays,
      submissionCalendar: calendar,
      recentSubmissions: recentList,
    );
  }

  int? _asInt(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}

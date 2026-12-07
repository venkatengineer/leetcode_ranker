import 'dart:convert';
import 'package:code_clash/services/leetcode/leetcode_exceptions.dart';
import 'package:code_clash/services/leetcode/leetcode_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('parses valid LeetCode GraphQL profile with calendar and submissions',
      () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'data': {
            'matchedUser': {
              'username': 'lee215',
              'profile': {
                'realName': 'Lee',
                'userAvatar': 'https://example.com/a.png',
                'ranking': 1234,
              },
              'submitStats': {
                'acSubmissionNum': [
                  {'difficulty': 'All', 'count': 700, 'submissions': 2000},
                  {'difficulty': 'Easy', 'count': 100, 'submissions': 300},
                  {'difficulty': 'Medium', 'count': 400, 'submissions': 1100},
                  {'difficulty': 'Hard', 'count': 200, 'submissions': 600},
                ],
              },
              'userCalendar': {
                'streak': 5,
                'totalActiveDays': 42,
                'submissionCalendar': '{"1767398400": 3}',
              },
            },
            'recentAcSubmissionList': [
              {
                'id': '99',
                'title': 'Two Sum',
                'titleSlug': 'two-sum',
                'timestamp': '1767398400',
                'lang': 'python3',
              },
            ],
          },
        }),
        200,
      );
    });

    final service = LeetCodeGraphqlService(httpClient: client);
    final profile = await service.fetchProfile('lee215');

    expect(profile.username, 'lee215');
    expect(profile.realName, 'Lee');
    expect(profile.globalRanking, 1234);
    expect(profile.easySolved, 100);
    expect(profile.mediumSolved, 400);
    expect(profile.hardSolved, 200);
    expect(profile.totalSolved, 700);
    expect(profile.clashPoints, 100 * 1 + 400 * 3 + 200 * 5);
    expect(profile.streakDays, 5);
    expect(profile.totalActiveDays, 42);
    expect(profile.submissionCalendar?[1767398400], 3);
    expect(profile.recentSubmissions.length, 1);
    expect(profile.recentSubmissions.first.title, 'Two Sum');
  });

  test('handles missing optional fields without fabricating values', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'data': {
            'matchedUser': {
              'username': 'minimal_user',
              'profile': {'realName': '', 'userAvatar': '', 'ranking': 0},
              'submitStats': {
                'acSubmissionNum': [
                  {'difficulty': 'Easy', 'count': 4, 'submissions': 5},
                  {'difficulty': 'Medium', 'count': 2, 'submissions': 3},
                  {'difficulty': 'Hard', 'count': 1, 'submissions': 1},
                ],
              },
              'userCalendar': null,
            },
            'recentAcSubmissionList': null,
          },
        }),
        200,
      );
    });

    final service = LeetCodeGraphqlService(httpClient: client);
    final profile = await service.fetchProfile('minimal_user');

    expect(profile.username, 'minimal_user');
    expect(profile.realName, isNull);
    expect(profile.globalRanking, isNull);
    expect(profile.totalSolved, 7);
    expect(profile.clashPoints, 4 * 1 + 2 * 3 + 1 * 5);
    expect(profile.streakDays, isNull);
    expect(profile.submissionCalendar, isNull);
    expect(profile.recentSubmissions, isEmpty);
  });

  test('throws LeetCodeUserNotFoundException when matchedUser is null',
      () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'errors': [
            {'message': 'That user does not exist.'},
          ],
          'data': {'matchedUser': null},
        }),
        200,
      );
    });

    final service = LeetCodeGraphqlService(httpClient: client);
    expect(
      () => service.fetchProfile('nobody_here'),
      throwsA(isA<LeetCodeUserNotFoundException>()),
    );
  });

  test('throws LeetCodeRateLimitException on HTTP 429', () async {
    final client = MockClient((request) async => http.Response('Too Many', 429));
    final service = LeetCodeGraphqlService(httpClient: client);

    expect(
      () => service.fetchProfile('lee215'),
      throwsA(isA<LeetCodeRateLimitException>()),
    );
  });
}

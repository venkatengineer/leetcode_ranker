sealed class LeetCodeException implements Exception {
  const LeetCodeException(this.message);
  final String message;

  @override
  String toString() => message;
}

class LeetCodeUserNotFoundException extends LeetCodeException {
  const LeetCodeUserNotFoundException(this.username)
      : super('LeetCode user "$username" was not found.');

  final String username;
}

class LeetCodeRateLimitException extends LeetCodeException {
  const LeetCodeRateLimitException()
      : super('LeetCode rate limit reached. Please try again in a moment.');
}

class LeetCodeNetworkException extends LeetCodeException {
  const LeetCodeNetworkException([
    super.message = 'Network error while reaching LeetCode. Check your connection.',
  ]);
}

class LeetCodeInvalidResponseException extends LeetCodeException {
  const LeetCodeInvalidResponseException([
    super.message = 'Unexpected response format from LeetCode.',
  ]);
}

sealed class GitHubException implements Exception {
  const GitHubException(this.message);
  final String message;

  @override
  String toString() => message;
}

class GitHubUserNotFoundException extends GitHubException {
  const GitHubUserNotFoundException(this.username)
      : super('GitHub user "$username" was not found.');

  final String username;
}

class GitHubRateLimitException extends GitHubException {
  const GitHubRateLimitException()
      : super(
          'GitHub API rate limit reached. Try again later or connect the backend proxy.',
        );
}

class GitHubNetworkException extends GitHubException {
  const GitHubNetworkException([
    super.message = 'Network error while reaching GitHub.',
  ]);
}

class GitHubInvalidResponseException extends GitHubException {
  const GitHubInvalidResponseException([
    super.message = 'Unexpected response format from GitHub.',
  ]);
}

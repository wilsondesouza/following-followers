class GitHubUser {
  final String login;
  final String avatarUrl;
  final String htmlUrl;

  GitHubUser({
    required this.login,
    required this.avatarUrl,
    required this.htmlUrl,
  });

  factory GitHubUser.fromJson(Map<String, dynamic> json) {
    return GitHubUser(
      login: json['login'] ?? '',
      avatarUrl: json['avatar_url'] ?? '',
      htmlUrl: json['html_url'] ?? '',
    );
  }
}

class ComparisonResult {
  final List<GitHubUser> notFollowedBack;
  final List<GitHubUser> notFollowingBack;

  ComparisonResult({
    required this.notFollowedBack,
    required this.notFollowingBack,
  });
}

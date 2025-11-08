import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/github_user.dart';

class UserListItem extends StatelessWidget {
  final GitHubUser user;

  const UserListItem({super.key, required this.user});

  Future<void> _launchUrl() async {
    final uri = Uri.parse(user.htmlUrl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch ${user.htmlUrl}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      leading: CircleAvatar(
        backgroundImage: NetworkImage(user.avatarUrl),
        radius: 24,
      ),
      title: Text(
        user.login,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
      subtitle: Text(
        user.htmlUrl,
        style: const TextStyle(
          color: Color(0xFF8b949e),
          fontSize: 12,
        ),
      ),
      trailing: IconButton(
        icon: const Icon(
          Icons.open_in_new,
          color: Color(0xFF2ea44f),
        ),
        onPressed: _launchUrl,
      ),
      onTap: _launchUrl,
    );
  }
}

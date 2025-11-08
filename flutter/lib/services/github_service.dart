import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/github_user.dart';

class GitHubService {
  static const String baseUrl = 'https://api.github.com';

  Future<List<GitHubUser>> _fetchAll(String url, String? token) async {
    List<GitHubUser> results = [];
    int page = 1;

    while (true) {
      final headers = <String, String>{};
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'token $token';
      }

      final response = await http.get(
        Uri.parse('$url?per_page=100&page=$page'),
        headers: headers,
      );

      if (response.statusCode == 401) {
        throw Exception('Token inválido. Verifique e tente novamente.');
      } else if (response.statusCode == 403) {
        throw Exception(
            'Limite de requisições atingido. Use um token pessoal.');
      } else if (response.statusCode != 200) {
        throw Exception('Erro ao buscar dados: ${response.statusCode}');
      }

      final List<dynamic> data = json.decode(response.body);
      if (data.isEmpty) break;

      results.addAll(data.map((json) => GitHubUser.fromJson(json)).toList());

      if (data.length < 100) break;
      page++;
    }

    return results;
  }

  Future<ComparisonResult> compareFollowers(
      String username, String? token) async {
    try {
      // Buscar followers e following em paralelo
      final results = await Future.wait([
        _fetchAll('$baseUrl/users/$username/followers', token),
        _fetchAll('$baseUrl/users/$username/following', token),
      ]);

      final followers = results[0];
      final following = results[1];

      // Criar sets para comparação
      final followersSet = followers.map((u) => u.login).toSet();
      final followingSet = following.map((u) => u.login).toSet();

      // Seguidores que você não segue
      final notFollowedBack =
          followers.where((u) => !followingSet.contains(u.login)).toList();

      // Seguindo que não te seguem
      final notFollowingBack =
          following.where((u) => !followersSet.contains(u.login)).toList();

      return ComparisonResult(
        notFollowedBack: notFollowedBack,
        notFollowingBack: notFollowingBack,
      );
    } catch (e) {
      rethrow;
    }
  }

  String? extractUsername(String url) {
    try {
      final uri = Uri.parse(url);
      if (uri.host != 'github.com') return null;
      final parts = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      return parts.isNotEmpty ? parts[0] : null;
    } catch (e) {
      return null;
    }
  }
}

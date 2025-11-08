import 'package:flutter/material.dart';
import '../services/github_service.dart';
import '../models/github_user.dart';
import '../widgets/user_list_item.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();
  final GitHubService _service = GitHubService();

  bool _isLoading = false;
  ComparisonResult? _result;
  String? _errorMessage;

  @override
  void dispose() {
    _urlController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _compareFollowers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _result = null;
    });

    final url = _urlController.text.trim();
    final token = _tokenController.text.trim();

    final username = _service.extractUsername(url);
    if (username == null) {
      setState(() {
        _errorMessage =
            'URL inválida. Use o formato: https://github.com/usuario';
        _isLoading = false;
      });
      return;
    }

    try {
      final result = await _service.compareFollowers(
        username,
        token.isEmpty ? null : token,
      );
      setState(() {
        _result = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Row(
            children: [
              Image.asset(
                'assets/OIG4.png',
                width: 32,
                height: 32,
              ),
              const SizedBox(width: 12),
              const Text(
                'GitHub Followverso',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Link do perfil do GitHub:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _urlController,
                        decoration: const InputDecoration(
                          hintText: 'https://github.com/usuario',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Token pessoal (opcional):',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF8b949e),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _tokenController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: 'Personal Access Token',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Para evitar limites, gere um token em:\ngithub.com/settings/tokens',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF8b949e),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _compareFollowers,
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Comparar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: Colors.red.shade900.withOpacity(0.3),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
              if (_result != null) ...[
                const SizedBox(height: 16),
                _buildResultTabs(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultTabs() {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Não segue de volta'),
              Tab(text: 'Não te segue'),
            ],
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: TabBarView(
              children: [
                _buildUserList(_result!.notFollowedBack),
                _buildUserList(_result!.notFollowingBack),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserList(List<GitHubUser> users) {
    if (users.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'Nenhum usuário encontrado.',
            style: TextStyle(
              color: Color(0xFF8b949e),
              fontSize: 16,
            ),
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListView.separated(
        padding: const EdgeInsets.all(8),
        itemCount: users.length,
        separatorBuilder: (context, index) => const Divider(
          color: Color(0xFF30363d),
          height: 1,
        ),
        itemBuilder: (context, index) {
          return UserListItem(user: users[index]);
        },
      ),
    );
  }
}

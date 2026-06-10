import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../services/client_repository.dart';
import 'client_list_screen.dart';

class MenuScreen extends StatefulWidget {
  static const routeName = '/menu';
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _authService = AuthService(ClientRepository());
  final _clientRepo = ClientRepository();
  String _userName = '';
  String _message = '';

  @override
  void initState() {
    super.initState();
    _initName();
  }

  Future<void> _initName() async {
    final name = await _authService.userName();
    if (!mounted) return;
    setState(() => _userName = name);
  }

  Future<void> _loadClients() async {
    setState(() => _message = 'Chargement en cours...');
    final loginId = await _authService.currentLoginId();
    if (loginId == null) {
      setState(() => _message = 'Aucun identifiant trouvé.');
      return;
    }
    final ok = await _clientRepo.synchronizeClientList(loginId);
    setState(() => _message =
        ok ? 'Chargement/MAJ effectif.' : 'Impossible de charger les clients.');
  }

  Future<void> _uploadGeo() async {
    setState(() => _message = 'Envoi en cours...');
    final ok = await _clientRepo.uploadGeolocationChanges();
    setState(() => _message = ok
        ? 'Données géolocalisation envoyées avec succès.'
        : 'Échec de l’envoi.');
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  Widget _menuTile(String label, IconData icon, VoidCallback onTap,
      {String? subtitle}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade700,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(label),
        subtitle: subtitle != null ? Text(subtitle) : null,
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Menu principal')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.green.shade50,
            padding: const EdgeInsets.all(18),
            child: Text('Utilisateur : $_userName',
                style: const TextStyle(fontSize: 16)),
          ),
          Expanded(
            child: ListView(
              children: [
                _menuTile(
                    'Charger / MAJ clients', Icons.download, _loadClients),
                _menuTile('Liste clients', Icons.list, () {
                  Navigator.pushNamed(context, ClientListScreen.routeName);
                }),
                _menuTile('Envoyer géolocalisation', Icons.upload, _uploadGeo),
                _menuTile('Quitter', Icons.exit_to_app, _logout),
              ],
            ),
          ),
          if (_message.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(_message),
            ),
        ],
      ),
    );
  }
}

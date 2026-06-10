import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../services/client_repository.dart';
import 'menu_screen.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/login';
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String _error = '';
  bool _obscure = true;
  late final AuthService _authService;

  @override
  void initState() {
    super.initState();
    _authService = AuthService(ClientRepository());
    _loadStoredLogin();
  }

  Future<void> _loadStoredLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final login = prefs.getString('login_id');
    if (login != null) {
      _loginController.text = login;
    }
  }

  void _setError(String text) {
    setState(() {
      _error = text;
    });
  }

  Future<void> _login() async {
    final login = _loginController.text.trim().toUpperCase();
    final password = _passwordController.text.trim();

    if (login.isEmpty) {
      _setError('Veuillez saisir votre identifiant.');
      return;
    }
    if (password.isEmpty) {
      _setError('Veuillez saisir votre mot de passe.');
      return;
    }

    setState(() {
      _loading = true;
      _error = '';
    });

    Navigator.pushReplacementNamed(context, MenuScreen.routeName);

    /*try {
      final ok = await _authService.login(login, password);
      if (ok) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, MenuScreen.routeName);
      } else {
        _setError('Login / Mot de passe incorrect ou appareil déjà associé.');
      }
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }*/
  }

  Future<void> _clearSettings() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Réinitialiser'),
        content: const Text(
            'Voulez-vous réinitialiser les paramètres de connexion ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Continuer')),
        ],
      ),
    );
    if (confirm != true) return;

    final password = await showDialog<String>(
      context: context,
      builder: (_) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('Mot de passe de réinitialisation'),
          content: TextField(
            controller: controller,
            obscureText: true,
            decoration: const InputDecoration(hintText: 'Mot de passe'),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler')),
            TextButton(
                onPressed: () => Navigator.pop(context, controller.text),
                child: const Text('Valider')),
          ],
        );
      },
    );
    if (password == null) return;

    try {
      await _authService.clearSettings(password);
      _setError('Paramètres réinitialisés.');
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> _recoverData() async {
    try {
      await _authService.recoverData();
      _setError('Données envoyées avec succès.');
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connexion Baobab CIV'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_upload_outlined),
            tooltip: 'Récupération anciennes données',
            onPressed: _recoverData,
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              const CircleAvatar(
                radius: 42,
                backgroundColor: Colors.white,
                child: Icon(Icons.location_on, size: 42, color: Colors.green),
              ),
              const SizedBox(height: 16),
              const Text('Baobab Côte d’Ivoire',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Géolocalisation Clients',
                  style: TextStyle(color: Colors.black54)),
              const SizedBox(height: 24),
              TextField(
                controller: _loginController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                    labelText: 'Identifiant', hintText: 'Ex : GP01'),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _passwordController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Mot de passe',
                  suffixIcon: IconButton(
                    icon: Icon(
                        _obscure ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 18),
              if (_error.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(_error,
                              style: const TextStyle(color: Colors.red))),
                    ],
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Se connecter'),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _clearSettings,
                icon: const Icon(Icons.refresh),
                label: const Text('Réinitialiser l’utilisateur'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

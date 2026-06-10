import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../services/client_repository.dart';

class AuthService {
  static const _host = 'http://172.20.227.53/api';
  static const _user = 'admin';
  static const _pass = 'AdhYvkZyOEQ548';

  final ClientRepository clientRepository;

  AuthService(this.clientRepository);

  Future<bool> isFirstConnect() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('first_connect') == null;
  }

  Future<String?> currentLoginId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('first_connect');
  }

  Future<bool> login(String loginId, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final storedLogin = prefs.getString('first_connect');
    final savedPassword = prefs.getString('password');

    if (storedLogin == null) {
      final data = await _fetchLoginData(loginId);
      if (data == null) return false;
      if (data['password'] != password) return false;
      await prefs.setString('first_connect', loginId);
      await prefs.setString('login_id', loginId);
      await prefs.setString('password', password);
      await prefs.setString('user_name', data['name'] ?? loginId);
      await clientRepository.saveLoginData(loginId, password, data['name']);
      return true;
    }

    if (storedLogin != loginId) return false;
    return savedPassword == password;
  }

  Future<Map<String, dynamic>?> _fetchLoginData(String loginId) async {
    final uri = Uri.parse('$_host/login/$loginId');
    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Basic ${base64Encode(utf8.encode('$_user:$_pass'))}',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200) return null;
    return json.decode(response.body) as Map<String, dynamic>;
  }

  Future<void> clearSettings(String resetPassword) async {
    if (resetPassword != 'ivoire') {
      throw Exception('Mot de passe incorrect.');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await clientRepository.deleteAllClients();
    await clientRepository.clearLoginData();
  }

  Future<void> recoverData() async {
    await clientRepository.uploadPendingData();
  }

  Future<String> userName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_name') ?? '';
  }
}

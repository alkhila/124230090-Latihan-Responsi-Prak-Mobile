import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthController extends ChangeNotifier {
  final AuthService _service = AuthService();

  Future<bool> register(String username, String password) async {
    final exists = _service.getUser(username);
    if (exists != null) return false;

    // Pembuatan objek User disederhanakan (tanpa name, nim, photoPath)
    final u = User(
      username: username,
      password: password,
    );
    await _service.register(u);
    return true;
  }

  Future<bool> login(String username, String password) async {
    final u = _service.getUser(username);
    if (u == null) return false;
    if (u.password != password) return false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('session_username', username);
    return true;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('session_username');
  }

  Future<String?> currentUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('session_username');
  }
}

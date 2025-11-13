import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  // Hapus kunci statis lama (static const String _key = 'favorites';)

  // Fungsi helper untuk mendapatkan kunci unik berdasarkan username yang sedang login
  Future<String> _getUserKey() async {
    final prefs = await SharedPreferences.getInstance();

    // Asumsi: 'session_username' sudah disimpan di SharedPreferences oleh AuthController
    // Ini memastikan data terisolasi per akun
    final username = prefs.getString('session_username') ?? 'guest';

    return 'favorites_$username';
  }

  Future<List<int>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getUserKey(); // Menggunakan kunci dinamis

    final s = prefs.getString(key);
    if (s == null) return [];
    final List list = json.decode(s);
    return list.map((e) => e as int).toList();
  }

  Future<void> setFavorites(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getUserKey(); // Menggunakan kunci dinamis

    await prefs.setString(key, json.encode(ids));
  }

  Future<void> toggleFavorite(int malId) async {
    final favs = await getFavorites();
    if (favs.contains(malId)) {
      favs.remove(malId);
    } else {
      favs.add(malId);
    }
    await setFavorites(favs);
  }

  Future<bool> isFavorite(int malId) async {
    final favs = await getFavorites();
    return favs.contains(malId);
  }
}

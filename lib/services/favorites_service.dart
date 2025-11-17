import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  Future<String> _getUserKey() async {
    final prefs = await SharedPreferences.getInstance();

    final username = prefs.getString('session_username') ?? 'guest';

    return 'favorites_$username';
  }

  Future<List<int>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getUserKey();

    final s = prefs.getString(key);
    if (s == null) return [];
    final List list = json.decode(s);
    return list.map((e) => e as int).toList();
  }

  Future<void> setFavorites(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getUserKey();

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

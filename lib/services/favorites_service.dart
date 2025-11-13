import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const String _key = 'favorites';

  Future<List<int>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_key);
    if (s == null) return [];
    final List list = json.decode(s);
    return list.map((e) => e as int).toList();
  }

  Future<void> setFavorites(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json.encode(ids));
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

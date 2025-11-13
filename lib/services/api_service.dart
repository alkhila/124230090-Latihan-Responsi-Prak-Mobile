import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/anime_model.dart';

class ApiService {
  static const String _base = 'https://api.jikan.moe/v4/top/anime';

  Future<List<Anime>> fetchTopAnime() async {
    final res = await http.get(Uri.parse(_base));
    if (res.statusCode == 200) {
      final j = json.decode(res.body);
      final List data = j['data'] ?? [];
      return data.map((e) => Anime.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load top anime');
    }
  }
}

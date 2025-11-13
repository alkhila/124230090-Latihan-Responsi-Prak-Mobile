import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../services/api_service.dart';
import '../models/anime_model.dart';
import 'detail_view.dart';

class FavoritesView extends StatefulWidget {
  const FavoritesView({Key? key}) : super(key: key);

  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<FavoritesView> {
  final FavoritesService _fav = FavoritesService();
  final ApiService _api = ApiService();
  List<Anime> favAnimes = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState((){ loading = true; });
    final ids = await _fav.getFavorites();
    // fetch top list and filter by ids (simple approach)
    final top = await _api.fetchTopAnime();
    favAnimes = top.where((a) => ids.contains(a.malId)).toList();
    setState((){ loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Favorites'),
      ),
      body: loading ? Center(child: CircularProgressIndicator()) 
      : favAnimes.isEmpty ? Center(child: Text('No favorites yet')) :
      ListView.builder(
        itemCount: favAnimes.length,
        itemBuilder: (context, i) {
          final a = favAnimes[i];
          return ListTile(
            leading: Image.network(a.imageUrl, width: 50, fit: BoxFit.cover, errorBuilder: (_,__,___)=>Container(width:50,color:Colors.grey)),
            title: Text(a.title),
            subtitle: Row(children: [Icon(Icons.star,size:14,color:Colors.orange), SizedBox(width:4), Text(a.score.toString())]),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailView(anime: a))),
          );
        },
      ),
    );
  }
}

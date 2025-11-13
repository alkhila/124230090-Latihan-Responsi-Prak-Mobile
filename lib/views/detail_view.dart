import 'package:flutter/material.dart';
import '../models/anime_model.dart';
import '../services/favorites_service.dart';

class DetailView extends StatefulWidget {
  final Anime anime;
  const DetailView({Key? key, required this.anime}) : super(key: key);

  @override
  State<DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<DetailView> {
  final FavoritesService _fav = FavoritesService();
  bool isFav = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _check();
  }

  void _check() async {
    final r = await _fav.isFavorite(widget.anime.malId);
    setState(() { isFav = r; loading = false; });
  }

  void _toggle() async {
    await _fav.toggleFavorite(widget.anime.malId);
    final r = await _fav.isFavorite(widget.anime.malId);
    setState(() { isFav = r; });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isFav ? 'Added to favorites' : 'Removed from favorites')));
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.anime;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(),
        title: Text(a.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: loading ? CircularProgressIndicator(color: Colors.white) : Icon(isFav ? Icons.favorite : Icons.favorite_border),
            onPressed: loading ? null : _toggle,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Image.network(a.imageUrl, height: 300, fit: BoxFit.cover, errorBuilder: (_,__,___)=>Container(height:300,color:Colors.grey))),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Text(a.title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                SizedBox(width: 8),
                Column(
                  children: [
                    Icon(Icons.star, color: Colors.orange),
                    Text(a.score.toString()),
                  ],
                )
              ],
            ),
            SizedBox(height: 12),
            Text('Synopsis', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(a.synopsis.isEmpty ? 'No synopsis available.' : a.synopsis),
          ],
        ),
      ),
    );
  }
}

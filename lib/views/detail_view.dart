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
    if (mounted) {
      setState(() {
        isFav = r;
        loading = false;
      });
    }
  }

  void _toggle() async {
    await _fav.toggleFavorite(widget.anime.malId);
    final r = await _fav.isFavorite(widget.anime.malId);
    if (mounted) {
      setState(() {
        isFav = r;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text(isFav ? 'Added to favorites' : 'Removed from favorites')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.anime;
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(a.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        elevation: 1,
        actions: [
          IconButton(
            icon: loading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Theme.of(context).primaryColor, strokeWidth: 2),
                  )
                : Icon(isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.pinkAccent : null),
            onPressed: loading ? null : _toggle,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.0),
                child: Image.network(
                  a.imageUrl,
                  height: 350,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 350,
                    width: double.infinity,
                    color: Colors.grey[300],
                    child: const Center(
                        child: Icon(Icons.image_not_supported,
                            size: 50, color: Colors.grey)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.title,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Colors.indigo[900],
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text('Anime TV Series',
                          style: TextStyle(fontSize: 14, color: Colors.grey)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Rating (Revisi 3: Bintang kuning dan skor)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 24),
                    const SizedBox(width: 4),
                    Text(
                      a.score.toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                )
              ],
            ),
            const SizedBox(height: 20),
            Divider(color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text('Synopsis',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor)),
            const SizedBox(height: 8),
            Text(
              a.synopsis.isEmpty ? 'No synopsis available.' : a.synopsis,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

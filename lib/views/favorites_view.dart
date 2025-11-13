import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../services/api_service.dart';
import '../models/anime_model.dart';
import 'detail_view.dart';
import '../main.dart'; // Import main.dart untuk routeObserver

class FavoritesView extends StatefulWidget {
  const FavoritesView({Key? key}) : super(key: key);

  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

// Tambahkan mixin RouteAware
class _FavoritesViewState extends State<FavoritesView> with RouteAware {
  final FavoritesService _fav = FavoritesService();
  final ApiService _api = ApiService();
  List<Anime> favAnimes = [];
  bool loading = true;

  // Variabel untuk menyimpan referensi rute yang sedang aktif
  ModalRoute<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pastikan kita hanya subscribe sekali
    if (_route == null) {
      // Mendapatkan rute saat ini
      final ModalRoute<dynamic>? currentRoute = ModalRoute.of(context);
      if (currentRoute != null) {
        // Melakukan subscribe dan menyimpan referensi rute
        routeObserver.subscribe(this, currentRoute);
        _route = currentRoute;
      }
    }
  }

  @override
  void dispose() {
    // Memastikan kita hanya unsubscribe jika kita berhasil subscribe
    if (_route != null) {
      routeObserver.unsubscribe(this);
    }
    super.dispose();
  }

  // Method ini dipanggil saat rute di atasnya di-pop (kembali dari DetailView)
  @override
  void didPopNext() {
    // Paksa reload data
    if (mounted) {
      _load();
    }
  }

  Future<void> _load() async {
    if (!mounted) return;

    setState(() {
      // Hanya tampilkan loading jika data belum ada
      if (favAnimes.isEmpty) {
        loading = true;
      }
    });

    final ids = await _fav.getFavorites();
    final top = await _api.fetchTopAnime();
    favAnimes = top.where((a) => ids.contains(a.malId)).toList();

    if (!mounted) return;
    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Halaman ini tidak memiliki AppBar sendiri karena di-nest di HomeView
    return loading
        ? Center(
            child: CircularProgressIndicator(
                color: Theme.of(context).primaryColor))
        : RefreshIndicator(
            onRefresh: _load,
            color: Theme.of(context).primaryColor,
            child: favAnimes.isEmpty
                ? Center(
                    child: Text('No favorites yet 💔',
                        style:
                            TextStyle(color: Colors.grey[600], fontSize: 18)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    itemCount: favAnimes.length,
                    itemBuilder: (context, i) {
                      final a = favAnimes[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8.0),
                            child: Image.network(
                              a.imageUrl,
                              width: 60,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                  width: 60,
                                  height: 80,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image,
                                      size: 30, color: Colors.grey)),
                            ),
                          ),
                          title: Text(a.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 16)),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Row(children: [
                              const Icon(Icons.star,
                                  size: 16, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text(a.score.toString(),
                                  style: const TextStyle(fontSize: 14)),
                            ]),
                          ),
                          onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => DetailView(anime: a))),
                        ),
                      );
                    },
                  ),
          );
  }
}

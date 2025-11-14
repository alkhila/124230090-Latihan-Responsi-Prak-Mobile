import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../services/api_service.dart';
import '../models/anime_model.dart';
import 'detail_view.dart';
import '../main.dart';

class FavoritesView extends StatefulWidget {
  const FavoritesView({Key? key}) : super(key: key);

  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<FavoritesView> with RouteAware {
  final FavoritesService _fav = FavoritesService();
  final ApiService _api = ApiService();
  List<Anime> favAnimes = [];
  bool loading = true;

  ModalRoute<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_route == null) {
      final ModalRoute<dynamic>? currentRoute = ModalRoute.of(context);
      if (currentRoute != null) {
        routeObserver.subscribe(this, currentRoute);
        _route = currentRoute;
      }
    }
  }

  @override
  void dispose() {
    if (_route != null) {
      routeObserver.unsubscribe(this);
    }
    super.dispose();
  }

  @override
  void didPopNext() {
    if (mounted) {
      _load();
    }
  }

  Future<void> _load() async {
    if (!mounted) return;

    setState(() {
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
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color lightTextColor =
        Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white;

    return loading
        ? Center(child: CircularProgressIndicator(color: primaryColor))
        : RefreshIndicator(
            onRefresh: _load,
            color: primaryColor,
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
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Container(
                                  width: 60,
                                  height: 80,
                                  color: Colors.grey[800],
                                  child: Icon(Icons.image,
                                      size: 30, color: Colors.grey[400])),
                            ),
                          ),
                          title: Text(a.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: primaryColor)),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Row(children: [
                              const Icon(Icons.star,
                                  size: 16, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text(a.score.toString(),
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: lightTextColor.withOpacity(0.7))),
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

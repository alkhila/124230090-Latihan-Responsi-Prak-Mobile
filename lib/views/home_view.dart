import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/anime_controller.dart';
import 'detail_view.dart';
import 'favorites_view.dart';
import 'profile_view.dart';
import '../services/favorites_service.dart';
import '../models/anime_model.dart';

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedIndex = 0;
  Key favoritesKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    final ctrl = Provider.of<AnimeController>(context, listen: false);
    if (ctrl.animes.isEmpty) {
      ctrl.load();
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 1) {
        favoritesKey = UniqueKey();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Top Anime', 'My Favorites', 'Profile'];
    final currentTitle = titles[_selectedIndex];

    final List<Widget> currentWidgets = <Widget>[
      const _AnimeListContent(),
      FavoritesView(key: favoritesKey),
      const ProfileView(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(currentTitle,
            style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Theme.of(context).textTheme.titleLarge?.color)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: currentWidgets,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}

class _AnimeListContent extends StatelessWidget {
  const _AnimeListContent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ctrl = Provider.of<AnimeController>(context);
    final size = MediaQuery.of(context).size;

    if (ctrl.loading) {
      return Center(
          child:
              CircularProgressIndicator(color: Theme.of(context).primaryColor));
    }

    if (ctrl.error != null) {
      return Center(
        child: Text(
          'Error: ${ctrl.error}',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      );
    }

    return RefreshIndicator(
      color: Theme.of(context).primaryColor,
      onRefresh: () async => await ctrl.load(),
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: size.width < 600 ? 2 : 4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.6,
        ),
        itemCount: ctrl.animes.length,
        itemBuilder: (context, i) {
          final a = ctrl.animes[i];
          return _AnimeCard(anime: a);
        },
      ),
    );
  }
}

class _AnimeCard extends StatefulWidget {
  final Anime anime;
  const _AnimeCard({required this.anime});

  @override
  State<_AnimeCard> createState() => _AnimeCardState();
}

class _AnimeCardState extends State<_AnimeCard> {
  final FavoritesService _fav = FavoritesService();
  bool isFav = false;
  bool checking = true;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  void _checkFavoriteStatus() async {
    final status = await _fav.isFavorite(widget.anime.malId);
    if (mounted) {
      setState(() {
        isFav = status;
        checking = false;
      });
    }
  }

  void _toggleFavorite() async {
    if (checking) return;

    setState(() {
      isFav = !isFav;
      checking = true;
    });

    await _fav.toggleFavorite(widget.anime.malId);

    final newStatus = await _fav.isFavorite(widget.anime.malId);
    if (mounted) {
      setState(() {
        isFav = newStatus;
        checking = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text(isFav ? 'Added to favorites' : 'Removed from favorites'),
          duration: const Duration(milliseconds: 800)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.anime;
    final textTheme = Theme.of(context).textTheme;
    final primaryColor = Theme.of(context).primaryColor;
    final darkBgColor = Theme.of(context).scaffoldBackgroundColor;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => DetailView(anime: a)),
      ),
      child: Card(
        elevation: 0.0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Area
            AspectRatio(
              aspectRatio: 0.8,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      a.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey[800],
                        child: const Center(
                          child: Icon(Icons.image_not_supported,
                              color: Colors.grey),
                        ),
                      ),
                    ),
                  ),

                  // Favorite Button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: darkBgColor.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: checking
                          ? SizedBox(
                              width: 32,
                              height: 32,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: primaryColor,
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : IconButton(
                              icon: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                color: isFav
                                    ? Colors.pinkAccent
                                    : Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.color
                                        ?.withOpacity(0.8),
                                size: 20,
                              ),
                              onPressed: _toggleFavorite,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                  minWidth: 32, minHeight: 32),
                            ),
                    ),
                  ),
                ],
              ),
            ),

            // Tittle
            Padding(
              padding:
                  const EdgeInsets.only(top: 8, left: 10, right: 10, bottom: 4),
              child: Text(
                a.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),

            // Rating
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 10, bottom: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    a.score.toString(),
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

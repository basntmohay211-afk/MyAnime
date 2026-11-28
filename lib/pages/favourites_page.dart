import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../api/api_exception.dart';
import '../models/anime.dart';
import '../services/anime_service.dart';
import '../services/favourites_service.dart';
import '../widgets/anime_card.dart';
import '../widgets/anime_grid_delegate.dart';
import '../widgets/app_drawer.dart';
import '../widgets/error_view.dart';

class FavouritesPage extends StatefulWidget {
  const FavouritesPage({super.key});

  @override
  State<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends State<FavouritesPage> {
  List<Anime> _animes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final animes = await AnimeService.getAnimesByIds(
        FavouritesService.getIds(),
      );
      if (!mounted) return;
      setState(() {
        _animes = animes;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _remove(String id) async {
    // Remove it from the screen right away, then from the storage.
    setState(() => _animes.removeWhere((anime) => anime.id == id));
    await FavouritesService.remove(id);
  }

  void _goHome() {
    // If Home is under this page, go back to it. If not, open it.
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      drawer: AppDrawer(onHome: _goHome),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = _error;
    if (error != null) {
      return ErrorView(message: error, onRetry: _load);
    }

    if (_animes.isEmpty) {
      return const Center(child: Text('No favourites yet'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: animeGridDelegate,
      itemCount: _animes.length,
      itemBuilder: (context, index) {
        final anime = _animes[index];
        return AnimeCard(
          anime: anime,
          isFavourite: true,
          onToggleFavourite: () => _remove(anime.id),
        );
      },
    );
  }
}

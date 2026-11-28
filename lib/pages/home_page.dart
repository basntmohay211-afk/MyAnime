import 'dart:async';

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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  final List<Anime> _animes = [];
  Set<String> _favouriteIds = {};

  String _query = '';
  String? _status; // null = all anime, 'upcoming' = upcoming only

  int _offset = 0;
  bool _hasMore = true;
  bool _isLoadingFirst = false;
  bool _isLoadingMore = false;
  bool _isRefreshing = false;
  bool _moreFailed = false;
  String? _error; // Error of the first page (shown with a Retry button).

  /// Increases every time the list starts again (search, filter, refresh).
  /// A response that belongs to an older number is ignored.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    debugPrint('Home: initState');
    _favouriteIds = FavouritesService.getIds().toSet();
    _scrollController.addListener(_loadMoreIfNearEnd);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // ---------------- Loading ----------------

  /// Starts the list again from page 1.
  Future<void> _loadFirstPage() async {
    final generation = ++_generation;
    setState(() {
      _animes.clear();
      _offset = 0;
      _hasMore = true;
      _isLoadingFirst = true;
      _isLoadingMore = false;
      _isRefreshing = false;
      _moreFailed = false;
      _error = null;
    });

    try {
      final page = await AnimeService.getAnimes(
        text: _query,
        status: _status,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _animes.addAll(page.animes);
        _offset = AnimeService.pageSize;
        _hasMore = page.hasMore;
        _isLoadingFirst = false;
      });
      _checkAfterBuild();
    } on ApiException catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = e.message;
        _isLoadingFirst = false;
      });
    }
  }

  /// Pull to refresh: the old list stays visible until the new one arrives.
  Future<void> _refresh() async {
    final generation = ++_generation;
    setState(() {
      _isRefreshing = true;
      _isLoadingMore = false;
    });

    try {
      final page = await AnimeService.getAnimes(
        text: _query,
        status: _status,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _animes
          ..clear()
          ..addAll(page.animes);
        _offset = AnimeService.pageSize;
        _hasMore = page.hasMore;
        _isRefreshing = false;
        _moreFailed = false;
      });
      _checkAfterBuild();
    } on ApiException catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() => _isRefreshing = false);
      _showMessage(e.message);
    }
  }

  Future<void> _loadMore() async {
    // No double requests, and stop when there is no next page.
    if (_isLoadingFirst || _isLoadingMore || _isRefreshing || !_hasMore) {
      return;
    }

    final generation = _generation;
    setState(() => _isLoadingMore = true);

    try {
      final page = await AnimeService.getAnimes(
        offset: _offset,
        text: _query,
        status: _status,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _animes.addAll(page.animes);
        // The offset moves only on success, so a retry asks for the same page.
        _offset += AnimeService.pageSize;
        _hasMore = page.hasMore;
        _isLoadingMore = false;
      });
      _checkAfterBuild();
    } on ApiException catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _isLoadingMore = false;
        _moreFailed = true;
      });
      _showMessage(e.message);
    }
  }

  void _loadMoreIfNearEnd() {
    // After a failure we wait for a new scroll before trying again.
    if (_moreFailed || _error != null || !_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.pixels + 200 >= position.maxScrollExtent) {
      _loadMore();
    }
  }

  /// Checks for the end of the list after the next frame. Used after a page
  /// arrives (it may not fill a big screen) and after a scroll ends.
  void _checkAfterBuild() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) _loadMoreIfNearEnd();
      })
      ..ensureVisualUpdate();
  }

  // ---------------- Search and filter ----------------

  void _onSearchChanged(String text) {
    setState(() {}); // Shows or hides the clear button.
    _debounce?.cancel();
    // Wait until the user stops typing, instead of one request per letter.
    _debounce = Timer(const Duration(milliseconds: 500), () => _search(text));
  }

  void _search(String text) {
    _debounce?.cancel();
    final query = text.trim();
    if (!mounted || query == _query) return;

    _query = query;
    if (query.isNotEmpty) _status = null; // Search looks in all anime.
    _loadFirstPage();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
    _search('');
  }

  void _selectStatus(String? status) {
    _debounce?.cancel();
    _searchController.clear();
    _query = '';
    _status = status;
    _loadFirstPage();
  }

  // ---------------- Favourites and navigation ----------------

  Future<void> _toggleFavourite(String id) async {
    await FavouritesService.toggle(id);
    if (!mounted) return;
    setState(() => _favouriteIds = FavouritesService.getIds().toSet());
  }

  Future<void> _openFavourites() async {
    // push keeps Home alive, so initState will NOT run again on the way back.
    // We wait until Favourites is closed, then read the saved ids again.
    await context.push('/fav');
    if (!mounted) return;
    setState(() => _favouriteIds = FavouritesService.getIds().toSet());
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MyAnime')),
      drawer: AppDrawer(onFavourites: _openFavourites),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              onSubmitted: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search anime',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _status == null,
                  onSelected: (_) => _selectStatus(null),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Upcoming'),
                  selected: _status == 'upcoming',
                  onSelected: (_) => _selectStatus('upcoming'),
                ),
              ],
            ),
          ),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_isLoadingFirst) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = _error;
    if (error != null) {
      return ErrorView(message: error, onRetry: _loadFirstPage);
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: NotificationListener<ScrollNotification>(
        // A new scroll allows retrying a page that failed.
        onNotification: (notification) {
          if (notification is ScrollStartNotification) {
            _moreFailed = false;
          } else if (notification is ScrollEndNotification) {
            // At the very bottom a drag doesn't move the list, so the
            // controller listener is not called. Check here too.
            _checkAfterBuild();
          }
          return false;
        },
        child: CustomScrollView(
          controller: _scrollController,
          // Lets the user pull to refresh even when the list is short.
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (_animes.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Text(
                    _query.isEmpty
                        ? 'No anime found'
                        : 'No results for "$_query"',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(8),
                sliver: SliverGrid.builder(
                  gridDelegate: animeGridDelegate,
                  itemCount: _animes.length,
                  itemBuilder: (context, index) {
                    final anime = _animes[index];
                    return AnimeCard(
                      anime: anime,
                      isFavourite: _favouriteIds.contains(anime.id),
                      onToggleFavourite: () => _toggleFavourite(anime.id),
                    );
                  },
                ),
              ),
            if (_isLoadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

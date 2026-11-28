import 'anime.dart';

/// One page of results.
class AnimePage {
  final List<Anime> animes;

  /// True while the response has "links.next".
  final bool hasMore;

  /// "meta.count": how many anime matched in total.
  final int? totalCount;

  const AnimePage({
    required this.animes,
    required this.hasMore,
    this.totalCount,
  });
}

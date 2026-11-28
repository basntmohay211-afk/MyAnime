/// One anime. Every value that the server may not send is nullable.
class Anime {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String? rating; // Kitsu sends averageRating as a String: "82.5"
  final int? episodeCount; // Kitsu sends episodeCount as a number

  const Anime({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    this.rating,
    this.episodeCount,
  });

  /// Never trusts the JSON. The only required value is the id: without it we
  /// can't save the anime in favourites, so we throw and the service skips it.
  factory Anime.fromJson(Map<String, dynamic> json) {
    final id = _text(json['id']);
    if (id == null) throw const FormatException('Anime without an id');

    final rawAttributes = json['attributes'];
    final attributes = rawAttributes is Map ? rawAttributes : const {};

    final poster = attributes['posterImage'];
    final imageUrl = poster is Map
        ? _text(poster['medium']) ??
              _text(poster['small']) ??
              _text(poster['original'])
        : null;

    final episodes = attributes['episodeCount'];

    return Anime(
      id: id,
      title: _text(attributes['canonicalTitle']) ?? 'Unknown title',
      description: _text(attributes['description']) ?? 'No description',
      imageUrl: imageUrl,
      rating: _text(attributes['averageRating']),
      episodeCount: episodes is num ? episodes.toInt() : null,
    );
  }

  /// Returns the value only if it is a String that is not empty.
  static String? _text(Object? value) {
    if (value is! String || value.trim().isEmpty) return null;
    return value.trim();
  }
}

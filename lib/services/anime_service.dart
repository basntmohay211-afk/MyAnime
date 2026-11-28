import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../models/anime.dart';
import '../models/anime_page.dart';

class AnimeService {
  /// 20 is the maximum page size Kitsu allows.
  static const pageSize = 20;

  /// Only the attributes that the card shows.
  static const _fields =
      'canonicalTitle,description,averageRating,episodeCount,posterImage';

  /// One page of anime, optionally filtered by text or status.
  static Future<AnimePage> getAnimes({
    int offset = 0,
    String? text,
    String? status,
  }) {
    return _getPage({
      'fields[anime]': _fields,
      'page[limit]': pageSize,
      'page[offset]': offset,
      if (text != null && text.isNotEmpty) 'filter[text]': text,
      'filter[status]': ?status,
    });
  }

  /// All the favourites with filter[id]=1,5,11 (never one request per anime).
  /// Kitsu returns 20 items at most per request, so up to 20 favourites need
  /// exactly one request, and each extra group of 20 needs one more.
  static Future<List<Anime>> getAnimesByIds(List<String> ids) async {
    final animes = <Anime>[];
    for (var start = 0; start < ids.length; start += pageSize) {
      final group = ids.skip(start).take(pageSize).join(',');
      final page = await _getPage({
        'fields[anime]': _fields,
        'filter[id]': group,
        'page[limit]': pageSize,
      });
      animes.addAll(page.animes);
    }
    return animes;
  }

  static Future<AnimePage> _getPage(Map<String, dynamic> query) async {
    try {
      final response = await ApiClient.dio.get(
        '/anime',
        queryParameters: query,
      );
      return parsePage(response.data);
    } on DioException catch (e) {
      // Network / HTTP errors -> a clear message for the user.
      throw ApiException.fromDioException(e);
    } on FormatException {
      throw const ApiException('Failed to read data from the server.');
    }
  }

  /// Turns the JSON body into an AnimePage.
  @visibleForTesting
  static AnimePage parsePage(Object? body) {
    if (body is! Map || body['data'] is! List) {
      throw const FormatException('Unexpected response shape');
    }

    final animes = <Anime>[];
    for (final item in body['data'] as List) {
      // One broken anime must never break the whole page: skip it.
      try {
        animes.add(Anime.fromJson(item as Map<String, dynamic>));
      } catch (e) {
        debugPrint('Skipped a broken anime: $e');
      }
    }

    final links = body['links'];
    final meta = body['meta'];
    final count = meta is Map ? meta['count'] : null;

    return AnimePage(
      animes: animes,
      hasMore: links is Map && links['next'] != null,
      totalCount: count is num ? count.toInt() : null,
    );
  }
}

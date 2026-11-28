import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myanime_1/api/api_exception.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/services/anime_service.dart';

void main() {
  test('null and missing values get fallbacks', () {
    final anime = Anime.fromJson(<String, dynamic>{
      'id': '1',
      'attributes': <String, dynamic>{
        'averageRating': null,
        'posterImage': null,
        'description': '',
        'episodeCount': null,
      },
    });

    expect(anime.title, 'Unknown title');
    expect(anime.description, 'No description');
    expect(anime.rating, isNull);
    expect(anime.imageUrl, isNull);
    expect(anime.episodeCount, isNull);
  });

  test('a broken anime is skipped, the others stay', () {
    final page = AnimeService.parsePage(<String, dynamic>{
      'data': [
        <String, dynamic>{'id': '1'},
        'not an anime',
        <String, dynamic>{'attributes': <String, dynamic>{}},
        <String, dynamic>{'id': '2'},
      ],
      'links': <String, dynamic>{},
    });

    expect(page.animes.map((a) => a.id), ['1', '2']);
    expect(page.hasMore, isFalse);
  });

  test('the server error detail is used as the message', () {
    final options = RequestOptions(path: '/anime');
    final error = ApiException.fromDioException(
      DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: 400,
          data: <String, dynamic>{
            'errors': [
              <String, dynamic>{
                'detail': 'Limit exceeds maximum page size of 20.',
              },
            ],
          },
        ),
      ),
    );

    expect(error.message, 'Limit exceeds maximum page size of 20.');
  });
}

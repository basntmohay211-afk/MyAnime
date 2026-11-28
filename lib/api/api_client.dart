import 'package:dio/dio.dart';

/// The ONE Dio instance of the whole app.
/// Base URL, timeouts and headers are written here and nowhere else.
class ApiClient {
  ApiClient._(); // No one needs to create an object of this class.

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://kitsu.app/api/edge',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 10),
      // Kitsu uses the JSON:API format.
      headers: {
        'Accept': 'application/vnd.api+json',
        'Content-Type': 'application/vnd.api+json',
      },
    ),
  );
}

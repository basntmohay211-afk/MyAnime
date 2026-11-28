import 'package:dio/dio.dart';

/// Our own error type.
/// The UI never deals with DioException directly, it only gets a clear message.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  /// Converts any DioException into a user-friendly ApiException.
  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException('Connection timed out. Please try again.');
      case DioExceptionType.sendTimeout:
        return const ApiException('Sending the request took too long.');
      case DioExceptionType.receiveTimeout:
        return const ApiException('The server took too long to respond.');
      case DioExceptionType.transformTimeout:
        return const ApiException('Processing the response took too long.');
      case DioExceptionType.connectionError:
        return const ApiException('No internet connection.');
      case DioExceptionType.cancel:
        return const ApiException('Request was cancelled.');
      case DioExceptionType.badCertificate:
        return const ApiException('Secure connection failed (bad certificate).');
      case DioExceptionType.badResponse:
        return ApiException._fromResponse(e.response);
      case DioExceptionType.unknown:
        return const ApiException('Something went wrong. Please try again.');
    }
  }

  /// The server answered with an error. Its own explanation comes first.
  factory ApiException._fromResponse(Response<dynamic>? response) {
    final code = response?.statusCode;
    return ApiException(
      _serverDetail(response?.data) ?? _statusMessage(code),
      statusCode: code,
    );
  }

  /// Reads errors[0].detail safely. Returns null if it is not there.
  static String? _serverDetail(Object? body) {
    if (body is! Map) return null;
    final errors = body['errors'];
    if (errors is! List || errors.isEmpty) return null;
    final first = errors.first;
    if (first is! Map) return null;
    final detail = first['detail'];
    return detail is String && detail.isNotEmpty ? detail : null;
  }

  static String _statusMessage(int? code) {
    switch (code) {
      case 400:
        return 'The request was not valid (400).';
      case 401:
        return 'Unauthorized. Please log in again.';
      case 403:
        return "You don't have permission to do this.";
      case 404:
        return 'Requested data was not found.';
      case 406:
        return "The server can't send data in the format we asked for (406).";
      case 429:
        return 'Too many requests. Slow down a little.';
      case 500:
      case 502:
      case 503:
        return 'Server error. Please try again later.';
      default:
        return 'Unexpected error ($code).';
    }
  }

  @override
  String toString() => message;
}

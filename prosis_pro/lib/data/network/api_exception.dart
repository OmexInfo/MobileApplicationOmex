import 'package:dio/dio.dart';
import 'package:prosis_pro/data/network/api_envelope.dart';

/// User-safe message plus optional technical detail for logging.
class ApiException implements Exception {
  final String message;
  final Object? cause;

  const ApiException(this.message, [this.cause]);

  factory ApiException.fromDio(DioException e) {
    final response = e.response;
    final map = ApiEnvelope.decodeToMap(response?.data);
    if (map != null) {
      final msg = map['message'] ?? map['error'] ?? map['detail'];
      if (msg is String && msg.trim().isNotEmpty) {
        return ApiException(msg.trim(), e);
      }
      final code = map['errorCode'];
      if (code != null && '$code'.trim().isNotEmpty) {
        return ApiException('Request failed ($code).', e);
      }
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('Request timed out. Check your connection.', e);
      case DioExceptionType.connectionError:
        return ApiException('Could not reach the server.', e);
      case DioExceptionType.badResponse:
        return ApiException(
          'Server error (${response?.statusCode ?? 'unknown'}).',
          e,
        );
      default:
        return ApiException('Something went wrong. Please try again.', e);
    }
  }

  @override
  String toString() => message;
}

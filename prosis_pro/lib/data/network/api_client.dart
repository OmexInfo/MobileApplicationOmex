import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:prosis_pro/core/app_config.dart';

typedef AccessTokenReader = Future<String?> Function();
typedef UnauthorizedHandler = Future<void> Function();

/// Single Dio instance for JSON APIs when [AppConfig.hasBackend] is true.
class ApiClient {
  ApiClient({
    required AccessTokenReader readAccessToken,
    required UnauthorizedHandler onUnauthorized,
  })  : _readAccessToken = readAccessToken,
        _onUnauthorized = onUnauthorized,
        _dio = Dio(
          BaseOptions(
            baseUrl: AppConfig.apiBaseUri!.toString(),
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 30),
            sendTimeout: const Duration(seconds: 15),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _readAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          if (kDebugMode) {
            debugPrint('--> ${options.method} ${options.uri}');
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            debugPrint('<-- ${response.statusCode} ${response.requestOptions.uri}');
          }
          handler.next(response);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            await _onUnauthorized();
          }
          handler.next(e);
        },
      ),
    );
  }

  final Dio _dio;
  final AccessTokenReader _readAccessToken;
  final UnauthorizedHandler _onUnauthorized;

  Dio get dio => _dio;
}

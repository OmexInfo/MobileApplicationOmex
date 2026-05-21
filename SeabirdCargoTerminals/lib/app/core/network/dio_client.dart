import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:seabird_cargo_terminals/app/core/error/app_exceptions.dart';
import 'package:seabird_cargo_terminals/utils/preference_utils.dart';

import '../../routes/app_routes.dart';

class DioClient {
  static const int timeOutDuration = 40;
  final Dio _dio;

  DioClient()
      : _dio = Dio(BaseOptions(
          connectTimeout: Duration(seconds: timeOutDuration),
          receiveTimeout: Duration(seconds: timeOutDuration),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': PreferenceUtils.getAuthToken(),
          },
        ));

  // Future<dynamic> get(String baseUrl) async {
  //   var uri = Uri.parse(baseUrl);
  //   try {
  //     var response = await Dio().get(baseUrl).timeout(const Duration(seconds: timeOutDuration));
  //     if (response.statusCode == 401) {
  //       throw UnAuthorizedException("Unauthorized Access", uri.toString());
  //     }
  //     return _processResponse(response);
  //   } on UnAuthorizedException {
  //     PreferenceUtils.clearAllPreferences();
  //     Get.offAllNamed(AppRoutes.splash);
  //     rethrow;
  //   } on CustomSocketException {
  //     throw FetchDataException('No Internet connection', uri.toString());
  //   } on TimeoutException {
  //     throw ApiNotRespondingException('API not responded in time', uri.toString());
  //   } on DioException catch (error) {
  //     throw handleError(error);
  //   }
  // }

  Future<dynamic> get(String baseUrl) async {
    var uri = Uri.parse(baseUrl);
    try {
      var response = await _dio.get(baseUrl).timeout(const Duration(seconds: timeOutDuration));
      return _processResponse(response);
    } on SocketException {
      throw FetchDataException('No Internet connection', uri.toString());
    } on TimeoutException {
      throw ApiNotRespondingException('API not responded in time', uri.toString());
    } on DioException catch (error) {
      throw handleError(error);
    }
  }

  Future<dynamic> getQueryParam(String baseUrl, {Map<String, dynamic>? queryParams}) async {
    var uri = Uri.parse(baseUrl);
    if (queryParams != null && queryParams.isNotEmpty) {
      uri = Uri.parse(baseUrl).replace(queryParameters: queryParams);
    }

    try {
      var response = await Dio()
          .get(uri.toString(), options: Options(headers: {'Content-Type': 'application/json', 'Authorization': PreferenceUtils.getAuthToken()}))
          .timeout(const Duration(seconds: timeOutDuration));
      return _processResponse(response);
    } on CustomSocketException {
      throw FetchDataException('No Internet connection', uri.toString());
    } on TimeoutException {
      throw ApiNotRespondingException('API not responded in time', uri.toString());
    } on DioException catch (error) {
      throw handleError(error);
    }
  }

  Future<dynamic> post(String url, dynamic payloadObj) async {
    var uri = Uri.parse(url);
    var payload = json.encode(payloadObj);
print("sdasd");
    try {
      var response = await Dio()
          .post(url,
              options: Options(
                headers: {'Content-Type': 'application/json', 'Authorization': PreferenceUtils.getAuthToken()},
              ),
              data: payload)
          .timeout(const Duration(seconds: timeOutDuration));
      return _processResponse(response);
    } on CustomSocketException {
      throw FetchDataException('No Internet connection', uri.toString());
    } on TimeoutException {
      throw ApiNotRespondingException('API not responded in time', uri.toString());
    } on DioException catch (error) {
      print("text -");
      print(error);
      throw handleError(error);
    }
  }

  Future<dynamic> postWithQueryParams(String url, Map<String, dynamic> queryParams) async {
    var uri = Uri.parse(url);

    try {
      var response = await Dio()
          .post(
            uri.toString(),
            queryParameters: queryParams, // Pass query params properly
            options: Options(
              headers: {
                'Content-Type': 'application/json',
                'Authorization': PreferenceUtils.getAuthToken(),
              },
            ),
          )
          .timeout(const Duration(seconds: timeOutDuration));

      return _processResponse(response);
    } on CustomSocketException {
      throw FetchDataException('No Internet connection', uri.toString());
    } on TimeoutException {
      throw ApiNotRespondingException('API not responded in time', uri.toString());
    } on DioException catch (error) {
      throw handleError(error);
    }
  }

  dynamic _processResponse(response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        return response.data;
      case 400:
        throw BadRequestException(utf8.decode(response.bodyBytes), response.request!.url.toString());
      case 401:
        _handleUnAuthorized(message: response);
      case 403:
      case 404:
        throw UnAuthorizedException(utf8.decode(response.bodyBytes), response.request!.url.toString());
      case 500:
      default:
        throw FetchDataException('Error occurred with code : ${response.statusCode}', response.request!.url.toString());
    }
  }

  dynamic handleError(DioException error) {
    if (error.response != null) {
      switch (error.response!.statusCode) {
        case 400:
          throw BadRequestException(error.response!.data.toString(), error.requestOptions.uri.toString());
        case 401:
          _handleUnAuthorized(error: error);
        case 403:
        case 404:
          throw UnAuthorizedException(error.response!.data.toString(), error.requestOptions.uri.toString());
        case 500:
        default:
          throw FetchDataException('Error occurred with code : ${error.response!.statusCode}', error.requestOptions.uri.toString());
      }
    } else {
      throw FetchDataException('Error occurred with message : ${error.message}', error.requestOptions.uri.toString());
    }
  }

  void _handleUnAuthorized({DioException? error, String? message}) {
    PreferenceUtils.setIsLogin(false);
    PreferenceUtils.clearAllPreferences();
    Get.offAllNamed(AppRoutes.login);
    throw UnAuthorizedException(error!.response!.data.toString(), error.requestOptions.uri.toString());
  }
}

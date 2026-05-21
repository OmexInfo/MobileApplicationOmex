import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:divine_savior_2507/app/app_routes.dart';
import 'package:divine_savior_2507/modules/auth/views/login_view.dart';
import 'package:divine_savior_2507/utils/utility.dart';
import 'package:get/get.dart';

import '../../utils/preference_utils.dart';
import 'app_exceptions.dart';

class DioClient {
  static const int timeOutDuration = 20;

  Future<dynamic> get(String baseUrl) async {
    var uri = Uri.parse(baseUrl);
    try {
      var response = await Dio().get(baseUrl).timeout(const Duration(seconds: timeOutDuration));
      return processResponse(response);
    } on SocketException {
      throw FetchDataException('No Internet connection', uri.toString());
    } on TimeoutException {
      throw ApiNotRespondingException('API not responded in time', uri.toString());
    } on DioException catch (error) {
      throw handleError(error);
    }
  }

  Future<dynamic> getQueryParam(
    String baseUrl, {
    Map<String, dynamic>? queryParams,
    CancelToken? cancelToken,
  }) async {
    // printDataE('Authorization', PreferenceUtils.getAuthToken());
    var uri = Uri.parse(baseUrl);

    if (queryParams != null && queryParams.isNotEmpty) {
      uri = Uri.parse(baseUrl).replace(queryParameters: queryParams);
    }
    try {
      var response = await Dio()
          .get(
            uri.toString(),
            options: Options(
              headers: {
                'Content-Type': 'application/json',
                'Authorization': PreferenceUtils.getAuthToken(),
              },
            ),
            cancelToken: cancelToken,
          )
          .timeout(const Duration(seconds: timeOutDuration));

      return processResponse(response);
    } on SocketException {
      throw FetchDataException('No Internet connection', uri.toString());
    } on TimeoutException {
      throw ApiNotRespondingException('API not responded in time', uri.toString());
    } on DioException catch (error) {
      printDataE("DioException", error);
      throw handleError(error);
    }
  }

  Future<dynamic> post(String url, dynamic payloadObj) async {
    var uri = Uri.parse(url);
    var payload = json.encode(payloadObj);

    try {
      var response = await Dio()
          .post(
            url,
            options: Options(
              headers: {
                'Content-Type': 'application/json',
                'Authorization': PreferenceUtils.getAuthToken(),
              },
            ),
            data: payload,
          )
          .timeout(const Duration(seconds: timeOutDuration));

      return processResponse(response);
    } on SocketException {
      throw FetchDataException('No Internet connection', uri.toString());
    } on TimeoutException {
      throw ApiNotRespondingException('API not responded in time', uri.toString());
    } on DioException catch (error) {
      printE(error.message);
      printE("=====DioException======");

      throw handleError(error);
    }
  }

  dynamic processResponse(response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        return response.data;
      case 400:
        throw BadRequestException(
          utf8.decode(response.bodyBytes),
          response.request!.url.toString(),
        );
      case 401:
      case 403:
      case 404:
        PreferenceUtils.setIsLogin(false);
        PreferenceUtils.setIsBiometricEnable(false);
        Get.offAll(() => LoginView());
        throw UnAuthorizedException(
          utf8.decode(response.bodyBytes),
          response.request!.url.toString(),
        );
      case 500:
      default:
        throw FetchDataException(
          'Error occurred with code : ${response.statusCode}',
          response.request!.url.toString(),
        );
    }
  }

  static dynamic handleError(DioException error) {
    if (error.response != null) {
      switch (error.response!.statusCode) {
        case 400:
          throw BadRequestException(
            error.response!.data.toString(),
            error.requestOptions.uri.toString(),
          );
        case 401:
        case 403:
        case 404:
          PreferenceUtils.setIsLogin(false);
          PreferenceUtils.setIsBiometricEnable(false);
          Get.offAll(AppRoutes.login);
          throw UnAuthorizedException(
            error.response!.data.toString(),
            error.requestOptions.uri.toString(),
          );
        case 500:
        default:
          throw FetchDataException(
            'Error occurred with code : ${error.response!.statusCode}',
            error.requestOptions.uri.toString(),
          );
      }
    } else {
      throw FetchDataException(
        'Error occurred with message : ${error.message}',
        error.requestOptions.uri.toString(),
      );
    }
  }
}

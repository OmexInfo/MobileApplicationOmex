import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pcfitment/apihandle/app_exceptions.dart';
import 'package:pcfitment/utils/preference_utils.dart';

import '../database/database_helper.dart';
import '../screen/login.dart';
import '../utils/url.dart';

class DioClient {
  static const int timeOutDuration = 20;

  //GET
  Future<dynamic> get(String baseUrl) async {
    var uri = Uri.parse(baseUrl);
    try {
      var response = await Dio()
          .get(baseUrl)
          .timeout(const Duration(seconds: timeOutDuration));
      return _processResponse(response);
    } on SocketException {
      throw FetchDataException('No Internet connection', uri.toString());
    } on TimeoutException {
      throw ApiNotRespondingException(
          'API not responded in time', uri.toString());
    } on DioException catch (error) {
      throw handleError(error);
    }
  }

  //GET QUERY
  Future<dynamic> getQueryParam(String baseUrl,
      {Map<String, dynamic>? queryParams}) async {
    var uri = Uri.parse(baseUrl);

    // Append query parameters if they are not null or empty
    if (queryParams != null && queryParams.isNotEmpty) {
      uri = Uri.parse(baseUrl).replace(queryParameters: queryParams);
    }

    try {
      var response = await Dio()
          .get(uri.toString(),
              options: Options(
                headers: {
                  'Content-Type': 'application/json',
                  'Authorization': PreferenceUtils.getAuthToken()
                },
              ))
          .timeout(const Duration(seconds: timeOutDuration));
      return _processResponse(response);
    } on SocketException {
      throw FetchDataException('No Internet connection', uri.toString());
    } on TimeoutException {
      throw ApiNotRespondingException(
          'API not responded in time', uri.toString());
    } on DioException catch (error) {
      throw handleError(error);
    }
  }

  //POST
  Future<dynamic> post(String baseUrl, dynamic payloadObj) async {
    var uri = Uri.parse(baseUrl);
    var payload = json.encode(payloadObj);
    try {
      var response = await Dio()
          .post(baseUrl,
              options: Options(
                headers: {
                  'Content-Type': 'application/json',
                  'Authorization': PreferenceUtils.getAuthToken()
                },
              ),
              data: payload)
          .timeout(const Duration(seconds: timeOutDuration));
      return _processResponse(response);
    } on SocketException {
      throw FetchDataException('No Internet connection', uri.toString());
    } on TimeoutException {
      throw ApiNotRespondingException(
          'API not responded in time', uri.toString());
    } on DioException catch (error) {
      throw handleError(error);
    }
  }

  //OTHER
  dynamic _processResponse(response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        return response.data;
      case 400:
        throw BadRequestException(
            utf8.decode(response.bodyBytes), response.request!.url.toString());
      case 401:
      case 403:
      case 404:
        /*PreferenceUtils.clearAllPreferences();
        PreferenceUtils.setSystemCountryCode(
            WidgetsBinding.instance.platformDispatcher.locale.countryCode!);
        PreferenceUtils.setSystemLangCode(
            WidgetsBinding.instance.platformDispatcher.locale.languageCode);
        PreferenceUtils.setIsLogin('false');*/

        logoutAPICall(PreferenceUtils.getDeviceId());
        throw UnAuthorizedException(
            utf8.decode(response.bodyBytes), response.request!.url.toString());
      case 500:
      default:
        throw FetchDataException(
            'Error occured with code : ${response.statusCode}',
            response.request!.url.toString());
    }
  }

  dynamic handleError(DioException error) {
    if (error.response != null) {
      switch (error.response!.statusCode) {
        case 400:
          throw BadRequestException(error.response!.data.toString(),
              error.requestOptions.uri.toString());
        case 401:
        case 403:
        case 404:
          /*PreferenceUtils.clearAllPreferences();
          PreferenceUtils.setSystemCountryCode(
              WidgetsBinding.instance.platformDispatcher.locale.countryCode!);
          PreferenceUtils.setSystemLangCode(
              WidgetsBinding.instance.platformDispatcher.locale.languageCode);
          PreferenceUtils.setIsLogin('false');*/

          logoutAPICall(PreferenceUtils.getDeviceId());
          throw UnAuthorizedException(error.response!.data.toString(),
              error.requestOptions.uri.toString());
        case 500:
        default:
          throw FetchDataException(
              'Error occurred with code : ${error.response!.statusCode}',
              error.requestOptions.uri.toString());
      }
    } else {
      throw FetchDataException('Error occurred with message : ${error.message}',
          error.requestOptions.uri.toString());
    }
  }

  void logoutAPICall(String deviceId) async {
    Map<String, dynamic> param = {
      'DeviceId': deviceId,
    };

    //TODO : Without Then Check
    /*var response = await DioClient()..post(logoutUrl,param);
    // If the response status code is 200
    if (response.statusCode == 200) {
    } else {

    }*/

    //TODO : Then Check
    DioClient().post(logoutUrl, param).then((value) async {
      if (value['StatusCode'] == 200 && value['Status'] == 'OK') {
        //snackBarSuccessMsg(context, value['Message']);
        PreferenceUtils.clearAllPreferences();
        PreferenceUtils.setSystemCountryCode(
            WidgetsBinding.instance.platformDispatcher.locale.countryCode!);
        PreferenceUtils.setSystemLangCode(
            WidgetsBinding.instance.platformDispatcher.locale.languageCode);
        PreferenceUtils.setIsLogin('false');

        await DatabaseHelperNew.instance
            .deleteTable(DatabaseHelperNew.multipleUserTable);

        //await DatabaseHelperNew.closeDatabase();

        Get.offAll(const LoginPage());
      } else {
        //snackBarErrorMsg(context,
        //    value != null ? value['Message'] : 'Invalid response from server');
      }
    }).catchError((error) {
      if (kDebugMode) {
        print(error);
      }
    });
  }

  Future<dynamic> postDash(String baseUrl, dynamic payloadObj) async {
    var uri = Uri.parse(baseUrl);
    var payload = json.encode(payloadObj);
    try {
      var response = await Dio()
          .post(baseUrl,
          options: Options(
            headers: {
              'Content-Type': 'application/json',
              'Authorization': PreferenceUtils.getAuthToken()
            },
          ),
          data: payload)
          .timeout(const Duration(seconds: timeOutDuration));
      return _processResponse1(response);
    } on SocketException {
      throw FetchDataException('No Internet connection', uri.toString());
    } on TimeoutException {
      throw ApiNotRespondingException(
          'API not responded in time', uri.toString());
    } on DioException catch (error) {
      throw handleError1(error);
    }
  }

  dynamic _processResponse1(response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        return response.data;
      case 400:
        throw BadRequestException(
            utf8.decode(response.bodyBytes), response.request!.url.toString());
      case 401:
      case 403:
      case 404:
      /*PreferenceUtils.clearAllPreferences();
        PreferenceUtils.setSystemCountryCode(
            WidgetsBinding.instance.platformDispatcher.locale.countryCode!);
        PreferenceUtils.setSystemLangCode(
            WidgetsBinding.instance.platformDispatcher.locale.languageCode);
        PreferenceUtils.setIsLogin('false');*/

        logoutAPICall(PreferenceUtils.getDeviceId());
        throw UnAuthorizedException(
            utf8.decode(response.bodyBytes), response.request!.url.toString());
      case 500:
      default:
        throw FetchDataException(
            'Error occured with code : ${response.statusCode}',
            response.request!.url.toString());
    }
  }

  dynamic handleError1(DioException error) {
    if (error.response != null) {
      switch (error.response!.statusCode) {
        case 400:
          throw BadRequestException(error.response!.data.toString(),
              error.requestOptions.uri.toString());
        case 401:
        case 403:
        case 404:
          throw UnAuthorizedException(error.response!.data.toString(),
              error.requestOptions.uri.toString());
        case 500:
        default:
          throw FetchDataException(
              'Error occurred with code : ${error.response!.statusCode}',
              error.requestOptions.uri.toString());
      }
    } else {
      throw FetchDataException('Error occurred with message : ${error.message}',
          error.requestOptions.uri.toString());
    }
  }
}

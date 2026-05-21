import 'dart:convert';
import 'dart:io';

import '../models/api_response.dart';

class HttpResponseHandler {
  static ApiResponse<T> handleResponse<T>(
    dynamic response, {
    T Function(dynamic json)? parser,
  }) {
    try {
      final int statusCode = response.statusCode;
      final Map<String, dynamic> json = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : {};

      switch (statusCode) {
        case 200:
          return ApiResponse<T>.fromJson(json, parser ?? (data) => data as T);

        case 400:
          return ApiResponse<T>(
            success: false,
            message: json['message'] ?? "Invalid request.",
          );

        case 401:
          // Get.offAll(() => LoginScreen());
          return ApiResponse<T>(
            success: false,
            message: "Session expired. Please login again.",
          );

        case 404:
          return ApiResponse<T>(success: false, message: "Service not found.");

        case 500:
          return ApiResponse<T>(
            success: false,
            message: "Server error, Please contact to system admin",
          );

        default:
          return ApiResponse<T>(
            success: false,
            message: "Unexpected error occurred.",
          );
      }
    } on SocketException {
      return ApiResponse<T>(success: false, message: "No internet connection.");
    } on FormatException {
      return ApiResponse<T>(
        success: false,
        message: "Invalid server response.",
      );
    } catch (_) {
      return ApiResponse<T>(success: false, message: "Something went wrong.");
    }
  }
}

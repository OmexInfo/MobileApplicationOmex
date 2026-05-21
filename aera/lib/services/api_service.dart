import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/chapter_model.dart';
import '../models/conference_event_model.dart';
import '../models/api_response.dart';
import '../models/engine_professional_model.dart';
import '../models/login_response_model.dart';
import '../models/most_recent_score_model.dart';
import '../models/student_profile_model.dart';
import '../models/student_score_model.dart';
import '../models/tip_testimonial_model.dart';
import '../models/topic_content_data.dart';
import '../models/topics_model.dart';
import 'api_headers.dart';
import 'http_response_handler.dart';

class ApiService {
  static const String _baseUrl = "http://1.22.229.42/aera_api/api/student";

  static Future<ApiResponse<LoginData>> login({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse("$_baseUrl/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );
    if (response.statusCode == 401) {
      return ApiResponse<LoginData>(
        success: false,
        message: "Invalid username or password.",
      );
    } else {
      return HttpResponseHandler.handleResponse<LoginData>(
        response,
        parser: (data) => LoginData.fromJson(data),
      );
    }
  }

  static Future<ApiResponse<void>> forgotPassword({
    required String email,
  }) async {
    final response = await http.post(
      Uri.parse("$_baseUrl/forgot-password"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email}),
    );

    return HttpResponseHandler.handleResponse<void>(
      response,
      parser: (_) => null,
    );
  }

  static Future<ApiResponse<List<EngineProfessional>>>
  getEngineProfessional() async {
    final headers = await ApiHeaders.authHeaders();

    final response = await http.get(
      Uri.parse("$_baseUrl/dashboard/engine-professional"),
      headers: headers,
    );

    return HttpResponseHandler.handleResponse<List<EngineProfessional>>(
      response,
      parser: (data) =>
          (data as List).map((e) => EngineProfessional.fromJson(e)).toList(),
    );
  }

  static Future<ApiResponse<List<ConferenceEvent>>>
  getConferencesEvents() async {
    final headers = await ApiHeaders.authHeaders();

    final response = await http.get(
      Uri.parse("$_baseUrl/dashboard/conferences-events"),
      headers: headers,
    );

    return HttpResponseHandler.handleResponse<List<ConferenceEvent>>(
      response,
      parser: (data) {
        return (data as List).map((e) => ConferenceEvent.fromJson(e)).toList();
      },
    );
  }

  static Future<ApiResponse<List<TipTestimonial>>> getTipsTestimonials() async {
    final headers = await ApiHeaders.authHeaders();

    final response = await http.get(
      Uri.parse("$_baseUrl/dashboard/tips-testimonials"),
      headers: headers,
    );

    return HttpResponseHandler.handleResponse<List<TipTestimonial>>(
      response,
      parser: (data) {
        return (data as List).map((e) => TipTestimonial.fromJson(e)).toList();
      },
    );
  }

  static Future<ApiResponse<List<MostRecentScoreModel>>>
  getMostRecentScores() async {
    final headers = await ApiHeaders.authHeaders();

    final response = await http.get(
      Uri.parse("$_baseUrl/most-recent-score"),
      headers: headers,
    );

    return HttpResponseHandler.handleResponse<List<MostRecentScoreModel>>(
      response,
      parser: (data) {
        return (data as List)
            .map((e) => MostRecentScoreModel.fromJson(e))
            .toList();
      },
    );
  }

  static Future<ApiResponse<List<StudentScoreModel>>> getStudentScores({
    required String termExamId,
  }) async {
    final headers = await ApiHeaders.authHeaders();

    final uri = Uri.parse(
      "$_baseUrl/scores",
    ).replace(queryParameters: {"termExamId": termExamId});

    final response = await http.get(uri, headers: headers);

    return HttpResponseHandler.handleResponse<List<StudentScoreModel>>(
      response,
      parser: (data) {
        return (data as List)
            .map((e) => StudentScoreModel.fromJson(e))
            .toList();
      },
    );
  }

  static Future<ApiResponse<List<ChapterModel>>> getChapters() async {
    final headers = await ApiHeaders.authHeaders();

    final response = await http.get(
      Uri.parse("$_baseUrl/chapters"),
      headers: headers,
    );

    return HttpResponseHandler.handleResponse<List<ChapterModel>>(
      response,
      parser: (data) {
        return (data as List).map((e) => ChapterModel.fromJson(e)).toList();
      },
    );
  }

  static Future<ApiResponse<List<TopicModel>>> getChapterTopics(
    int chapterId,
  ) async {
    final headers = await ApiHeaders.authHeaders();

    final response = await http.get(
      Uri.parse("$_baseUrl/chapters/$chapterId/topics"),
      headers: headers,
    );

    return HttpResponseHandler.handleResponse<List<TopicModel>>(
      response,
      parser: (data) {
        return (data as List).map((e) => TopicModel.fromJson(e)).toList();
      },
    );
  }

  static Future<ApiResponse<TopicContentData>> getTopicContent(
    String topicId,
  ) async {
    final headers = await ApiHeaders.authHeaders();

    final response = await http.get(
      Uri.parse("$_baseUrl/topics/$topicId/content"),
      headers: headers,
    );

    return HttpResponseHandler.handleResponse<TopicContentData>(
      response,
      parser: (data) => TopicContentData.fromJson(data),
    );
  }

  static Future<ApiResponse<StudentProfile>> getStudentProfile() async {
    final headers = await ApiHeaders.authHeaders();

    final response = await http.get(
      Uri.parse("$_baseUrl/profile"),
      headers: headers,
    );

    return HttpResponseHandler.handleResponse<StudentProfile>(
      response,
      parser: (data) => StudentProfile.fromJson(data),
    );
  }
}

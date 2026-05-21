import 'package:dio/dio.dart';
import 'package:prosis_pro/core/app_config.dart';
import 'package:prosis_pro/data/articles/articles_detail_models.dart';
import 'package:prosis_pro/data/articles/articles_file_models.dart';
import 'package:prosis_pro/data/articles/articles_models.dart';
import 'package:prosis_pro/data/network/api_client.dart';
import 'package:prosis_pro/data/network/api_envelope.dart';
import 'package:prosis_pro/data/network/api_exception.dart';

class ArticlesRepository {
  ArticlesRepository({ApiClient? apiClient}) : _apiClient = apiClient;

  final ApiClient? _apiClient;

  Future<List<ArticleItem>> fetchArticles() async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return const [];
    }
    final client = _apiClient;
    if (client == null) return const [];
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/articles/list.ashx',
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return const [];
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = ArticlesResponse.fromJson(root);
      return model.data?.items ?? const [];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<ArticleItem>> fetchLatestArticles() async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return const [];
    }
    final client = _apiClient;
    if (client == null) return const [];
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/articles/latest.ashx',
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return const [];
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = ArticlesResponse.fromJson(root);
      return model.data?.items ?? const [];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<ArticleDetailItem?> fetchArticleDetails(int articleId) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return null;
    }
    final client = _apiClient;
    if (client == null) return null;
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/articles/details.ashx',
        queryParameters: {'articleId': articleId},
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return null;
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = ArticlesDetailResponse.fromJson(root);
      final items = model.data?.items;
      if (items == null || items.isEmpty) return null;
      return items.first;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<ArticlesFileData?> fetchArticleFile(int articleId) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return null;
    }
    final client = _apiClient;
    if (client == null) return null;
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/articles/file.ashx',
        queryParameters: {'articleId': articleId},
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return null;
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = ArticlesFileResponse.fromJson(root);
      return model.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<ArticleItem>> searchArticles({
    String? categoryName,
    String? articleTitle,
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return const [];
    }
    final client = _apiClient;
    if (client == null) return const [];
    final trimmedCategory = categoryName?.trim() ?? '';
    final trimmedTitle = articleTitle?.trim() ?? '';
    try {
      final res = await client.dio.post<dynamic>(
        '/api/user/v1/articles/search.ashx',
        data: {
          'categoryName': trimmedCategory,
          'articleTitle': trimmedTitle,
        },
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return const [];
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = ArticlesResponse.fromJson(root);
      return model.data?.items ?? const [];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

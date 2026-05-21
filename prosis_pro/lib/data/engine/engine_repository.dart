import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:prosis_pro/core/app_config.dart';
import 'package:prosis_pro/data/engine/custom_engines_models.dart';
import 'package:prosis_pro/data/engine/engine_details_models.dart';
import 'package:prosis_pro/data/engine/engine_search_models.dart';
import 'package:prosis_pro/data/engine/favorites_models.dart';
import 'package:prosis_pro/data/engine/recently_viewed_models.dart';
import 'package:prosis_pro/data/network/api_client.dart';
import 'package:prosis_pro/data/network/api_envelope.dart';
import 'package:prosis_pro/data/network/api_exception.dart';

void _logEngineDiagramUrls(int engineId, EngineDetailsData? data) {
  final graphics = data?.graphics;
  if (graphics == null || graphics.isEmpty) {
    debugPrint(
      '[EngineDiagram] engine-details engineId=$engineId: no graphics in response',
    );
    return;
  }
  debugPrint(
    '[EngineDiagram] engine-details engineId=$engineId: ${graphics.length} diagram(s)',
  );
  for (var i = 0; i < graphics.length; i++) {
    final g = graphics[i];
    final raw = (g.image ?? '').trim();
    final resolved = raw.isEmpty
        ? '(empty)'
        : AppConfig.resolveEngineDiagramImageUrl(raw);
    debugPrint('[EngineDiagram]  #$i title="${g.title ?? g.category ?? ''}"');
    debugPrint('[EngineDiagram]  #$i raw="$raw"');
    debugPrint('[EngineDiagram]  #$i url=$resolved');
  }
}

class EngineRepository {
  EngineRepository({ApiClient? apiClient}) : _apiClient = apiClient;

  final ApiClient? _apiClient;

  Future<List<EngineSearchItem>> searchEngines({
    Map<String, dynamic>? basicSearch,
    List<Map<String, dynamic>>? criteria,
    String mode = 'basic',
    String castingNumber = '',
    String castingType = '',
    String castingCriteria = '',
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const [];
    }

    final client = _apiClient;
    if (client == null) return const [];

    final normalizedBasicSearch = _normalizeBasicSearch(basicSearch ?? {});
    final normalizedCriteria = _normalizeCriteria(criteria);
    final payload = {
      'mode': mode,
      'whereClause': '',
      'isPublish': true,
      'orderBy': '',
      'tableName': '',
      'columnNameOne': '',
      'columnNameTwo': '',
      'criteria': normalizedCriteria ?? [],
      'castingNumber': castingNumber,
      'castingType': castingType,
      'castingCriteria': castingCriteria,
      'combineWithBasicWhere': true,
      'basicWhereClause': '',
      'useStructuredBasic': true,
      'basicSearch': normalizedBasicSearch,
    };

    try {
      final response = await client.dio.post<dynamic>(
        '/api/user/v1/search/engines.ashx',
        data: payload,
      );
      print('Engine search payload: $payload');
      print('Engine search response: ${response.data}');
      final root = ApiEnvelope.decodeToMap(response.data);
      print('Engine search decoded: $root');

      if (root == null) return const [];
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = EngineSearchResponse.fromJson(root);
      return model.data?.items ?? const [];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<RecentlyViewedItem>> fetchRecentlyViewed() async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const [];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/engine-spec/recently-viewed.ashx',
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = RecentlyViewedResponse.fromJson(root);
      return model.data?.items ?? const [];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<FavoriteItem>> fetchFavorites() async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const [];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/engine-spec/favorites.ashx',
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = FavoritesResponse.fromJson(root);
      return model.data?.items ?? const [];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<EngineDetailsData?> fetchEngineDetails(int engineId) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return null;
    }

    final client = _apiClient;
    if (client == null) return null;

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/engine-details.ashx',
        queryParameters: {'engineId': engineId},
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return null;
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = EngineDetailsResponse.fromJson(root);
      final data = model.data;
      _logEngineDiagramUrls(engineId, data);
      return data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Uri?> fetchEnginePrintUrl(int engineId) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return null;
    }

    final client = _apiClient;
    if (client == null) return null;

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/engine-details/print.ashx',
        queryParameters: {'engineId': engineId},
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return null;
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final data = root['data'];
      if (data is! Map<String, dynamic>) return null;
      final printUrl = data['printUrl']?.toString();
      if (printUrl == null || printUrl.trim().isEmpty) return null;
      final resolved = Uri.tryParse(printUrl.trim());
      if (resolved != null && resolved.hasScheme) return resolved;
      final base = AppConfig.apiBaseUri;
      if (base == null) return resolved;
      return base.resolve(printUrl.trim());
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<CustomEngineItem>> fetchCustomEngines() async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const [];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/engine-spec/custom-engines.ashx',
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = CustomEnginesResponse.fromJson(root);
      return model.data?.items ?? const [];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Map<String, dynamic> _normalizeBasicSearch(Map<String, dynamic> basicSearch) {
    final normalized = <String, dynamic>{};
    for (final entry in basicSearch.entries) {
      final value = entry.value;
      if (value == null) continue;
      if (value is String && value.trim().isEmpty) continue;
      normalized[entry.key] = value is String ? value.trim() : value;
    }
    return normalized;
  }

  List<Map<String, dynamic>>? _normalizeCriteria(
    List<Map<String, dynamic>>? criteria,
  ) {
    if (criteria == null) return null;
    final filtered = <Map<String, dynamic>>[];
    for (final entry in criteria) {
      final normalized = <String, dynamic>{};
      for (final field in entry.entries) {
        final value = field.value;
        if (value == null) continue;
        if (value is String && value.trim().isEmpty) continue;
        normalized[field.key] = value is String ? value.trim() : value;
      }
      if (normalized.isNotEmpty) {
        filtered.add(normalized);
      }
    }
    return filtered.isEmpty ? null : filtered;
  }
}

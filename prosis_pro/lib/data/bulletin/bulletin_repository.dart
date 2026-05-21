import 'package:dio/dio.dart';
import 'package:prosis_pro/core/app_config.dart';
import 'package:prosis_pro/data/network/api_client.dart';
import 'package:prosis_pro/data/bulletin/bulletin_details_models.dart';
import 'package:prosis_pro/data/bulletin/bulletin_print_bulk_models.dart';
import 'package:prosis_pro/data/bulletin/bulletin_print_models.dart';
import 'package:prosis_pro/data/bulletin/bulletins_models.dart';
import 'package:prosis_pro/data/network/api_envelope.dart';
import 'package:prosis_pro/data/network/api_exception.dart';

class BulletinRepository {
  BulletinRepository({ApiClient? apiClient}) : _apiClient = apiClient;

  final ApiClient? _apiClient;

  static const List<Map<String, String>> _stubRows = [
    {'id': '1', 'issueDate': '05/16/2025', 'title': 'test 10', 'type': 'SB', 'revised': 'N', 'number': '3097'},
    {
      'id': '2',
      'issueDate': '07/30/2020',
      'title': 'CAMSHAFT REMOVAL AND INSTALLATION CAUTION FOR 2011-2021 JEEP 3.2 and 3.6L ENGINES',
      'type': 'SB',
      'revised': 'N',
      'number': '3090',
    },
    {
      'id': '3',
      'issueDate': '06/10/2020',
      'title': 'VALVE STEM SEAL IDENTIFICATION ON 2007-2015 LEXUS/TOYOTA 3.5L 2GRFE ENGINES',
      'type': 'TB',
      'revised': 'N',
      'number': '3089',
    },
  ];

  Future<List<Map<String, String>>> fetchBulletins({
    BulletinListFilter? filter,
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return List<Map<String, String>>.from(_stubRows);
    }
    final client = _apiClient;
    if (client == null) return [];
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/bulletins/list.ashx',
        queryParameters: filter?.toQueryParameters(),
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return [];
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = BulletinsResponse.fromJson(root);
      final items = model.data?.items ?? const <BulletinItem>[];
      return items
          .map(
            (item) => {
              'id': item.bulletinId?.toString() ?? '0',
              'issueDate': item.issuedDate ?? '',
              'title': item.title ?? '',
              'type': item.type ?? '',
              'revised': item.revised ?? '',
              'number': item.number?.toString() ?? '',
            },
          )
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<BulletinDetailsData?> fetchBulletinDetails(int bulletinId) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return null;
    }
    final client = _apiClient;
    if (client == null) return null;
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/bulletins/details.ashx',
        queryParameters: {'bulletinId': bulletinId},
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return null;
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = BulletinDetailsResponse.fromJson(root);
      return model.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Uri?> fetchBulletinPrintUrl(int bulletinId) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return null;
    }
    final client = _apiClient;
    if (client == null) return null;
    try {
      final res = await client.dio.post<dynamic>(
        '/api/user/v1/bulletins/print.ashx',
        data: {'bulletinId': bulletinId},
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return null;
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = BulletinPrintResponse.fromJson(root);
      final printUrl = model.data?.printUrl?.trim();
      if (printUrl == null || printUrl.isEmpty) return null;
      final parsed = Uri.tryParse(printUrl);
      if (parsed != null && parsed.hasScheme) return parsed;
      final base = AppConfig.apiBaseUri;
      if (base == null) return parsed;
      return base.resolve(printUrl);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Uri?> fetchBulletinPrintBulkUrl(List<int> bulletinIds) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return null;
    }
    final client = _apiClient;
    if (client == null) return null;
    if (bulletinIds.isEmpty) return null;
    try {
      final res = await client.dio.post<dynamic>(
        '/api/user/v1/bulletins/print-bulk.ashx',
        data: {'bulletinIds': bulletinIds},
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return null;
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = BulletinPrintBulkResponse.fromJson(root);
      final printUrl = model.data?.printUrl?.trim();
      if (printUrl == null || printUrl.isEmpty) return null;
      final parsed = Uri.tryParse(printUrl);
      if (parsed != null && parsed.hasScheme) return parsed;
      final base = AppConfig.apiBaseUri;
      if (base == null) return parsed;
      return base.resolve(printUrl);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

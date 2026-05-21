import 'package:dio/dio.dart';
import 'package:prosis_pro/core/app_config.dart';
import 'package:prosis_pro/data/dashboard/make_model.dart';
import 'package:prosis_pro/data/dashboard/model_model.dart';
import 'package:prosis_pro/data/dashboard/year_model.dart';
import 'package:prosis_pro/data/dashboard/vin_model.dart';
import 'package:prosis_pro/data/dashboard/liter_model.dart';
import 'package:prosis_pro/data/dashboard/engine_code_model.dart';
import 'package:prosis_pro/data/dashboard/cyl_model.dart';
import 'package:prosis_pro/data/dashboard/fuel_model.dart';
import 'package:prosis_pro/data/dashboard/cid_model.dart';
import 'package:prosis_pro/data/dashboard/sections_model.dart';
import 'package:prosis_pro/data/dashboard/description_model.dart';
import 'package:prosis_pro/data/dashboard/casting_criteria_model.dart';
import 'package:prosis_pro/data/dashboard/casting_type_model.dart';
import 'package:prosis_pro/data/network/api_client.dart';
import 'package:prosis_pro/data/network/api_envelope.dart';
import 'package:prosis_pro/data/network/api_exception.dart';

/// Supplies dashboard filter dropdown options until real API endpoints exist.
class DashboardRepository {
  DashboardRepository({ApiClient? apiClient}) : _apiClient = apiClient;

  final ApiClient? _apiClient;

  /// Returns list for dropdowns; shows loading/empty/error handling at UI layer.
  Future<List<String>> fetchSelectOptions() async {
    if (!AppConfig.hasBackend || !AppConfig.integrateDashboardBulletinApi) {
      await Future<void>.delayed(const Duration(milliseconds: 450));
      return const ['Option 1', 'Option 2', 'Option 3'];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final res = await client.dio.get<dynamic>('/meta/select-options');
      final data = res.data;
      if (data is List) {
        return data.map((e) => e.toString()).toList();
      }
      if (data is Map && data['items'] is List) {
        return (data['items'] as List).map((e) => e.toString()).toList();
      }
      return const [];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// ProsisPro: `GET /api/user/v1/search/options/make.ashx?vehicleType=ALL`.
  Future<List<String>> fetchMakeOptions({String vehicleType = 'ALL'}) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const ['—'];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/search/options/make.ashx',
        queryParameters: {'vehicleType': vehicleType},
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      final model = MakeModel.fromJson(root);
      final items = model.data?.items ?? const [];
      final names = items
          .map((item) => item.make?.trim())
          .where((name) => name != null && name.isNotEmpty)
          .map((name) => name!)
          .toSet()
          .toList()
        ..sort();
      return names.isNotEmpty ? names : const ['—'];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// ProsisPro: `GET /api/user/v1/search/options/model.ashx`.
  Future<List<String>> fetchModelOptions({
    required String make,
    String vehicleType = 'ALL',
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const ['—'];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/search/options/model.ashx',
        queryParameters: {'vehicleType': vehicleType, 'make': make},
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      final model = ModelModel.fromJson(root);
      final items = model.data?.items ?? const [];
      final names = items
          .map((item) => item.model?.trim())
          .where((name) => name != null && name.isNotEmpty)
          .map((name) => name!)
          .toSet()
          .toList()
        ..sort();
      return names.isNotEmpty ? names : const ['—'];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// ProsisPro: `GET /api/user/v1/search/options/year.ashx`.
  Future<List<String>> fetchYearOptions({
    required String make,
    String vehicleType = 'ALL',
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const ['—'];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/search/options/year.ashx',
        queryParameters: {'vehicleType': vehicleType, 'make': make},
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      final model = YearModel.fromJson(root);
      final items = model.data?.items ?? const [];
      final years = items.map((year) => year.toString()).toSet().toList()
        ..sort((a, b) => b.compareTo(a));
      return years.isNotEmpty ? years : const ['—'];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// ProsisPro: `GET /api/user/v1/search/options/vin.ashx`.
  Future<List<String>> fetchVinOptions({
    required String make,
    String vehicleType = 'ALL',
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const ['—'];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/search/options/vin.ashx',
        queryParameters: {'vehicleType': vehicleType, 'make': make},
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      final model = VinModel.fromJson(root);
      final items = model.data?.items ?? const [];
      final values = items
          .map((item) => item.vinCode?.trim())
          .where((value) => value != null && value.isNotEmpty)
          .map((value) => value!)
          .toSet()
          .toList()
        ..sort();
      return values.isNotEmpty ? values : const ['—'];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// ProsisPro: `GET /api/user/v1/search/options/liter.ashx`.
  Future<List<String>> fetchLiterOptions({
    required String make,
    String vehicleType = 'ALL',
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const ['—'];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/search/options/liter.ashx',
        queryParameters: {'vehicleType': vehicleType, 'make': make},
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      final model = LiterModel.fromJson(root);
      final items = model.data?.items ?? const [];
      final values = items
          .map((item) => item.liter)
          .whereType<double>()
          .map((value) => value.toString())
          .toSet()
          .toList()
        ..sort();
      return values.isNotEmpty ? values : const ['—'];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// ProsisPro: `GET /api/user/v1/search/options/enginecode.ashx`.
  Future<List<String>> fetchEngineCodeOptions({
    required String make,
    String vehicleType = 'ALL',
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const ['—'];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/search/options/enginecode.ashx',
        queryParameters: {'vehicleType': vehicleType, 'make': make},
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      final model = EngineCodeModel.fromJson(root);
      final items = model.data?.items ?? const [];
      final values = items
          .map((item) => item.engineModelNumber?.trim())
          .where((value) => value != null && value.isNotEmpty)
          .map((value) => value!)
          .toSet()
          .toList()
        ..sort();
      return values.isNotEmpty ? values : const ['—'];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// ProsisPro: `GET /api/user/v1/search/options/cyl.ashx`.
  Future<List<String>> fetchCylOptions({
    required String make,
    String vehicleType = 'ALL',
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const ['—'];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/search/options/cyl.ashx',
        queryParameters: {'vehicleType': vehicleType, 'make': make},
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      final model = CylModel.fromJson(root);
      final items = model.data?.items ?? const [];
      final values = items
          .map((item) => item.cylinder?.trim())
          .where((value) => value != null && value.isNotEmpty)
          .map((value) => value!)
          .toSet()
          .toList()
        ..sort();
      return values.isNotEmpty ? values : const ['—'];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// ProsisPro: `GET /api/user/v1/search/options/fuel.ashx`.
  Future<List<String>> fetchFuelOptions({
    required String make,
    String vehicleType = 'ALL',
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const ['—'];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/search/options/fuel.ashx',
        queryParameters: {'vehicleType': vehicleType, 'make': make},
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      final model = FuelModel.fromJson(root);
      final items = model.data?.items ?? const [];
      final values = items
          .map((item) => item.fueltype?.trim())
          .where((value) => value != null && value.isNotEmpty)
          .map((value) => value!)
          .toSet()
          .toList()
        ..sort();
      return values.isNotEmpty ? values : const ['—'];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// ProsisPro: `GET /api/user/v1/search/options/cid.ashx`.
  Future<List<String>> fetchCidOptions({
    required String make,
    String vehicleType = 'ALL',
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const ['—'];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/search/options/cid.ashx',
        queryParameters: {'vehicleType': vehicleType, 'make': make},
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      final model = CidModel.fromJson(root);
      final items = model.data?.items ?? const [];
      final values = items
          .map((item) => item.cid)
          .whereType<double>()
          .map((value) => value.toString())
          .toSet()
          .toList()
        ..sort();
      return values.isNotEmpty ? values : const ['—'];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// ProsisPro: `GET /api/user/v1/search/advanced/sections.ashx`.
  Future<List<String>> fetchAdvancedSections() async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const ['—'];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/search/advanced/sections.ashx',
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      final model = SectionsModel.fromJson(root);
      final items = model.data?.items ?? const [];
      final values = items
          .map((item) => item.tableDescription?.trim())
          .where((value) => value != null && value.isNotEmpty)
          .map((value) => value!)
          .toSet()
          .toList()
        ..sort();
      return values.isNotEmpty ? values : const ['—'];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// ProsisPro: `GET /api/user/v1/search/advanced/descriptions.ashx`.
  Future<List<String>> fetchAdvancedDescriptions({
    required String section,
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const ['—'];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/search/advanced/descriptions.ashx',
        queryParameters: {'section': section},
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      final model = DescriptionModel.fromJson(root);
      final items = model.data?.items ?? const [];
      final values = items
          .map((item) => item.advanceSearchName?.trim())
          .where((value) => value != null && value.isNotEmpty)
          .map((value) => value!)
          .toSet()
          .toList()
        ..sort();
      return values.isNotEmpty ? values : const ['—'];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// ProsisPro: `GET /api/user/v1/search/casting/criteria-options.ashx`.
  Future<List<CastingCriteriaItem>> fetchCastingCriteriaOptions() async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const [];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/search/casting/criteria-options.ashx',
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      final model = CastingCriteriaOptionsModel.fromJson(root);
      final items = model.data?.items ?? const [];
      return items
          .where(
            (item) =>
                (item.value?.trim().isNotEmpty ?? false) ||
                (item.label?.trim().isNotEmpty ?? false),
          )
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// ProsisPro: `GET /api/user/v1/search/casting/type-options.ashx`.
  Future<List<CastingTypeItem>> fetchCastingTypeOptions() async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return const [];
    }

    final client = _apiClient;
    if (client == null) return const [];

    try {
      final response = await client.dio.get<dynamic>(
        '/api/user/v1/search/casting/type-options.ashx',
      );
      final root = ApiEnvelope.decodeToMap(response.data);
      if (root == null) return const [];
      final model = CastingTypeOptionsModel.fromJson(root);
      final items = model.data?.items ?? const [];
      return items
          .where(
            (item) =>
                (item.value?.trim().isNotEmpty ?? false) ||
                (item.label?.trim().isNotEmpty ?? false),
          )
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

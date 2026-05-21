import 'package:dio/dio.dart';
import 'package:prosis_pro/core/app_config.dart';
import 'package:prosis_pro/data/network/api_client.dart';
import 'package:prosis_pro/data/network/api_envelope.dart';
import 'package:prosis_pro/data/network/api_exception.dart';
import 'package:prosis_pro/data/shop_tools/engine_calculator_models.dart';
import 'package:prosis_pro/data/shop_tools/engine_calculator_print_models.dart';
import 'package:prosis_pro/data/shop_tools/worksheet_download_models.dart';
import 'package:prosis_pro/data/shop_tools/worksheet_details_models.dart';
import 'package:prosis_pro/data/shop_tools/worksheets_models.dart';

class ShopToolsRepository {
  ShopToolsRepository({ApiClient? apiClient}) : _apiClient = apiClient;

  final ApiClient? _apiClient;

  Future<List<WorkSheetItem>> fetchWorkSheets() async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return const [];
    }
    final client = _apiClient;
    if (client == null) return const [];
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/shoptools/worksheets.ashx',
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return const [];
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = WorkSheetResponse.fromJson(root);
      return model.data?.items ?? const [];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<WorkSheetDetailsData?> fetchWorksheetDetails({
    required String worksheetType,
    required int worksheetId,
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return null;
    }
    final client = _apiClient;
    if (client == null) return null;
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/shoptools/worksheet-details.ashx',
        queryParameters: {
          'worksheetType': worksheetType,
          'worksheetId': worksheetId,
        },
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return null;
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = WorkSheetDetailsResponse.fromJson(root);
      return model.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<WorksheetDownloadItem>> fetchDownloadWorksheets() async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return const [];
    }
    final client = _apiClient;
    if (client == null) return const [];
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/shoptools/download-worksheets.ashx',
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return const [];
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = WorksheetDownloadResponse.fromJson(root);
      return model.data?.items ?? const [];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<EngineCalculatorData?> calculateEngine({
    required double bore,
    required double stroke,
    required double cylinders,
    required double chamberCc,
    required double pistonDomeCc,
    required double gasketBore,
    required double gasketThickness,
    required double pistonTop,
    required double ringDepth,
    required double deckHeight,
    required double mill,
    required double rpm,
    String title = 'Engine Calculator',
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return null;
    }
    final client = _apiClient;
    if (client == null) return null;
    try {
      final payload = {
        'bore': bore,
        'stroke': stroke,
        'cylinders': cylinders,
        'chamberCc': chamberCc,
        'pistonDomeCc': pistonDomeCc,
        'gasketBore': gasketBore,
        'gasketThickness': gasketThickness,
        'pistonTop': pistonTop,
        'ringDepth': ringDepth,
        'deckHeight': deckHeight,
        'mill': mill,
        'rpm': rpm,
        'title': title,
      };

      dynamic responseData;
      try {
        final res = await client.dio.post<dynamic>(
          '/api/user/v1/shoptools/engine-calculator/calculate.ashx',
          data: payload,
        );
        responseData = res.data;
      } on DioException catch (e) {
        final code = e.response?.statusCode;
        if (code != 415 && code != 500) {
          rethrow;
        }
      }

      responseData ??= await _postEngineCalculatorForm(client, payload);
      responseData ??= await _getEngineCalculator(client, payload);

      final root = ApiEnvelope.decodeToMap(responseData);
      if (root == null) return null;
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = EngineCalculatorResponse.fromJson(root);
      return model.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<dynamic> _postEngineCalculatorForm(ApiClient client, Map<String, dynamic> payload) async {
    try {
      final res = await client.dio.post<dynamic>(
        '/api/user/v1/shoptools/engine-calculator/calculate.ashx',
        data: payload.map((key, value) => MapEntry(key, value.toString())),
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      return res.data;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 415 || code == 500) return null;
      rethrow;
    }
  }

  Future<dynamic> _getEngineCalculator(ApiClient client, Map<String, dynamic> payload) async {
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/shoptools/engine-calculator/calculate.ashx',
        queryParameters: payload.map((key, value) => MapEntry(key, value.toString())),
      );
      return res.data;
    } on DioException {
      return null;
    }
  }

  Future<EngineCalculatorPrintData?> fetchEngineCalculatorPrint({
    required Map<String, dynamic> payload,
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return null;
    }
    final client = _apiClient;
    if (client == null) return null;
    dynamic responseData;
    final stringPayload = payload.map((key, value) => MapEntry(key, value.toString()));
    try {
      final res = await client.dio.post<dynamic>(
        '/api/user/v1/shoptools/engine-calculator/print.ashx',
        data: payload,
      );
      responseData = res.data;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code != 415 && code != 500) {
        throw ApiException.fromDio(e);
      }
    }

    if (responseData == null) {
      try {
        final res = await client.dio.post<dynamic>(
          '/api/user/v1/shoptools/engine-calculator/print.ashx',
          data: stringPayload,
          options: Options(contentType: Headers.formUrlEncodedContentType),
        );
        responseData = res.data;
      } on DioException catch (e) {
        final code = e.response?.statusCode;
        if (code != 415 && code != 500) {
          throw ApiException.fromDio(e);
        }
      }
    }

    if (responseData == null) {
      try {
        final res = await client.dio.get<dynamic>(
          '/api/user/v1/shoptools/engine-calculator/print.ashx',
          queryParameters: stringPayload,
        );
        responseData = res.data;
      } on DioException catch (e) {
        throw ApiException.fromDio(e);
      }
    }

    final root = ApiEnvelope.decodeToMap(responseData);
    if (root == null) return null;
    if (!ApiEnvelope.isSuccess(root)) {
      throw ApiException(ApiEnvelope.failureMessage(root));
    }
    final model = EngineCalculatorPrintResponse.fromJson(root);
    return model.data;
  }
}

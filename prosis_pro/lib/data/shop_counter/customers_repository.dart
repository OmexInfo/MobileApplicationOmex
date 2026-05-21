import 'package:dio/dio.dart';
import 'package:prosis_pro/core/app_config.dart';
import 'package:prosis_pro/data/network/api_client.dart';
import 'package:prosis_pro/data/network/api_envelope.dart';
import 'package:prosis_pro/data/network/api_exception.dart';
import 'package:prosis_pro/data/shop_counter/customers_details_models.dart';
import 'package:prosis_pro/data/shop_counter/customers_models.dart';
import 'package:prosis_pro/data/shop_counter/estimate_models.dart';
import 'package:prosis_pro/data/shop_counter/orders_models.dart';
import 'package:prosis_pro/data/shop_counter/print_models.dart';

class CustomersRepository {
  CustomersRepository({ApiClient? apiClient}) : _apiClient = apiClient;

  final ApiClient? _apiClient;

  Future<List<CustomerItem>> fetchCustomers() async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return const [];
    }
    final client = _apiClient;
    if (client == null) return const [];
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/shopcounter/customers.ashx',
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return const [];
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = CustomersResponse.fromJson(root);
      return model.data?.items ?? const [];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<CustomerDetailsItem?> fetchCustomerDetails(String customerId) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return null;
    }
    final client = _apiClient;
    if (client == null) return null;
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/shopcounter/customer-details.ashx',
        queryParameters: {'customerId': customerId},
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return null;
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = CustomersDetailsResponse.fromJson(root);
      final items = model.data?.items;
      if (items == null || items.isEmpty) return null;
      return items.first;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<OrderItem>> fetchOrders() async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return const [];
    }
    final client = _apiClient;
    if (client == null) return const [];
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/shopcounter/estimate-work-order-invoice-list.ashx',
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return const [];
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = OrdersResponse.fromJson(root);
      return model.data?.items ?? const [];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<OrderItem>> fetchCustomerDocuments(String customerId) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return const [];
    }
    final client = _apiClient;
    if (client == null) return const [];
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/shopcounter/documents.ashx',
        queryParameters: {'customerId': customerId},
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return const [];
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = OrdersResponse.fromJson(root);
      return model.data?.items ?? const [];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<EstimateItem?> fetchEstimate(String estimateId) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return null;
    }
    final client = _apiClient;
    if (client == null) return null;
    try {
      final res = await client.dio.get<dynamic>(
        '/api/user/v1/shopcounter/estimate.ashx',
        queryParameters: {'estimateId': estimateId},
      );
      final root = ApiEnvelope.decodeToMap(res.data);
      if (root == null) return null;
      if (!ApiEnvelope.isSuccess(root)) {
        throw ApiException(ApiEnvelope.failureMessage(root));
      }
      final model = EstimateResponse.fromJson(root);
      final items = model.data?.items;
      if (items == null || items.isEmpty) return null;
      return items.first;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Uri?> fetchShopCounterPrintUrl({
    required int customerId,
    required int estimateId,
    required String documentType,
  }) async {
    if (!AppConfig.hasBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return null;
    }
    final client = _apiClient;
    if (client == null) return null;
    try {
      Uri? resolved;
      final payload = {
        'customerId': customerId,
        'estimateId': estimateId,
        'documentType': documentType,
      };
      final res = await client.dio.post<dynamic>(
        '/api/user/v1/shopcounter/print.ashx',
        data: payload,
      );
      resolved = _resolvePrintUrlFromResponse(res.data);
      if (resolved != null) return resolved;

      final fallback = await client.dio.get<dynamic>(
        '/api/user/v1/shopcounter/print.ashx',
        queryParameters: payload,
      );
      resolved = _resolvePrintUrlFromResponse(fallback.data);
      return resolved;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Uri? _resolvePrintUrlFromResponse(dynamic data) {
    final root = ApiEnvelope.decodeToMap(data);
    if (root == null) return null;
    if (!ApiEnvelope.isSuccess(root)) {
      throw ApiException(ApiEnvelope.failureMessage(root));
    }
    final model = ShopCounterPrintResponse.fromJson(root);
    final url = model.data?.printUrl;
    if (url == null || url.trim().isEmpty) return null;
    final trimmed = url.trim();
    final parsed = Uri.tryParse(trimmed);
    if (parsed == null) return null;
    if (parsed.hasScheme) return parsed;
    final base = AppConfig.apiBaseUri;
    if (base == null) return parsed;
    return base.resolve(trimmed);
  }
}

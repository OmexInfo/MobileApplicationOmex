import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:suri_agro_fresh/model/category_item_model.dart';
import 'package:suri_agro_fresh/model/common_object_response.dart';
import 'package:suri_agro_fresh/model/common_response.dart';
import 'package:suri_agro_fresh/model/existing_invoice.dart';
import 'package:suri_agro_fresh/model/login_request.dart';
import 'package:suri_agro_fresh/model/login_response.dart';
import 'package:suri_agro_fresh/model/sale_man_response.dart';
import 'package:suri_agro_fresh/model/tds_response.dart';
import 'package:suri_agro_fresh/model/vehicle_response.dart';
import 'package:suri_agro_fresh/utils/preference_utils.dart';
import 'package:suri_agro_fresh/utils/utils.dart';

import '../model/TaxResponse.dart';
import '../model/invoice_response.dart';
import '../model/outward_item.dart';
import '../model/party_response_model.dart';
import '../model/sale_point_response.dart';
import '../model/sales_invoice_model.dart';
import '../model/sundry_response.dart';
import '../model/unit_list_response.dart';

class ApiService {
  static const Duration timeoutDuration = Duration(seconds: 30);

  //Live
  static const String _baseUrlLive = 'http://salesapi.suriagrofresh.com/api/';
  //Stage
  static const String _baseUrlStage = 'http://198.251.74.218/SuriSalesAPI/api/';
  //Local
  static const String _baseUrlLocal = 'http://192.168.0.30/SuriFresh_Sales_API/api';

  static const String _baseUrl = _baseUrlLive;

  static const String _version = 'v1';
  static String get baseUrl => '$_baseUrl/$_version';

  static Map<String, String> get _headers {
    final headers = {'Content-Type': 'application/json', 'Accept': 'application/json'};
    headers['Authorization'] = 'Bearer ${PreferenceUtils.getAuthToken()}';
    return headers;
  }

  static Future<dynamic> _getRequest(String endpoint) async {
    try {
      final url = Uri.parse('$baseUrl/$endpoint');
      final response = await http.get(url, headers: _headers).timeout(timeoutDuration);
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }

  static Future<dynamic> _postRequest(String endpoint, Map<String, dynamic> data) async {
    try {
      final url = Uri.parse('$baseUrl/$endpoint');
      final response = await http.post(url, headers: _headers, body: json.encode(data)).timeout(timeoutDuration);
      print(response);
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }

  static dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return {'success': true};
      }
      return json.decode(response.body);
    } else {
      String errorMessage = response.body;
      try {
        final errorData = json.decode(response.body);
        errorMessage = errorData['message'] ?? errorData['error'] ?? errorMessage;
      } catch (e) {
        errorMessage = 'Failed to parse server response as JSON. Status code: ${response.statusCode}';
      }
      throw ApiException(errorMessage, statusCode: response.statusCode);
    }
  }

  static String _buildQueryString(Map<String, dynamic> params) {
    final cleanParams = <String, dynamic>{};
    params.forEach((key, value) {
      if (value != null && value.toString().isNotEmpty) {
        cleanParams[key] = value;
      }
    });
    return cleanParams.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value.toString())}').join('&');
  }

  static Future<CommonObjectResponse?> getLogin(LoginRequest loginRequest) async {
    try {
      print(loginRequest.toJson());
      final data = await _postRequest('authentication', loginRequest.toJson());
      return CommonObjectResponse<LoginData>.fromJson(data, (item) => LoginData.fromJson(item));
    } catch (e) {
      return null;
    }
  }

  static Future<CommonResponse<CategoryItem>> getCategories(Map<String, dynamic> hashData) async {
    try {
      final queryParams = _buildQueryString(hashData);
      final endpoint = queryParams.isNotEmpty ? 'getitemtypedata?$queryParams' : 'getitemtypedata';
      final data = await _getRequest(endpoint);
      print(data);
      return CommonResponse<CategoryItem>.fromJson(data, (item) => CategoryItem.fromJson(item));
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to fetch category item: $e');
    }
  }

  static Future<CommonResponse?> getUnitName() async {
    try {
      final data = await _getRequest('getallunit');
      return CommonResponse<UnitData>.fromJson(data, (item) => UnitData.fromJson(item));
    } catch (e) {
      print("Error in çç: $e");
      return null;
    }
  }

  static Future<CommonResponse?> getUnitName2(Map<String, dynamic> hashData) async {
    try {
      final queryParams = _buildQueryString(hashData);
      final endpoint = queryParams.isNotEmpty ? 'getallunit?$queryParams' : 'getallunit';

      final data = await _getRequest(endpoint);
      print(endpoint);
      print(data);
      return CommonResponse<UnitData>.fromJson(data, (item) => UnitData.fromJson(item));
    } catch (e) {
      return null;
    }
  }

  static Future<CommonResponse<ExistingInvoice>> getSaleInvoiceNo(Map<String, dynamic> hashData) async {
    try {
      final queryParams = _buildQueryString(hashData);
      final endpoint = queryParams.isNotEmpty ? 'getsaleinvoiceno?$queryParams' : 'getsaleinvoiceno';
      final data = await _getRequest(endpoint);
      return CommonResponse<ExistingInvoice>.fromJson(data, (item) => ExistingInvoice.fromJson(item));
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to fetch order history: $e');
    }
  }

  static Future<List<Party>> getBillToList(Map<String, dynamic> hashData) async {
    try {
      final queryParams = _buildQueryString(hashData);
      final endpoint = queryParams.isNotEmpty ? 'getbillingto?$queryParams' : 'getbillingto';
      final data = await _getRequest(endpoint);
      return (data['data'] as List).map((item) => Party.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<CommonResponse<InvoiceResponse>?> getOrderInvoiceList(Map<String, dynamic> hashData) async {
    try {
      final queryParams = _buildQueryString(hashData);
      final endpoint = queryParams.isNotEmpty ? 'getinvoicehistory?$queryParams' : 'getinvoicehistory';
      final data = await _getRequest(endpoint);
      var response = CommonResponse<InvoiceResponse>.fromJson(data, (item) => InvoiceResponse.fromJson(item));
      // printInfo("Get Order Invoice List", response);
      // printInfo("Get Order Invoice List", response.data);
      log("Get Order Invoice List ${response}");
      return response;
    } catch (e) {
      printInfo("Get Order Invoice List", e);
      return null;
    }
  }

  static Future<List<Vehicle>> getVehicleList(Map<String, dynamic> hashData) async {
    try {
      final queryParams = _buildQueryString(hashData);
      final endpoint = queryParams.isNotEmpty ? 'getvehicleinfo?$queryParams' : 'getvehicleinfo';
      final data = await _getRequest(endpoint);
      return (data['data'] as List).map((item) => Vehicle.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<List<SundryItem>> getSundryList() async {
    try {
      final endpoint = 'getsundrytype';
      final data = await _getRequest(endpoint);
      return (data['data'] as List).map((item) => SundryItem.fromJson(item)).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  static Future<List<TaxItem>> getTaxList() async {
    try {
      final endpoint = 'gettax';
      final data = await _getRequest(endpoint);
      return (data['data'] as List).map((item) => TaxItem.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<List<TdsItem>> getTdsList() async {
    try {
      final endpoint = 'gettds';
      final data = await _getRequest(endpoint);
      return (data['data'] as List).map((item) => TdsItem.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<List<SalesMan>> getSalesManList(Map<String, dynamic> hashData) async {
    try {
      final queryParams = _buildQueryString(hashData);
      final endpoint = queryParams.isNotEmpty ? 'getsalesman?$queryParams' : 'getsalesman';
      final data = await _getRequest(endpoint);
      return (data['data'] as List).map((item) => SalesMan.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<List<Party>> getDeliveredToList(Map<String, dynamic> hashData) async {
    try {
      final queryParams = _buildQueryString(hashData);
      final endpoint = queryParams.isNotEmpty ? 'getdeliveredto?$queryParams' : 'getdeliveredto';
      final data = await _getRequest(endpoint);
      return (data['data'] as List).map((item) => Party.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<List<SalePoint>> getSalesPointList(Map<String, dynamic> hashData) async {
    try {
      final queryParams = _buildQueryString(hashData);
      final endpoint = queryParams.isNotEmpty ? 'getsalepoint?$queryParams' : 'getsalepoint';
      final data = await _getRequest(endpoint);
      return (data['data'] as List).map((item) => SalePoint.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<List<OutwardItem>> getOutwardItems(Map<String, dynamic> searchParams) async {
    try {
      final queryParams = _buildQueryString(searchParams);
      final endpoint = queryParams.isNotEmpty ? 'outward-items?$queryParams' : 'outward-items';
      final data = await _getRequest(endpoint);
      return (data['data'] as List).map((item) => OutwardItem.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<CommonObjectResponse?> saveSalesInvoice(SalesInvoiceRequest invoice) async {
    try {
      print(invoice.toJson());
      final data = await _postRequest('saveorderdetails', invoice.toJson());
      print(data);
      return CommonObjectResponse<LoginData>.fromJson(data, (item) => LoginData.fromJson(item));
    } catch (e) {
      rethrow;
    }
  }

  static Future<CommonObjectResponse?> updateOrderDetails(Map<String, dynamic> invoice) async {
    try {
      log(invoice.toString());

      final data = await _postRequest('updateorderdetails', invoice);
      print(data);
      return CommonObjectResponse<LoginData>.fromJson(data, (item) => LoginData.fromJson(item));
    } catch (e) {
      rethrow;
    }
  }

  static Future<CommonObjectResponse?> deleteSundrtExpenses(Map<String, dynamic> request) async {
    try {
      final data = await _postRequest('deletesundryexpenses', request);
      print(data);
      return CommonObjectResponse<LoginData>.fromJson(data, (item) => LoginData.fromJson(item));
    } catch (e) {
      rethrow;
    }
  }

  static Future<CommonObjectResponse?> deleteSaleInvoice(int invoiceId, String remark) async {
    try {
      print({'costingInvoiceId': invoiceId, 'userId': PreferenceUtils.getLoginUserId(), 'deleteRemarks': remark});
      final data = await _postRequest('deletesaleinvoice', {
        'costingInvoiceId': invoiceId,
        'userId': PreferenceUtils.getLoginUserId(),
        'deleteRemarks': remark,
      });

      return CommonObjectResponse<LoginData>.fromJson(data, (item) => LoginData.fromJson(item));
    } catch (e) {
      rethrow;
    }
  }

  static Future<bool> logout() async {
    try {
      await _postRequest('auth/logout', {});
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getProducts(int itemTypeId, {int page = 1, String? search}) async {
    try {
      final queryParams = <String, dynamic>{'unitId': PreferenceUtils.getUnitId()};
      queryParams['pageNumber'] = page;
      queryParams['itemTypeId'] = itemTypeId;
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      print(queryParams);
      final queryString = _buildQueryString(queryParams);
      final endpoint = queryString.isNotEmpty ? 'getstockwiseitemdeatils?$queryString' : 'getstockwiseitemdeatils';
      final data = await _getRequest(endpoint);
      print(data);
      return data;
    } catch (e) {
      return null;
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() {
    if (statusCode != null) {
      return 'ApiException ($statusCode): $message';
    }
    return 'ApiException: $message';
  }
}

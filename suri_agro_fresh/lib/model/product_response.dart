import 'product_item.dart';

class ProductResponse {
  final int statusCode;
  final int pageSize;
  final int currentPage;
  final int totalRecords;
  final int totalPages;
  final String status;
  final String message;
  final List<ProductItem> data;

  ProductResponse({
    required this.statusCode,
    required this.pageSize,
    required this.currentPage,
    required this.totalRecords,
    required this.totalPages,
    required this.status,
    required this.message,
    required this.data,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    return ProductResponse(
      statusCode: json['statusCode'] ?? 0,
      pageSize: json['pagesize'] ?? 0,
      currentPage: json['currentPage'] ?? 0,
      totalRecords: json['totalRecords'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      status: json['status'] ?? '',
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>? ?? [])
          .map((item) => ProductItem.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'statusCode': statusCode,
      'pagesize': pageSize,
      'currentPage': currentPage,
      'totalRecords': totalRecords,
      'totalPages': totalPages,
      'status': status,
      'message': message,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}

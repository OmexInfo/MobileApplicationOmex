class CommonObjectResponse<T> {
  final int statusCode;
  final int pagesize;
  final int currentPage;
  final int totalRecords;
  final int totalPages;
  final String status;
  final String message;
  final T? data;

  CommonObjectResponse({
    required this.statusCode,
    required this.pagesize,
    required this.currentPage,
    required this.totalPages,
    required this.totalRecords,
    required this.status,
    required this.message,
    required this.data,
  });

  factory CommonObjectResponse.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic>) fromJsonT) {
    return CommonObjectResponse<T>(
      statusCode: json['statusCode'] ?? 0,
      pagesize: json['pagesize'] ?? 0,
      currentPage: json['currentPage'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      totalRecords: json['totalRecords'] ?? 0,
      status: json['status'] ?? '',
      message: json['message'] ?? '',
      data: json['data'] != null ? fromJsonT(json['data']) : null,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'statusCode': statusCode,
      'pagesize': pagesize,
      'currentPage': currentPage,
      'totalPages': totalPages,
      'totalRecords': totalRecords,
      'status': status,
      'message': message,

    };
  }

}

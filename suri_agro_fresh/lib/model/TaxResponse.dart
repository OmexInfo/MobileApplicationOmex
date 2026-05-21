class TaxResponse {
  final int statusCode;
  final String status;
  final String message;
  final List<TaxItem> data;

  TaxResponse({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory TaxResponse.fromJson(Map<String, dynamic> json) {
    return TaxResponse(
      statusCode: json['statusCode'] ?? 0,
      status: json['status'] ?? '',
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => TaxItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'statusCode': statusCode,
      'status': status,
      'message': message,
      'data': data.map((e) => e.toJson()).toList(),
    };
  }
}

class TaxItem {
  final int taxId;
  final String tax;
  final String taxName;

  TaxItem({
    required this.taxId,
    required this.tax,
    required this.taxName,
  });

  factory TaxItem.fromJson(Map<String, dynamic> json) {
    return TaxItem(
      taxId: json['taxId'] ?? 0,
      tax: json['tax'] ?? '',
      taxName: json['taxName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taxId': taxId,
      'tax': tax,
      'taxName': taxName,
    };
  }
}

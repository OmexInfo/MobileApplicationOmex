class ShopCounterPrintResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final ShopCounterPrintData? data;

  ShopCounterPrintResponse({this.success, this.message, this.errorCode, this.data});

  factory ShopCounterPrintResponse.fromJson(Map<String, dynamic> json) {
    return ShopCounterPrintResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? ShopCounterPrintData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class ShopCounterPrintData {
  final int? customerId;
  final int? estimateId;
  final String? documentType;
  final String? printUrl;

  ShopCounterPrintData({this.customerId, this.estimateId, this.documentType, this.printUrl});

  factory ShopCounterPrintData.fromJson(Map<String, dynamic> json) {
    return ShopCounterPrintData(
      customerId: (json['customerId'] as num?)?.toInt(),
      estimateId: (json['estimateId'] as num?)?.toInt(),
      documentType: json['documentType'] as String?,
      printUrl: json['printUrl'] as String?,
    );
  }
}

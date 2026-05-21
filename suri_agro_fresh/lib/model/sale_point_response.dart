class SalePointResponse {
  final int statusCode;
  final String status;
  final String message;
  final List<SalePoint> data;

  SalePointResponse({required this.statusCode, required this.status, required this.message, required this.data});

  factory SalePointResponse.fromJson(Map<String, dynamic> json) {
    return SalePointResponse(
      statusCode: json['statusCode'],
      status: json['status'],
      message: json['message'],
      data: (json['data'] as List<dynamic>).map((e) => SalePoint.fromJson(e)).toList(),
    );
  }
}

class SalePoint {
  final int salePointId;
  final String salePointName;

  SalePoint({required this.salePointId, required this.salePointName});

  factory SalePoint.fromJson(Map<String, dynamic> json) {
    return SalePoint(salePointId: json['salePointId'], salePointName: json['salePointName']);
  }
}

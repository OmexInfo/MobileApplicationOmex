class SaleManResponse {
  final int statusCode;
  final String status;
  final String message;
  final List<SalesMan> data;

  SaleManResponse({required this.statusCode, required this.status, required this.message, required this.data});

  factory SaleManResponse.fromJson(Map<String, dynamic> json) {
    return SaleManResponse(
      statusCode: json['statusCode'],
      status: json['status'],
      message: json['message'],
      data: (json['data'] as List<dynamic>).map((e) => SalesMan.fromJson(e)).toList(),
    );
  }
}

class SalesMan {
  final int salesManId;
  final String salesManName;

  SalesMan({required this.salesManId, required this.salesManName});

  factory SalesMan.fromJson(Map<String, dynamic> json) {
    return SalesMan(salesManId: json['salesManId'], salesManName: json['salesManName']);
  }
}

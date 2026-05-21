class DoctorProductViewResponse {
  final int statusCode;
  final String status;
  final String message;
  final List<DoctorProduct> data;

  DoctorProductViewResponse({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory DoctorProductViewResponse.fromJson(Map<String, dynamic> json) {
    return DoctorProductViewResponse(
      statusCode: json['StatusCode'] ?? 0,
      status: json['Status'] ?? '',
      message: json['Message'] ?? '',
      data: (json['data'] as List).map((item) => DoctorProduct.fromJson(item)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'StatusCode': statusCode,
      'Status': status,
      'Message': message,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}

class DoctorProduct {
  String name;
  String address;
  List<String> productIds;
  List<String> productNames;
  List<String> categoryIds;
  List<String> categoryNames;
  List<String> productImages;
  List<String> threeDUrl;

  DoctorProduct({
    required this.name,
    required this.address,
    required this.productIds,
    required this.productNames,
    required this.categoryIds,
    required this.categoryNames,
    required this.productImages,
    required this.threeDUrl,
  });

  factory DoctorProduct.fromJson(Map<String, dynamic> json) {
    return DoctorProduct(
      name: json['Name'] ?? '',
      address: json['Address'] ?? '',
      productIds: (json['ProdcutID'] ?? '').toString().split('|'),
      productNames: (json['ProdcutName'] ?? '').toString().split('|'),
      categoryIds: (json['CategoryID'] ?? '').toString().split('|'),
      categoryNames: (json['CategoryName'] ?? '').toString().split('|'),
      productImages: (json['ProdcutImage'] ?? '').toString().split('|'),
      threeDUrl: (json['ThreeDURL'] ?? '').toString().split('|'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'Address': address,
      'ProdcutID': productIds.join('|'),
      'ProdcutName': productNames.join('|'),
      'CategoryID': categoryIds.join('|'),
      'CategoryName': categoryNames.join('|'),
      'ProdcutImage': productImages.join('|'),
      'ThreeDURL': threeDUrl.join('|'),
    };
  }
}

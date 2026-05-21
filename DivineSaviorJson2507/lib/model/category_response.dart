class CategoryResponse {
  final int statusCode;
  final String status;
  final String message;
  final List<CategoryP> data;

  CategoryResponse({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory CategoryResponse.fromJson(Map<String, dynamic> json) {
    return CategoryResponse(
      statusCode: json['StatusCode'] ?? 0,
      status: json['Status'] ?? '',
      message: json['Message'] ?? '',
      data: (json['data'] as List<dynamic>?)?.map((e) => CategoryP.fromJson(e)).toList() ?? [],
    );
  }
}

class CategoryP {
  final String name;
  final String image;
  final String value;

  CategoryP({
    required this.name,
    required this.image,
    required this.value,
  });

  factory CategoryP.fromJson(Map<String, dynamic> json) {
    return CategoryP(
      name: json['Name'] ?? '',
      image: json['Image'] ?? '',
      value: json['VALUE'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'Image': image,
      'VALUE': value,
    };
  }
}

class ProductResponse {
  final int statusCode;
  final String status;
  final int pageSize;
  final int currentPage;
  final int totalRecords;
  final int totalPages;
  final String message;
  final List<Product> data;

  ProductResponse({
    required this.statusCode,
    required this.status,
    required this.pageSize,
    required this.currentPage,
    required this.totalRecords,
    required this.totalPages,
    required this.message,
    required this.data,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    return ProductResponse(
      statusCode: json['StatusCode'] ?? 0,
      status: json['Status'] ?? '',
      pageSize: json['Pagesize'] ?? 0,
      currentPage: json['CurrentPage'] ?? 0,
      totalRecords: json['totalRecords'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      message: json['Message'] ?? '',
      data: (json['data'] as List<dynamic>?)?.map((e) => Product.fromJson(e)).toList() ?? [],
    );
  }
}

class Product {
  final String productName;
  final String productId;
  final String description;
  final String image;
  final String categoryId;
  final String categoryName;
  String isProductChecked;
  final String mrProductListingId;

  Product({
    required this.productName,
    required this.productId,
    required this.description,
    required this.image,
    required this.categoryId,
    required this.categoryName,
    required this.isProductChecked,
    required this.mrProductListingId,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      productName: json['ProductName'] ?? '',
      productId: json['ProductID'] ?? '',
      description: json['Description'] ?? '',
      image: json['Image'] ?? '',
      categoryId: json['CategoreyID'] ?? '',
      categoryName: json['CategoreyName'] ?? '',
      isProductChecked: json['IsProductChecked'] ?? '',
      mrProductListingId: json['MrProductListingID'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ProductName': productName,
      'ProductID': productId,
      'Description': description,
      'Image': image,
      'CategoreyID': categoryId,
      'CategoreyName': categoryName,
      'IsProductChecked': isProductChecked,
      'MrProductListingID': mrProductListingId,
    };
  }
}

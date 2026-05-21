class ArticlesResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final ArticlesData? data;

  ArticlesResponse({this.success, this.message, this.errorCode, this.data});

  factory ArticlesResponse.fromJson(Map<String, dynamic> json) {
    return ArticlesResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? ArticlesData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class ArticlesData {
  final int? count;
  final List<ArticleItem>? items;

  ArticlesData({this.count, this.items});

  factory ArticlesData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return ArticlesData(
      count: json['count'] as int?,
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => ArticleItem.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
    );
  }
}

class ArticleItem {
  final int? id;
  final String? categoryName;
  final String? pdfCaption;
  final String? fileName;
  final int? sortOrder;
  final String? createdAt;

  ArticleItem({
    this.id,
    this.categoryName,
    this.pdfCaption,
    this.fileName,
    this.sortOrder,
    this.createdAt,
  });

  factory ArticleItem.fromJson(Map<String, dynamic> json) {
    return ArticleItem(
      id: json['ID'] as int?,
      categoryName: json['CategoryName'] as String?,
      pdfCaption: json['PDFCaption'] as String?,
      fileName: json['FileName'] as String?,
      sortOrder: json['SortOrder'] as int?,
      createdAt: json['dtCreated'] as String?,
    );
  }
}

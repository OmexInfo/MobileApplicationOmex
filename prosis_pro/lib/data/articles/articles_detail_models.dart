class ArticlesDetailResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final ArticlesDetailData? data;

  ArticlesDetailResponse({
    this.success,
    this.message,
    this.errorCode,
    this.data,
  });

  factory ArticlesDetailResponse.fromJson(Map<String, dynamic> json) {
    return ArticlesDetailResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? ArticlesDetailData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class ArticlesDetailData {
  final List<ArticleDetailItem>? items;

  ArticlesDetailData({this.items});

  factory ArticlesDetailData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return ArticlesDetailData(
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => ArticleDetailItem.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
    );
  }
}

class ArticleDetailItem {
  final int? id;
  final int? engineProfessionalCategoryId;
  final String? pdfCaption;
  final String? fileName;
  final int? sortOrder;
  final bool? deleted;
  final String? createdAt;

  ArticleDetailItem({
    this.id,
    this.engineProfessionalCategoryId,
    this.pdfCaption,
    this.fileName,
    this.sortOrder,
    this.deleted,
    this.createdAt,
  });

  factory ArticleDetailItem.fromJson(Map<String, dynamic> json) {
    return ArticleDetailItem(
      id: json['ID'] as int?,
      engineProfessionalCategoryId:
          json['EngineProfessionalCategoryID'] as int?,
      pdfCaption: json['PDFCaption'] as String?,
      fileName: json['FileName'] as String?,
      sortOrder: json['SortOrder'] as int?,
      deleted: json['blnDeleted'] as bool?,
      createdAt: json['dtCreated'] as String?,
    );
  }
}

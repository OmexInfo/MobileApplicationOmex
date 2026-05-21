class ArticlesFileResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final ArticlesFileData? data;

  ArticlesFileResponse({
    this.success,
    this.message,
    this.errorCode,
    this.data,
  });

  factory ArticlesFileResponse.fromJson(Map<String, dynamic> json) {
    return ArticlesFileResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? ArticlesFileData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class ArticlesFileData {
  final int? articleId;
  final String? fileName;
  final String? fileUrl;

  ArticlesFileData({this.articleId, this.fileName, this.fileUrl});

  factory ArticlesFileData.fromJson(Map<String, dynamic> json) {
    return ArticlesFileData(
      articleId: json['articleId'] as int?,
      fileName: json['fileName'] as String?,
      fileUrl: json['fileUrl'] as String?,
    );
  }
}

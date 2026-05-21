class WorksheetDownloadResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final WorksheetDownloadData? data;

  WorksheetDownloadResponse({this.success, this.message, this.errorCode, this.data});

  factory WorksheetDownloadResponse.fromJson(Map<String, dynamic> json) {
    return WorksheetDownloadResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? WorksheetDownloadData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class WorksheetDownloadData {
  final int? count;
  final List<WorksheetDownloadItem>? items;

  WorksheetDownloadData({this.count, this.items});

  factory WorksheetDownloadData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return WorksheetDownloadData(
      count: (json['count'] as num?)?.toInt(),
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => WorksheetDownloadItem.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
    );
  }
}

class WorksheetDownloadItem {
  final String? section;
  final String? code;
  final String? label;
  final WorksheetDownloadFile? english;
  final WorksheetDownloadFile? spanish;

  WorksheetDownloadItem({this.section, this.code, this.label, this.english, this.spanish});

  factory WorksheetDownloadItem.fromJson(Map<String, dynamic> json) {
    return WorksheetDownloadItem(
      section: json['section'] as String?,
      code: json['code'] as String?,
      label: json['label'] as String?,
      english: json['english'] is Map<String, dynamic>
          ? WorksheetDownloadFile.fromJson(json['english'] as Map<String, dynamic>)
          : null,
      spanish: json['spanish'] is Map<String, dynamic>
          ? WorksheetDownloadFile.fromJson(json['spanish'] as Map<String, dynamic>)
          : null,
    );
  }
}

class WorksheetDownloadFile {
  final String? fileName;
  final String? downloadUrl;
  final bool? exists;

  WorksheetDownloadFile({this.fileName, this.downloadUrl, this.exists});

  factory WorksheetDownloadFile.fromJson(Map<String, dynamic> json) {
    return WorksheetDownloadFile(
      fileName: json['fileName'] as String?,
      downloadUrl: json['downloadUrl'] as String?,
      exists: json['exists'] as bool?,
    );
  }
}

class BulletinPrintBulkResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final BulletinPrintBulkData? data;

  BulletinPrintBulkResponse({
    this.success,
    this.message,
    this.errorCode,
    this.data,
  });

  factory BulletinPrintBulkResponse.fromJson(Map<String, dynamic> json) {
    return BulletinPrintBulkResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? BulletinPrintBulkData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class BulletinPrintBulkData {
  final List<int>? bulletinIds;
  final String? printUrl;

  BulletinPrintBulkData({this.bulletinIds, this.printUrl});

  factory BulletinPrintBulkData.fromJson(Map<String, dynamic> json) {
    final rawIds = json['bulletinIds'];
    return BulletinPrintBulkData(
      bulletinIds: rawIds is List
          ? rawIds.map((id) => int.tryParse('$id') ?? 0).toList()
          : null,
      printUrl: json['printUrl'] as String?,
    );
  }
}

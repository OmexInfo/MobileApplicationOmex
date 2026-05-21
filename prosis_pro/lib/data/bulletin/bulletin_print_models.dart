class BulletinPrintResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final BulletinPrintData? data;

  BulletinPrintResponse({
    this.success,
    this.message,
    this.errorCode,
    this.data,
  });

  factory BulletinPrintResponse.fromJson(Map<String, dynamic> json) {
    return BulletinPrintResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? BulletinPrintData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class BulletinPrintData {
  final int? bulletinId;
  final String? printUrl;

  BulletinPrintData({this.bulletinId, this.printUrl});

  factory BulletinPrintData.fromJson(Map<String, dynamic> json) {
    return BulletinPrintData(
      bulletinId: json['bulletinId'] as int?,
      printUrl: json['printUrl'] as String?,
    );
  }
}

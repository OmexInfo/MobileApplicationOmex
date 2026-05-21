class BulletinDetailsResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final BulletinDetailsData? data;

  BulletinDetailsResponse({
    this.success,
    this.message,
    this.errorCode,
    this.data,
  });

  factory BulletinDetailsResponse.fromJson(Map<String, dynamic> json) {
    return BulletinDetailsResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? BulletinDetailsData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class BulletinDetailsData {
  final List<BulletinDetailItem>? detail;
  final List<BulletinGraphic>? graphics;

  BulletinDetailsData({this.detail, this.graphics});

  factory BulletinDetailsData.fromJson(Map<String, dynamic> json) {
    final rawDetail = json['detail'];
    final rawGraphics = json['graphics'];
    return BulletinDetailsData(
      detail: rawDetail is List
          ? rawDetail
              .whereType<Map>()
              .map(
                (item) => BulletinDetailItem.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
      graphics: rawGraphics is List
          ? rawGraphics
              .whereType<Map>()
              .map(
                (item) => BulletinGraphic.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
    );
  }
}

class BulletinDetailItem {
  final int? bulletinId;
  final String? title;
  final String? type;
  final String? bullText;
  final int? number;
  final String? revised;
  final String? issuedDate;
  final bool? isHtml;
  final String? bulletinDocFile;

  BulletinDetailItem({
    this.bulletinId,
    this.title,
    this.type,
    this.bullText,
    this.number,
    this.revised,
    this.issuedDate,
    this.isHtml,
    this.bulletinDocFile,
  });

  factory BulletinDetailItem.fromJson(Map<String, dynamic> json) {
    return BulletinDetailItem(
      bulletinId: json['BulletinID'] as int?,
      title: json['Title'] as String?,
      type: json['Type'] as String?,
      bullText: json['BullText'] as String?,
      number: json['Number'] as int?,
      revised: json['Revised'] as String?,
      issuedDate: json['IssuedDate'] as String?,
      isHtml: json['isHTML'] as bool?,
      bulletinDocFile: json['BulletinDocFile'] as String?,
    );
  }
}

class BulletinGraphic {
  final int? graphicId;
  final String? title;
  final String? subject;
  final String? image;
  final int? bulletinId;

  BulletinGraphic({
    this.graphicId,
    this.title,
    this.subject,
    this.image,
    this.bulletinId,
  });

  factory BulletinGraphic.fromJson(Map<String, dynamic> json) {
    return BulletinGraphic(
      graphicId: json['GraphicID'] as int?,
      title: json['Title'] as String?,
      subject: json['Subject'] as String?,
      image: json['Image'] as String?,
      bulletinId: json['BulletinID'] as int?,
    );
  }
}

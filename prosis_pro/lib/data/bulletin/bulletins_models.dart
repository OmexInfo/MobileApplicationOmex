class BulletinsResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final BulletinsData? data;

  BulletinsResponse({this.success, this.message, this.errorCode, this.data});

  factory BulletinsResponse.fromJson(Map<String, dynamic> json) {
    return BulletinsResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? BulletinsData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class BulletinsData {
  final int? count;
  final List<BulletinItem>? items;

  BulletinsData({this.count, this.items});

  factory BulletinsData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return BulletinsData(
      count: json['count'] as int?,
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map(
                  (item) => BulletinItem.fromJson(
                    item.map((k, v) => MapEntry(k.toString(), v)),
                  ),
                )
                .toList()
          : null,
    );
  }
}

class BulletinItem {
  final int? bulletinId;
  final String? title;
  final String? type;
  final String? bullText;
  final int? number;
  final String? revised;
  final String? issuedDate;

  BulletinItem({
    this.bulletinId,
    this.title,
    this.type,
    this.bullText,
    this.number,
    this.revised,
    this.issuedDate,
  });

  factory BulletinItem.fromJson(Map<String, dynamic> json) {
    return BulletinItem(
      bulletinId: json['BulletinID'] as int?,
      title: json['Title'] as String?,
      type: json['Type'] as String?,
      bullText: json['BullText'] as String?,
      number: json['Number'] as int?,
      revised: json['Revised'] as String?,
      issuedDate: json['IssuedDate'] as String?,
    );
  }
}

class BulletinListFilter {
  final int? languageId;
  final int? engineId;
  final String? subjectCategory;
  final String? bulletinType;
  final String? revised;
  final String? title;
  final String? bulletinText;
  final String? number;
  final bool? numberExact;
  final String? typeCode;
  final String? make;
  final String? subjectArea;

  const BulletinListFilter({
    this.languageId,
    this.engineId,
    this.subjectCategory,
    this.bulletinType,
    this.revised,
    this.title,
    this.bulletinText,
    this.number,
    this.numberExact,
    this.typeCode,
    this.make,
    this.subjectArea,
  });

  Map<String, dynamic> toQueryParameters() {
    final out = <String, dynamic>{};
    if (languageId != null) out['languageId'] = languageId;
    if (engineId != null) out['engineId'] = engineId;
    if (subjectCategory != null && subjectCategory!.trim().isNotEmpty) {
      out['subjectCategory'] = subjectCategory!.trim();
    }
    if (bulletinType != null && bulletinType!.trim().isNotEmpty) {
      out['bulletinType'] = bulletinType!.trim();
    }
    if (revised != null && revised!.trim().isNotEmpty) {
      out['revised'] = revised!.trim();
    }
    if (title != null && title!.trim().isNotEmpty) {
      out['title'] = title!.trim();
    }
    if (bulletinText != null && bulletinText!.trim().isNotEmpty) {
      out['bulletinText'] = bulletinText!.trim();
    }
    if (number != null && number!.trim().isNotEmpty) {
      out['number'] = number!.trim();
    }
    if (numberExact != null) out['numberExact'] = numberExact;
    if (typeCode != null && typeCode!.trim().isNotEmpty) {
      out['typeCode'] = typeCode!.trim();
    }
    if (make != null && make!.trim().isNotEmpty) {
      out['make'] = make!.trim();
    }
    if (subjectArea != null && subjectArea!.trim().isNotEmpty) {
      out['subjectArea'] = subjectArea!.trim();
    }
    return out;
  }
}

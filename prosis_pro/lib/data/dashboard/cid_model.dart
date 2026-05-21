class CidModel {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final CidData? data;

  CidModel({this.success, this.message, this.errorCode, this.data});

  factory CidModel.fromJson(Map<String, dynamic> json) {
    return CidModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? CidData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'errorCode': errorCode,
      if (data != null) 'data': data!.toJson(),
    };
  }
}

class CidData {
  final String? field;
  final List<CidItem>? items;

  CidData({this.field, this.items});

  factory CidData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return CidData(
      field: json['field'] as String?,
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => CidItem.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'field': field,
      if (items != null) 'items': items!.map((item) => item.toJson()).toList(),
    };
  }
}

class CidItem {
  final double? cid;

  CidItem({this.cid});

  factory CidItem.fromJson(Map<String, dynamic> json) {
    final raw = json['CID'];
    if (raw is num) {
      return CidItem(cid: raw.toDouble());
    }
    return CidItem(cid: double.tryParse('$raw'));
  }

  Map<String, dynamic> toJson() {
    return {
      'CID': cid,
    };
  }
}

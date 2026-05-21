class LiterModel {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final LiterData? data;

  LiterModel({this.success, this.message, this.errorCode, this.data});

  factory LiterModel.fromJson(Map<String, dynamic> json) {
    return LiterModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? LiterData.fromJson(json['data'] as Map<String, dynamic>)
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

class LiterData {
  final String? field;
  final List<LiterItem>? items;

  LiterData({this.field, this.items});

  factory LiterData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return LiterData(
      field: json['field'] as String?,
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => LiterItem.fromJson(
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

class LiterItem {
  final double? liter;

  LiterItem({this.liter});

  factory LiterItem.fromJson(Map<String, dynamic> json) {
    final raw = json['liter'];
    if (raw is num) {
      return LiterItem(liter: raw.toDouble());
    }
    return LiterItem(liter: double.tryParse('$raw'));
  }

  Map<String, dynamic> toJson() {
    return {
      'liter': liter,
    };
  }
}

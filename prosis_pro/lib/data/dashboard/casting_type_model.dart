class CastingTypeOptionsModel {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final CastingTypeData? data;

  CastingTypeOptionsModel({
    this.success,
    this.message,
    this.errorCode,
    this.data,
  });

  factory CastingTypeOptionsModel.fromJson(Map<String, dynamic> json) {
    return CastingTypeOptionsModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? CastingTypeData.fromJson(json['data'] as Map<String, dynamic>)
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

class CastingTypeData {
  final List<CastingTypeItem>? items;

  CastingTypeData({this.items});

  factory CastingTypeData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return CastingTypeData(
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => CastingTypeItem.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (items != null) 'items': items!.map((item) => item.toJson()).toList(),
    };
  }
}

class CastingTypeItem {
  final String? value;
  final String? label;

  CastingTypeItem({this.value, this.label});

  factory CastingTypeItem.fromJson(Map<String, dynamic> json) {
    return CastingTypeItem(
      value: json['value'] as String?,
      label: json['label'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'label': label,
    };
  }
}

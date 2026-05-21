class CastingCriteriaOptionsModel {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final CastingCriteriaData? data;

  CastingCriteriaOptionsModel({
    this.success,
    this.message,
    this.errorCode,
    this.data,
  });

  factory CastingCriteriaOptionsModel.fromJson(Map<String, dynamic> json) {
    return CastingCriteriaOptionsModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? CastingCriteriaData.fromJson(
              json['data'] as Map<String, dynamic>,
            )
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

class CastingCriteriaData {
  final List<CastingCriteriaItem>? items;

  CastingCriteriaData({this.items});

  factory CastingCriteriaData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return CastingCriteriaData(
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => CastingCriteriaItem.fromJson(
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

class CastingCriteriaItem {
  final String? value;
  final String? label;

  CastingCriteriaItem({this.value, this.label});

  factory CastingCriteriaItem.fromJson(Map<String, dynamic> json) {
    return CastingCriteriaItem(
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

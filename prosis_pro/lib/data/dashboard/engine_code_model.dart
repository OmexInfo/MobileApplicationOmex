class EngineCodeModel {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final EngineCodeData? data;

  EngineCodeModel({this.success, this.message, this.errorCode, this.data});

  factory EngineCodeModel.fromJson(Map<String, dynamic> json) {
    return EngineCodeModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? EngineCodeData.fromJson(json['data'] as Map<String, dynamic>)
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

class EngineCodeData {
  final String? field;
  final List<EngineCodeItem>? items;

  EngineCodeData({this.field, this.items});

  factory EngineCodeData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return EngineCodeData(
      field: json['field'] as String?,
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => EngineCodeItem.fromJson(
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

class EngineCodeItem {
  final String? engineModelNumber;

  EngineCodeItem({this.engineModelNumber});

  factory EngineCodeItem.fromJson(Map<String, dynamic> json) {
    return EngineCodeItem(
      engineModelNumber: json['EngineModelNumber'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'EngineModelNumber': engineModelNumber,
    };
  }
}

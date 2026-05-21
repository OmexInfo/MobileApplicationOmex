class VinModel {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final VinData? data;

  VinModel({this.success, this.message, this.errorCode, this.data});

  factory VinModel.fromJson(Map<String, dynamic> json) {
    return VinModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? VinData.fromJson(json['data'] as Map<String, dynamic>)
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

class VinData {
  final String? field;
  final List<VinItem>? items;

  VinData({this.field, this.items});

  factory VinData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return VinData(
      field: json['field'] as String?,
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => VinItem.fromJson(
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

class VinItem {
  final String? vinCode;

  VinItem({this.vinCode});

  factory VinItem.fromJson(Map<String, dynamic> json) {
    return VinItem(vinCode: json['vinCode'] as String?);
  }

  Map<String, dynamic> toJson() {
    return {
      'vinCode': vinCode,
    };
  }
}

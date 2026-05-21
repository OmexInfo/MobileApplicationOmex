class CylModel {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final CylData? data;

  CylModel({this.success, this.message, this.errorCode, this.data});

  factory CylModel.fromJson(Map<String, dynamic> json) {
    return CylModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? CylData.fromJson(json['data'] as Map<String, dynamic>)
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

class CylData {
  final String? field;
  final List<CylItem>? items;

  CylData({this.field, this.items});

  factory CylData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return CylData(
      field: json['field'] as String?,
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => CylItem.fromJson(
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

class CylItem {
  final String? cylinder;

  CylItem({this.cylinder});

  factory CylItem.fromJson(Map<String, dynamic> json) {
    return CylItem(
      cylinder: json['Cylinder'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Cylinder': cylinder,
    };
  }
}

class FuelModel {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final FuelData? data;

  FuelModel({this.success, this.message, this.errorCode, this.data});

  factory FuelModel.fromJson(Map<String, dynamic> json) {
    return FuelModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? FuelData.fromJson(json['data'] as Map<String, dynamic>)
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

class FuelData {
  final String? field;
  final List<FuelItem>? items;

  FuelData({this.field, this.items});

  factory FuelData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return FuelData(
      field: json['field'] as String?,
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => FuelItem.fromJson(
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

class FuelItem {
  final String? fueltype;

  FuelItem({this.fueltype});

  factory FuelItem.fromJson(Map<String, dynamic> json) {
    return FuelItem(
      fueltype: json['fueltype'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fueltype': fueltype,
    };
  }
}

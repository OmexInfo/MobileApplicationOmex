class YearModel {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final YearData? data;

  YearModel({this.success, this.message, this.errorCode, this.data});

  factory YearModel.fromJson(Map<String, dynamic> json) {
    return YearModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? YearData.fromJson(json['data'] as Map<String, dynamic>)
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

class YearData {
  final String? field;
  final List<int>? items;

  YearData({this.field, this.items});

  factory YearData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return YearData(
      field: json['field'] as String?,
      items: rawItems is List
          ? rawItems
              .map((item) => item is int ? item : int.tryParse('$item'))
              .whereType<int>()
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'field': field,
      if (items != null) 'items': items,
    };
  }
}

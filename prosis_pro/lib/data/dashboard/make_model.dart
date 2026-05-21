class MakeModel {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final MakeData? data;

  MakeModel({this.success, this.message, this.errorCode, this.data});

  factory MakeModel.fromJson(Map<String, dynamic> json) {
    return MakeModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? MakeData.fromJson(json['data'] as Map<String, dynamic>)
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

class MakeData {
  final String? field;
  final List<MakeItem>? items;

  MakeData({this.field, this.items});

  factory MakeData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return MakeData(
      field: json['field'] as String?,
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => MakeItem.fromJson(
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

class MakeItem {
  final String? make;
  final int? makeId;

  MakeItem({this.make, this.makeId});

  factory MakeItem.fromJson(Map<String, dynamic> json) {
    return MakeItem(
      make: json['Make'] as String?,
      makeId: json['MakeID'] is int ? json['MakeID'] as int : int.tryParse('${json['MakeID']}'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Make': make,
      'MakeID': makeId,
    };
  }
}

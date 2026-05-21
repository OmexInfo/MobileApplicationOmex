class DescriptionModel {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final DescriptionData? data;

  DescriptionModel({this.success, this.message, this.errorCode, this.data});

  factory DescriptionModel.fromJson(Map<String, dynamic> json) {
    return DescriptionModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? DescriptionData.fromJson(json['data'] as Map<String, dynamic>)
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

class DescriptionData {
  final List<DescriptionItem>? items;

  DescriptionData({this.items});

  factory DescriptionData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return DescriptionData(
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => DescriptionItem.fromJson(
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

class DescriptionItem {
  final String? advanceSearchName;
  final String? advanceSearchNameSpanish;

  DescriptionItem({this.advanceSearchName, this.advanceSearchNameSpanish});

  factory DescriptionItem.fromJson(Map<String, dynamic> json) {
    return DescriptionItem(
      advanceSearchName: json['AdvanceSearchName'] as String?,
      advanceSearchNameSpanish: json['AdvanceSearchNameSpanish'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'AdvanceSearchName': advanceSearchName,
      'AdvanceSearchNameSpanish': advanceSearchNameSpanish,
    };
  }
}

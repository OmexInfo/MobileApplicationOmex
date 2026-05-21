class SectionsModel {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final SectionsData? data;

  SectionsModel({this.success, this.message, this.errorCode, this.data});

  factory SectionsModel.fromJson(Map<String, dynamic> json) {
    return SectionsModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? SectionsData.fromJson(json['data'] as Map<String, dynamic>)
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

class SectionsData {
  final List<SectionsItem>? items;

  SectionsData({this.items});

  factory SectionsData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return SectionsData(
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => SectionsItem.fromJson(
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

class SectionsItem {
  final String? tableDescription;
  final int? tableDescriptionOrder;
  final String? tableDescriptionSpanish;

  SectionsItem({
    this.tableDescription,
    this.tableDescriptionOrder,
    this.tableDescriptionSpanish,
  });

  factory SectionsItem.fromJson(Map<String, dynamic> json) {
    return SectionsItem(
      tableDescription: json['TableDescription'] as String?,
      tableDescriptionOrder: json['TableDescriptionOrder'] is int
          ? json['TableDescriptionOrder'] as int
          : int.tryParse('${json['TableDescriptionOrder']}'),
      tableDescriptionSpanish: json['TableDescriptionSpanish'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'TableDescription': tableDescription,
      'TableDescriptionOrder': tableDescriptionOrder,
      'TableDescriptionSpanish': tableDescriptionSpanish,
    };
  }
}

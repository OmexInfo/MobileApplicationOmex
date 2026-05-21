class ModelModel {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final ModelData? data;

  ModelModel({this.success, this.message, this.errorCode, this.data});

  factory ModelModel.fromJson(Map<String, dynamic> json) {
    return ModelModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? ModelData.fromJson(json['data'] as Map<String, dynamic>)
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

class ModelData {
  final String? field;
  final List<ModelItem>? items;

  ModelData({this.field, this.items});

  factory ModelData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return ModelData(
      field: json['field'] as String?,
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => ModelItem.fromJson(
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

class ModelItem {
  final int? modelId;
  final String? model;

  ModelItem({this.modelId, this.model});

  factory ModelItem.fromJson(Map<String, dynamic> json) {
    return ModelItem(
      modelId: json['modelID'] is int
          ? json['modelID'] as int
          : int.tryParse('${json['modelID']}'),
      model: json['Model'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'modelID': modelId,
      'Model': model,
    };
  }
}

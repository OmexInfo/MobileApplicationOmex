class WorkSheetResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final WorkSheetData? data;

  WorkSheetResponse({this.success, this.message, this.errorCode, this.data});

  factory WorkSheetResponse.fromJson(Map<String, dynamic> json) {
    return WorkSheetResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? WorkSheetData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class WorkSheetData {
  final int? count;
  final List<WorkSheetItem>? items;

  WorkSheetData({this.count, this.items});

  factory WorkSheetData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return WorkSheetData(
      count: (json['count'] as num?)?.toInt(),
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => WorkSheetItem.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
    );
  }
}

class WorkSheetItem {
  final int? id;
  final String? soldTo;
  final String? date;
  final String? wo;
  final String? make;
  final String? model;
  final String? vin;
  final String? tech;
  final String? type;

  WorkSheetItem({
    this.id,
    this.soldTo,
    this.date,
    this.wo,
    this.make,
    this.model,
    this.vin,
    this.tech,
    this.type,
  });

  factory WorkSheetItem.fromJson(Map<String, dynamic> json) {
    return WorkSheetItem(
      id: (json['id'] as num?)?.toInt(),
      soldTo: json['soldto'] as String?,
      date: json['date'] as String?,
      wo: json['Wo'] as String?,
      make: json['Make'] as String?,
      model: json['Model'] as String?,
      vin: json['Vin'] as String?,
      tech: json['Tech'] as String?,
      type: json['type'] as String?,
    );
  }
}

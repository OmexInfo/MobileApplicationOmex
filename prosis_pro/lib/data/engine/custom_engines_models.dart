class CustomEnginesResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final CustomEnginesData? data;

  CustomEnginesResponse({this.success, this.message, this.errorCode, this.data});

  factory CustomEnginesResponse.fromJson(Map<String, dynamic> json) {
    return CustomEnginesResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? CustomEnginesData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class CustomEnginesData {
  final int? count;
  final List<CustomEngineItem>? items;

  CustomEnginesData({this.count, this.items});

  factory CustomEnginesData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return CustomEnginesData(
      count: json['count'] is int
          ? json['count'] as int
          : int.tryParse('${json['count']}'),
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => CustomEngineItem.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
    );
  }
}

class CustomEngineItem {
  final int? engineId;
  final String? make;
  final String? model;
  final String? vinCode;
  final String? engineModelNumber;
  final int? fromYear;
  final int? toYear;
  final String? year;
  final String? cylinder;
  final String? division;
  final String? comment;
  final double? liter;
  final int? cid;
  final String? interference;
  final String? fuel;
  final int? isFavorite;

  CustomEngineItem({
    this.engineId,
    this.make,
    this.model,
    this.vinCode,
    this.engineModelNumber,
    this.fromYear,
    this.toYear,
    this.year,
    this.cylinder,
    this.division,
    this.comment,
    this.liter,
    this.cid,
    this.interference,
    this.fuel,
    this.isFavorite,
  });

  factory CustomEngineItem.fromJson(Map<String, dynamic> json) {
    return CustomEngineItem(
      engineId: json['engineid'] is int
          ? json['engineid'] as int
          : int.tryParse('${json['engineid']}'),
      make: json['make'] as String?,
      model: json['model'] as String?,
      vinCode: json['vincode'] as String?,
      engineModelNumber: json['enginemodelnumber'] as String?,
      fromYear: json['fromyear'] is int
          ? json['fromyear'] as int
          : int.tryParse('${json['fromyear']}'),
      toYear: json['toyear'] is int
          ? json['toyear'] as int
          : int.tryParse('${json['toyear']}'),
      year: json['year'] as String?,
      cylinder: json['cylinder'] as String?,
      division: json['division'] as String?,
      comment: json['comment'] as String?,
      liter: json['liter'] is num
          ? (json['liter'] as num).toDouble()
          : double.tryParse('${json['liter']}'),
      cid: json['cid'] is int ? json['cid'] as int : int.tryParse('${json['cid']}'),
      interference: json['interference'] as String?,
      fuel: json['fuel'] as String?,
      isFavorite: json['isFavorite'] is int
          ? json['isFavorite'] as int
          : int.tryParse('${json['isFavorite']}'),
    );
  }
}

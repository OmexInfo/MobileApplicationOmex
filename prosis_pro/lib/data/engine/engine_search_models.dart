class EngineSearchResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final EngineSearchData? data;

  EngineSearchResponse({this.success, this.message, this.errorCode, this.data});

  factory EngineSearchResponse.fromJson(Map<String, dynamic> json) {
    return EngineSearchResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? EngineSearchData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class EngineSearchData {
  final int? count;
  final List<EngineSearchItem>? items;

  EngineSearchData({this.count, this.items});

  factory EngineSearchData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return EngineSearchData(
      count: json['count'] is int ? json['count'] as int : int.tryParse('${json['count']}'),
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => EngineSearchItem.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
    );
  }
}

class EngineSearchItem {
  final int? engineId;
  final String? make;
  final String? model;
  final String? vinCode;
  final String? engineModelNumber;
  final int? fromYear;
  final int? toYear;
  final String? year;
  final String? cylinder;
  final String? fuel;
  final double? liter;
  final double? cid;
  final String? comment;
  final String? interference;
  final int? isFavorite;

  EngineSearchItem({
    this.engineId,
    this.make,
    this.model,
    this.vinCode,
    this.engineModelNumber,
    this.fromYear,
    this.toYear,
    this.year,
    this.cylinder,
    this.fuel,
    this.liter,
    this.cid,
    this.comment,
    this.interference,
    this.isFavorite,
  });

  factory EngineSearchItem.fromJson(Map<String, dynamic> json) {
    return EngineSearchItem(
      engineId: json['engineid'] is int ? json['engineid'] as int : int.tryParse('${json['engineid']}'),
      make: json['make'] as String?,
      model: json['model'] as String?,
      vinCode: json['vincode'] as String?,
      engineModelNumber: json['enginemodelnumber'] as String?,
      fromYear: json['fromyear'] is int ? json['fromyear'] as int : int.tryParse('${json['fromyear']}'),
      toYear: json['toyear'] is int ? json['toyear'] as int : int.tryParse('${json['toyear']}'),
      year: json['year'] as String?,
      cylinder: json['cylinder'] as String?,
      fuel: json['fuel'] as String?,
      liter: json['liter'] is num ? (json['liter'] as num).toDouble() : double.tryParse('${json['liter']}'),
      cid: json['cid'] is num ? (json['cid'] as num).toDouble() : double.tryParse('${json['cid']}'),
      comment: json['comment'] as String?,
      interference: json['interference'] as String?,
      isFavorite: json['isFavorite'] is int ? json['isFavorite'] as int : int.tryParse('${json['isFavorite']}'),
    );
  }
}

class RecentlyViewedResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final RecentlyViewedData? data;

  RecentlyViewedResponse({this.success, this.message, this.errorCode, this.data});

  factory RecentlyViewedResponse.fromJson(Map<String, dynamic> json) {
    return RecentlyViewedResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? RecentlyViewedData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class RecentlyViewedData {
  final int? count;
  final List<RecentlyViewedItem>? items;

  RecentlyViewedData({this.count, this.items});

  factory RecentlyViewedData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return RecentlyViewedData(
      count: json['count'] is int ? json['count'] as int : int.tryParse('${json['count']}'),
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => RecentlyViewedItem.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
    );
  }
}

class RecentlyViewedItem {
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

  RecentlyViewedItem({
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

  factory RecentlyViewedItem.fromJson(Map<String, dynamic> json) {
    return RecentlyViewedItem(
      engineId: json['engineid'] is int ? json['engineid'] as int : int.tryParse('${json['engineid']}'),
      make: json['make'] as String?,
      model: json['model'] as String?,
      vinCode: json['vincode'] as String?,
      engineModelNumber: json['enginemodelnumber'] as String?,
      fromYear: json['fromyear'] is int ? json['fromyear'] as int : int.tryParse('${json['fromyear']}'),
      toYear: json['toyear'] is int ? json['toyear'] as int : int.tryParse('${json['toyear']}'),
      year: json['year'] as String?,
      cylinder: json['cylinder'] as String?,
      division: json['division'] as String?,
      comment: json['comment'] as String?,
      liter: json['liter'] is num ? (json['liter'] as num).toDouble() : double.tryParse('${json['liter']}'),
      cid: json['cid'] is int ? json['cid'] as int : int.tryParse('${json['cid']}'),
      interference: json['interference'] as String?,
      fuel: json['fuel'] as String?,
      isFavorite: json['isFavorite'] is int ? json['isFavorite'] as int : int.tryParse('${json['isFavorite']}'),
    );
  }
}

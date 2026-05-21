class TdsResponse {
  final int statusCode;
  final String status;
  final String message;
  final List<TdsItem> data;

  TdsResponse({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory TdsResponse.fromJson(Map<String, dynamic> json) {
    return TdsResponse(
      statusCode: json['statusCode'] ?? 0,
      status: json['status'] ?? '',
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => TdsItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'statusCode': statusCode,
      'status': status,
      'message': message,
      'data': data.map((e) => e.toJson()).toList(),
    };
  }
}

class TdsItem {
  final int tdsMasterId;
  final String limit;
  final String tds;
  final double individualPer;
  final String companyPer;
  final String effectiveDate;
  final String maxDate;

  TdsItem({
    required this.tdsMasterId,
    required this.limit,
    required this.tds,
    required this.individualPer,
    required this.companyPer,
    required this.effectiveDate,
    required this.maxDate,
  });

  factory TdsItem.fromJson(Map<String, dynamic> json) {
    return TdsItem(
      tdsMasterId: json['tdsMasterId'] ?? 0,
      limit: json['limit'] ?? '',
      tds: json['tds'] ?? '',
      individualPer: (json['individualPer'] is int)
          ? (json['individualPer'] as int).toDouble()
          : (json['individualPer'] is double)
          ? json['individualPer']
          : double.tryParse(json['individualPer']?.toString() ?? '0') ?? 0,
      companyPer: json['companyPer']?.toString() ?? '',
      effectiveDate: json['EffectiveDate'] ?? '',
      maxDate: json['maxDate'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tdsMasterId': tdsMasterId,
      'limit': limit,
      'tds': tds,
      'individualPer': individualPer,
      'companyPer': companyPer,
      'EffectiveDate': effectiveDate,
      'maxDate': maxDate,
    };
  }
}

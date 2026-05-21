class EstimateResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final EstimateData? data;

  EstimateResponse({this.success, this.message, this.errorCode, this.data});

  factory EstimateResponse.fromJson(Map<String, dynamic> json) {
    return EstimateResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? EstimateData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class EstimateData {
  final int? estimateId;
  final List<EstimateItem>? items;

  EstimateData({this.estimateId, this.items});

  factory EstimateData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return EstimateData(
      estimateId: (json['estimateId'] as num?)?.toInt(),
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => EstimateItem.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
    );
  }
}

class EstimateItem {
  final int? id;
  final int? customerId;
  final int? number;
  final String? description;
  final String? status;
  final int? tax1;
  final int? tax2;
  final double? other;
  final int? amount;
  final String? dueDate;
  final String? createDate;
  final String? note;
  final String? type;
  final String? make;
  final String? model;
  final String? vin;
  final String? liter;
  final String? cid;
  final String? engineCode;
  final String? cyl;

  EstimateItem({
    this.id,
    this.customerId,
    this.number,
    this.description,
    this.status,
    this.tax1,
    this.tax2,
    this.other,
    this.amount,
    this.dueDate,
    this.createDate,
    this.note,
    this.type,
    this.make,
    this.model,
    this.vin,
    this.liter,
    this.cid,
    this.engineCode,
    this.cyl,
  });

  factory EstimateItem.fromJson(Map<String, dynamic> json) {
    return EstimateItem(
      id: (json['id'] as num?)?.toInt(),
      customerId: (json['custid'] as num?)?.toInt(),
      number: (json['number'] as num?)?.toInt(),
      description: json['description'] as String?,
      status: json['status'] as String?,
      tax1: (json['tax1'] as num?)?.toInt(),
      tax2: (json['tax2'] as num?)?.toInt(),
      other: (json['other'] as num?)?.toDouble(),
      amount: (json['amount'] as num?)?.toInt(),
      dueDate: json['duedate'] as String?,
      createDate: json['createdate'] as String?,
      note: json['note'] as String?,
      type: json['Type'] as String?,
      make: json['Make'] as String?,
      model: json['Model'] as String?,
      vin: json['VIN'] as String?,
      liter: json['Liter'] as String?,
      cid: json['CID'] as String?,
      engineCode: json['EngineCode'] as String?,
      cyl: json['Cyl'] as String?,
    );
  }
}

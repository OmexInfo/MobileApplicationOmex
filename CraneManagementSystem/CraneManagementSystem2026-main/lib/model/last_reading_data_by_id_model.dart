class LastReadingDataByCraneIdResponse {
  final int statusCode;
  final String status;
  final String message;
  final List<EngineData> data;

  LastReadingDataByCraneIdResponse({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory LastReadingDataByCraneIdResponse.fromJson(Map<String, dynamic> json) {
    return LastReadingDataByCraneIdResponse(
      statusCode: json['StatusCode'] ?? 0,
      status: json['Status'] ?? '',
      message: json['Message'] ?? '',
      data: (json['data'] as List<dynamic>?)?.map((e) => EngineData.fromJson(e)).toList() ?? [],
    );
  }
}

class EngineData {
  final String? primaryEngineCurrentHMR;
  final String? primaryEngineCurrentKMR;
  final String primaryEngineRate;
  final String? secondaryEngineCurrentHMR;
  final String secondaryEngineRate;
  final String? latestDate;
  final String isPrimaryEngine;
  final String isSecondaryEngine;
  final String usedPeHMR;
  final String usedPeKMR;
  final String usedSeHMR;

  EngineData({
    this.primaryEngineCurrentHMR,
    this.primaryEngineCurrentKMR,
    required this.primaryEngineRate,
    this.secondaryEngineCurrentHMR,
    required this.secondaryEngineRate,
    this.latestDate,
    required this.isPrimaryEngine,
    required this.isSecondaryEngine,
    required this.usedPeHMR,
    required this.usedPeKMR,
    required this.usedSeHMR,
  });

  factory EngineData.fromJson(Map<String, dynamic> json) {
    return EngineData(
      primaryEngineCurrentHMR: json['PrimaryEngineCurrentHMR'],
      primaryEngineCurrentKMR: json['PrimaryEngineCurrentKMR'],
      primaryEngineRate: json['PrimaryEngineRate'] ?? '0.0',
      secondaryEngineCurrentHMR: json['SecondaryEngineCurrentHMR'],
      secondaryEngineRate: json['SecondaryEngineRate'] ?? '0.0',
      latestDate: json['LatestDate'],
      isPrimaryEngine: json['IsPrimaryEngine'] ?? 'False',
      isSecondaryEngine: json['IsSecondaryEngine'] ?? 'False',
      usedPeHMR: json['UsedPE_HMR'] ?? '0.0',
      usedPeKMR: json['UsedPE_KMR'] ?? '0.0',
      usedSeHMR: json['UsedSE_HMR'] ?? '0.0',
    );
  }
}

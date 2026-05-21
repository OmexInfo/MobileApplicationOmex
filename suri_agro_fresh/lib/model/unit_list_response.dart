class UnitData {
  final String unitCode;
  final String unitName;
  final String unitId;

  UnitData({required this.unitCode, required this.unitName, required this.unitId});

  factory UnitData.fromJson(Map<String, dynamic> json) {
    return UnitData(unitCode: json['unitCode'] ?? '', unitName: json['unitName'] ?? '', unitId: json['unitId'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'unitCode': unitCode, 'unitName': unitName, 'unitId': unitId};
  }
}

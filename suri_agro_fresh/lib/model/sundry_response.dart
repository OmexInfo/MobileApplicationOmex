class SundryResponse {
  final int statusCode;
  final String status;
  final String message;
  final List<SundryItem> data;

  SundryResponse({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory SundryResponse.fromJson(Map<String, dynamic> json) {
    return SundryResponse(
      statusCode: json['statusCode'] ?? 0,
      status: json['status'] ?? '',
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => SundryItem.fromJson(e as Map<String, dynamic>))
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

class SundryItem {
  final String accountType;
  final int accountTypeId;
  final int expenseAccount;
  final String expenseAccountName;
  final String expenseAccountType;
  final int sundryMappingId;
  final String sundryType;
  final String sundryRateType;
  final double rate;
  final String calculatedOn;
  final bool ledgerMapping;
  final bool tdsApplicable;

  SundryItem({
    required this.accountType,
    required this.accountTypeId,
    required this.expenseAccount,
    required this.expenseAccountName,
    required this.expenseAccountType,
    required this.sundryMappingId,
    required this.sundryType,
    required this.sundryRateType,
    required this.rate,
    required this.calculatedOn,
    required this.ledgerMapping,
    required this.tdsApplicable,
  });

  factory SundryItem.fromJson(Map<String, dynamic> json) {
    return SundryItem(
      accountType: json['accountType'] ?? '',
      accountTypeId: json['accountTypeId'] ?? 0,
      expenseAccount: json['expenseAccount'] ?? 0,
      expenseAccountName: json['expenseAccountName'] ?? '',
      expenseAccountType: json['expenseAccountType'] ?? '',
      sundryMappingId: json['sundryMappingId'] ?? 0,
      sundryType: json['sundryType'] ?? '',
      sundryRateType: json['sundryRateType'] ?? '',
      rate: json['rate'] != null ? (json['rate'] as num).toDouble() : 0.0,
      calculatedOn: json['calculatedOn'] ?? '',
      ledgerMapping: json['ledgerMapping'] ?? false,
      tdsApplicable: json['tdsApplicable'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountType': accountType,
      'accountTypeId': accountTypeId,
      'expenseAccount': expenseAccount,
      'expenseAccountName': expenseAccountName,
      'expenseAccountType': expenseAccountType,
      'sundryMappingId': sundryMappingId,
      'sundryType': sundryType,
      'sundryRateType': sundryRateType,
      'rate': rate,
      'calculatedOn': calculatedOn,
      'ledgerMapping': ledgerMapping,
      'tdsApplicable': tdsApplicable,
    };
  }
}

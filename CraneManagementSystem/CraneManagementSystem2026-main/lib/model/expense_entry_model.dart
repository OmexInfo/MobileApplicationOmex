class ExpenseEntryResponseModel {
  final int statusCode;
  final int totalPages;
  final String status;
  final String message;
  final List<ExpenseEntryData>? data;
  final String totalAdvanceBalance;
  final String remainingAdvanceBalance;

  ExpenseEntryResponseModel({
    required this.statusCode,
    required this.totalPages,
    required this.status,
    required this.message,
    required this.data,
    required this.totalAdvanceBalance,
    required this.remainingAdvanceBalance,
  });

  factory ExpenseEntryResponseModel.fromJson(Map<String, dynamic> json, String key) {
    return ExpenseEntryResponseModel(
      statusCode: json['StatusCode'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      status: json['Status'] ?? '',
      message: json['Message'] ?? '',
      data: (json[key] as List<dynamic>?)?.map((item) => ExpenseEntryData.fromJson(item)).toList() ?? [],
      totalAdvanceBalance: json['TotalAdvanceBalance'] ?? '',
      remainingAdvanceBalance: json['RemainingAdvanceBalance'] ?? '',
    );
  }
}

class ExpenseEntryData {
  final String expenseEntryID;
  final String expenseEntryPrefix;
  final String expenseEntryNo;
  final String siteID;
  final String craneID;
  final String expenseEntryDate;
  final String remarks;
  String isApproved = "false";
  final String isFinished;
  final String approveRemarks;
  final String unApproveRemarks;
  final String? approvedDate;
  final String flagDeleted;
  final String createdBy;
  final String createdByUsername;
  final String createdDate;
  final String updatedBy;
  final String? updatedDate;
  final String siteName;
  final String craneRegistrationNumber;
  final String? userID;
  final String? financialYear;
  final String? yearID;
  final String? netAmount;
  final String? needtoHideOperation;

  ExpenseEntryData({
    required this.expenseEntryID,
    required this.expenseEntryPrefix,
    required this.expenseEntryNo,
    required this.siteID,
    required this.craneID,
    required this.expenseEntryDate,
    required this.remarks,
    required this.isApproved,
    required this.isFinished,
    required this.approveRemarks,
    required this.unApproveRemarks,
    this.approvedDate,
    required this.flagDeleted,
    required this.createdBy,
    required this.createdByUsername,
    required this.createdDate,
    required this.updatedBy,
    this.updatedDate,
    required this.siteName,
    required this.craneRegistrationNumber,
    this.userID,
    this.financialYear,
    this.yearID,
    this.netAmount,
    this.needtoHideOperation,
  });

  factory ExpenseEntryData.fromJson(Map<String, dynamic> json) {
    return ExpenseEntryData(
      expenseEntryID: json['ExpenseEntryID'] ?? '',
      expenseEntryPrefix: json['ExpenseEntryPrefix'] ?? '',
      expenseEntryNo: json['ExpenseEntryNo'] ?? '',
      siteID: json['SiteID'] ?? '',
      craneID: json['CraneID'] ?? '',
      expenseEntryDate: json['ExpenseEntryDate'] ?? '',
      remarks: json['Remarks'] ?? '',
      isApproved: json['IsApproved'] ?? '',
      isFinished: json['IsFinished'] ?? '',
      approveRemarks: json['ApproveRemarks'] ?? '',
      unApproveRemarks: json['UnApproveRemarks'] ?? '',
      approvedDate: json['ApprovedDate'],
      flagDeleted: json['FlagDeleted'] ?? '',
      createdBy: json['CreatedBy'] ?? '',
      createdByUsername: json['CreatedByUsername'] ?? '',
      createdDate: json['CreatedDate'] ?? '',
      updatedBy: json['UpdatedBy'] ?? '',
      updatedDate: json['UpdatedDate'],
      siteName: json['SiteName'] ?? '',
      craneRegistrationNumber: json['CraneRegistrationNumber'] ?? '',
      userID: json['UserID'],
      financialYear: json['FinancialYear'],
      yearID: json['YearID'],
      netAmount: json['NetAmount'],
      needtoHideOperation: json['NeedtoHideOperation'],
    );
  }
}

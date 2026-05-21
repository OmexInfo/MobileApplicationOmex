class AdvanceRequestResponse {
  final int statusCode;
  final String status;
  final String message;
  final List<AdvanceRequestData> data;

  AdvanceRequestResponse({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory AdvanceRequestResponse.fromJson(Map<String, dynamic> json) {
    return AdvanceRequestResponse(
      statusCode: json['StatusCode'],
      status: json['Status'],
      message: json['Message'],
      data: (json['data'] as List).map((item) => AdvanceRequestData.fromJson(item)).toList(),
    );
  }
}

class AdvanceRequestData {
  final String? advanceRequestID;
  final String? advanceRequestPrefix;
  final String? advanceRequestNo;
  final String? siteID;
  final String? craneID;
  final String? advanceRequestDate;
  final String? uploadDocument;
  final String? remarks;
  final String? createdBy;
  final String? createdDate;
  final String? updatedBy;
  final String? updatedDate;
  final String? siteName;
  final String? craneRegistrationNumber;
  final String? isApproved;
  final String? approveRemarks;
  final String? unApproveRemarks;
  final String? approvedDate;
  final String? unpaidBalance;
  final String? totalAdvanceRequestAmount;
  final String? totalAdvanceAmount;

  AdvanceRequestData({
    this.advanceRequestID,
    this.advanceRequestPrefix,
    this.advanceRequestNo,
    this.siteID,
    this.craneID,
    this.advanceRequestDate,
    this.uploadDocument,
    this.remarks,
    this.createdBy,
    this.createdDate,
    this.updatedBy,
    this.updatedDate,
    this.siteName,
    this.craneRegistrationNumber,
    this.isApproved,
    this.approveRemarks,
    this.unApproveRemarks,
    this.approvedDate,
    this.unpaidBalance,
    this.totalAdvanceRequestAmount,
    this.totalAdvanceAmount,
  });

  factory AdvanceRequestData.fromJson(Map<String, dynamic> json) {
    return AdvanceRequestData(
      advanceRequestID: json['AdvanceRequestID'],
      advanceRequestPrefix: json['AdvanceRequestPrefix'],
      advanceRequestNo: json['AdvanceRequestNo'],
      siteID: json['SiteID'],
      craneID: json['CraneID'],
      advanceRequestDate: json['AdvanceRequestDate'],
      uploadDocument: json['UploadDocument'],
      remarks: json['Remarks'],
      createdBy: json['CreatedBy'],
      createdDate: json['CreatedDate'],
      updatedBy: json['UpdatedBy'],
      updatedDate: json['UpdatedDate'],
      siteName: json['SiteName'],
      craneRegistrationNumber: json['CraneRegistrationNumber'],
      isApproved: json['IsApproved'],
      approveRemarks: json['ApproveRemarks'],
      unApproveRemarks: json['UnApproveRemarks'],
      approvedDate: json['ApprovedDate'],
      unpaidBalance: json['UnpaidBalance'],
      totalAdvanceRequestAmount: json['TotalAdvanceRequestAmount'],
      totalAdvanceAmount: json['TotalAdvanceAmount'],
    );
  }
}

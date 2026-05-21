class MobilizationResponseModel {
  int? statusCode;
  String? status;
  int? pageSize;
  int? currentPage;
  int? totalRecords;
  int? totalPages;
  String? message;
  List<MobilizationData>? data;

  MobilizationResponseModel({
    this.statusCode,
    this.status,
    this.pageSize,
    this.currentPage,
    this.totalRecords,
    this.totalPages,
    this.message,
    this.data,
  });

  factory MobilizationResponseModel.fromJson(Map<String, dynamic> json) {
    return MobilizationResponseModel(
      statusCode: json['StatusCode'],
      status: json['Status'],
      pageSize: json['Pagesize'],
      currentPage: json['CurrentPage'],
      totalRecords: json['totalRecords'],
      totalPages: json['totalPages'],
      message: json['Message'],
      data: (json['data'] as List).map((item) => MobilizationData.fromJson(item)).toList(),
    );
  }
}

class MobilizationData {
  String? mobilizationID;
  String? mstrCraneID;
  String? craneRegistrationNumber;
  String? mstrFromSiteID;
  String? mstrFromSiteName;
  String? mstrToSiteID;
  String? mstrToSiteName;
  String? movementStartDate;
  String? movementEndDate;
  String? remarks;
  String? createdBy;
  String? createdDate;
  String? flagDeleted;
  String? financialYear;
  String? financialYearID;
  String? mobilizationNo;
  String? mobilizationPrefix;
  String? receiveRemarks;
  String? isReceived;
  String? image;
  String? userName;
  String? deliveryChallanUpload;
  String? deliveryChallanUploadImg;
  String? imageExt;
  String? isEditDeleteTrue;
  String? isTransferAccess;

  MobilizationData({
    this.mobilizationID,
    this.mstrCraneID,
    this.craneRegistrationNumber,
    this.mstrFromSiteID,
    this.mstrFromSiteName,
    this.mstrToSiteID,
    this.mstrToSiteName,
    this.movementStartDate,
    this.movementEndDate,
    this.remarks,
    this.createdBy,
    this.createdDate,
    this.flagDeleted,
    this.financialYear,
    this.financialYearID,
    this.mobilizationNo,
    this.mobilizationPrefix,
    this.receiveRemarks,
    this.isReceived,
    this.image,
    this.userName,
    this.deliveryChallanUpload,
    this.deliveryChallanUploadImg,
    this.imageExt,
    this.isEditDeleteTrue,
    this.isTransferAccess,
  });

  factory MobilizationData.fromJson(Map<String, dynamic> json) {
    return MobilizationData(
      mobilizationID: json['MobilizationID'],
      mstrCraneID: json['MstrCraneID'],
      craneRegistrationNumber: json['CraneRegistrationNumber'],
      mstrFromSiteID: json['MstrFromSiteID'],
      mstrFromSiteName: json['MstrFromSiteName'],
      mstrToSiteID: json['MstrToSiteID'],
      mstrToSiteName: json['MstrToSiteName'],
      movementStartDate: json['MovementStartDate'],
      movementEndDate: json['MovementEndDate'],
      remarks: json['Remarks'] ?? '',
      createdBy: json['Createdby'],
      createdDate: json['CreatedDate'],
      flagDeleted: json['Flagdeleted'],
      financialYear: json['FinancialYear'],
      financialYearID: json['FinancialYearID'],
      mobilizationNo: json['MobilizationNo'],
      mobilizationPrefix: json['MobilizationPrefix'],
      receiveRemarks: json['ReceiveRemarks'],
      isReceived: json['IsReceived'],
      image: json['Image'] ?? '',
      userName: json['UserName'],
      deliveryChallanUpload: json['DeliveryChallanUpload'] ?? '',
      deliveryChallanUploadImg: json['DeliveryChallanUploadImg'],
      imageExt: json['ImageExt'],
      isEditDeleteTrue: json['IsEditDeletetrue'],
      isTransferAccess: json['IsTransferAccess'],
    );
  }
}

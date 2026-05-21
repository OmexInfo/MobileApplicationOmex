class CraneActivityListModel {
  final String? craneActivityID;
  final String? craneActivityNo;
  final String? craneActivityPrefix;
  final String? mstrCraneID;
  final String? craneRegistrationNumber;
  final String? newDate;
  final String? primaryEngineHMR;
  final String? primaryEngineKMR;
  final String? secondaryEngineHMR;
  final String? date;
  final String? remarks;
  final String? prevTime;
  final String? activityDate;
  final String? flagDeleted;
  final String? createdBy;
  final String? createdDate;
  final String? updatedBy;
  final String? updatedDate;
  final String? financialYear;
  final String? yearID;
  final String? mstrSiteName;
  final String? mstrSiteID;
  final String? primaryEngineCurrentHMR;
  final String? primaryEngineCurrentKMR;
  final String? secondaryEngineCurrentHMR;
  final String? prevPrimaryEngineHMR;
  final String? prevPrimaryEngineKMR;
  final String? prevSecondaryEngineHMR;
  final String? userID;
  final String? userName;
  final String? image;
  final String? dayWiseEditAccess;
  final String? caIsPrimaryEngine;
  final String? caIsSecondaryEngine;
  final String? activityDateOnly;
  final String? isEditOrDelete;

  CraneActivityListModel({
    this.craneActivityID,
    this.craneActivityNo,
    this.craneActivityPrefix,
    this.mstrCraneID,
    this.craneRegistrationNumber,
    this.newDate,
    this.primaryEngineHMR,
    this.primaryEngineKMR,
    this.secondaryEngineHMR,
    this.date,
   this.remarks,
   this.prevTime,
   this.activityDate,
   this.flagDeleted,
   this.createdBy,
   this.createdDate,
   this.updatedBy,
   this.updatedDate,
   this.financialYear,
   this.yearID,
   this.mstrSiteName,
   this.mstrSiteID,
   this.primaryEngineCurrentHMR,
   this.primaryEngineCurrentKMR,
   this.secondaryEngineCurrentHMR,
   this.prevPrimaryEngineHMR,
   this.prevPrimaryEngineKMR,
   this.prevSecondaryEngineHMR,
   this.userID,
    this.userName,
    this.image,
    this.dayWiseEditAccess,
    this.caIsPrimaryEngine,
    this.caIsSecondaryEngine,
    this.activityDateOnly,
    this.isEditOrDelete,
  });

  // Factory method to convert JSON to POJO
  factory CraneActivityListModel.fromJson(Map<String, dynamic> json) {
    return CraneActivityListModel(
        craneActivityID: json['CraneActivityID']?.toString() ?? '',
        craneActivityNo: json['CraneActivityNo']?.toString() ?? '',
        craneActivityPrefix: json['CraneActivityPrefix']?.toString() ?? '',
        mstrCraneID: json['MstrCraneID']?.toString() ?? '',
        craneRegistrationNumber: json['CraneRegistrationNumber']?.toString() ?? '',
        newDate: json['NewDate']?.toString() ?? '',
        primaryEngineHMR: json['PrimaryEngineHMR']?.toString() ?? '',
        primaryEngineKMR: json['PrimaryEngineKMR']?.toString() ?? '',
        secondaryEngineHMR: json['SecondaryEngineHMR']?.toString() ?? '',
        date: json['Date']?.toString() ?? '',
        remarks: json['Remarks']?.toString() ?? '',
        prevTime: json['PrevTime']?.toString() ?? '',
        activityDate: json['ActivityDate']?.toString() ?? '',
        flagDeleted: json['Flagdeleted']?.toString() ?? '',
        createdBy: json['Createdby']?.toString() ?? '',
        createdDate: json['CreatedDate']?.toString() ?? '',
        updatedBy: json['UpdatedBy']?.toString() ?? '',
        updatedDate: json['UpdatedDate']?.toString() ?? '',
        financialYear: json['FinancialYear']?.toString() ?? '',
        yearID: json['YearID']?.toString() ?? '',
        mstrSiteName: json['MstrSiteName']?.toString() ?? '',
        mstrSiteID: json['MstrSiteID']?.toString() ?? '',
        primaryEngineCurrentHMR: json['PrimaryEngineCurrentHMR']?.toString() ?? '',
        primaryEngineCurrentKMR: json['PrimaryEngineCurrentKMR']?.toString() ?? '',
        secondaryEngineCurrentHMR: json['SecondaryEngineCurrentHMR']?.toString() ?? '',
        prevPrimaryEngineHMR: json['PrevPrimaryEngineHMR']?.toString() ?? '',
        prevPrimaryEngineKMR: json['PrevPrimaryEngineKMR']?.toString() ?? '',
        prevSecondaryEngineHMR: json['PrevSecondaryEngineHMR']?.toString() ?? '',
        userID: json['UserID']?.toString() ?? '',
        userName: json['UserName']?.toString() ?? '',
        image: json['Image']?.toString() ?? '',
        dayWiseEditAccess: json['DayWiseEditAccess']?.toString() ?? '',
        caIsPrimaryEngine: json['CAIsPrimaryEngine']?.toString() ?? '',
        caIsSecondaryEngine: json['CAIsSecondaryEngine']?.toString() ?? '',
        activityDateOnly: json['ActivityDateOnly']?.toString() ?? '',
        isEditOrDelete: json['IsEditOrDelete']?.toString() ?? '');
  }
}

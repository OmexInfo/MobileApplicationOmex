class ConsumptionData {
  String? consumptionPrefix;
  String? consumptionNo;
  String? consumptionID;
  String? mstrCraneID;
  String? craneRegistrationNumber;
  String? clientOrOwn;
  String? dateOfConsumption;
  String? dateOfConsumptionOnly;
  String? mstrItemGroupID;
  String? mstrItemGroupName;
  String? mstrItemID;
  String? mstrItemName;
  String? mstrUOMID;
  String? mstrUomCode;
  String? fuelDate;
  String? prevTime;
  String? remarks;
  String? userID;
  String? userName;
  String? createdDate;
  String? flagDeleted;
  String? financialYear;
  String? mstrSiteID;
  String? mstrSiteName;
  String? image;
  String? dayWiseEditAccess;
  String? consumptionTypeID;
  String? consumptionName;
  String? feedInType;
  String? primaryEngineCurrentHMR;
  String? primaryEngineCurrentKMR;
  String? primaryEngineUOMID;
  String? primaryEngineUOMName;
  String? primaryEngineQty;
  String? primaryEngineRate;
  String? primaryEngineAmount;
  String? secondaryEngineCurrentHMR;
  String? secondaryEngineUOMID;
  String? secondaryEngineUOMName;
  String? secondaryEngineQty;
  String? secondaryEngineRate;
  String? secondaryEngineAmount;
  String? prevPrimaryEngineHMR;
  String? prevPrimaryEngineKMR;
  String? prevSecondaryEngineHMR;
  String? yearID;
  String? isPrimaryEngine;
  String? isSecondaryEngine;
  String? isEditOrDelete;

  ConsumptionData({
    this.consumptionPrefix,
    this.consumptionNo,
    this.consumptionID,
    this.mstrCraneID,
    this.craneRegistrationNumber,
    this.clientOrOwn,
    this.dateOfConsumption,
    this.dateOfConsumptionOnly,
    this.mstrItemGroupID,
    this.mstrItemGroupName,
    this.mstrItemID,
    this.mstrItemName,
    this.mstrUOMID,
    this.mstrUomCode,
    this.fuelDate,
    this.prevTime,
    this.remarks,
    this.userID,
    this.userName,
    this.createdDate,
    this.flagDeleted,
    this.financialYear,
    this.mstrSiteID,
    this.mstrSiteName,
    this.image,
    this.dayWiseEditAccess,
    this.consumptionTypeID,
    this.consumptionName,
    this.feedInType,
    this.primaryEngineCurrentHMR,
    this.primaryEngineCurrentKMR,
    this.primaryEngineUOMID,
    this.primaryEngineUOMName,
    this.primaryEngineQty,
    this.primaryEngineRate,
    this.primaryEngineAmount,
    this.secondaryEngineCurrentHMR,
    this.secondaryEngineUOMID,
    this.secondaryEngineUOMName,
    this.secondaryEngineQty,
    this.secondaryEngineRate,
    this.secondaryEngineAmount,
    this.prevPrimaryEngineHMR,
    this.prevPrimaryEngineKMR,
    this.prevSecondaryEngineHMR,
    this.yearID,
    this.isPrimaryEngine,
    this.isSecondaryEngine,
    this.isEditOrDelete,
  });

  factory ConsumptionData.fromJson(Map<String, dynamic> json) {
    return ConsumptionData(
      consumptionPrefix: json['ConsumptionPrefix'],
      consumptionNo: json['ConsumptionNo'],
      consumptionID: json['ConsumptionID'],
      mstrCraneID: json['MstrCraneID'],
      craneRegistrationNumber: json['CraneRegistrationNumber'],
      clientOrOwn: json['ClientOrOwn'],
      dateOfConsumption: json['DateOfConsumption'],
      dateOfConsumptionOnly: json['DateOfConsumptionOnly'],
      mstrItemGroupID: json['MstrItemGroupID'],
      mstrItemGroupName: json['MstrItemGroupName'],
      mstrItemID: json['MstrItemID'],
      mstrItemName: json['MstrItemName'],
      mstrUOMID: json['MstrUOMID'],
      mstrUomCode: json['MstrUomCode'],
      fuelDate: json['FuelDate'],
      prevTime: json['PrevTime'],
      remarks: json['Remarks'],
      userID: json['UserID'],
      userName: json['UserName'],
      createdDate: json['CreatedDate'],
      flagDeleted: json['Flagdeleted'],
      financialYear: json['FinancialYear'],
      mstrSiteID: json['MstrSiteID'],
      mstrSiteName: json['MstrSiteName'],
      image: json['Image'],
      dayWiseEditAccess: json['DayWiseEditAccess'],
      consumptionTypeID: json['ConsumptionTypeID'],
      consumptionName: json['ConsumptionName'],
      feedInType: json['FeedInType'],
      primaryEngineCurrentHMR: json['PrimaryEngineCurrentHMR'],
      primaryEngineCurrentKMR: json['PrimaryEngineCurrentKMR'],
      primaryEngineUOMID: json['PrimaryEngineUOMID'],
      primaryEngineUOMName: json['PrimaryEngineUOMName'],
      primaryEngineQty: json['PrimaryEngineQty'],
      primaryEngineRate: json['PrimaryEngineRate'],
      primaryEngineAmount: json['PrimaryEngineAmount'],
      secondaryEngineCurrentHMR: json['SecondaryEngineCurrentHMR'],
      secondaryEngineUOMID: json['SecondaryEngineUOMID'],
      secondaryEngineUOMName: json['SecondaryEngineUOMName'],
      secondaryEngineQty: json['SecondaryEngineQty'],
      secondaryEngineRate: json['SecondaryEngineRate'],
      secondaryEngineAmount: json['SecondaryEngineAmount'],
      prevPrimaryEngineHMR: json['PrevPrimaryEngineHMR'],
      prevPrimaryEngineKMR: json['PrevPrimaryEngineKMR'],
      prevSecondaryEngineHMR: json['PrevSecondaryEngineHMR'],
      yearID: json['YearID'],
      isPrimaryEngine: json['IsPrimaryEngine'],
      isSecondaryEngine: json['IsSecondaryEngine'],
      isEditOrDelete: json['IsEditOrDelete'],
    );
  }
}

class CraneQueryResponseModel {
  int statusCode;
  String status;
  String message;
  List<CraneQueryData> data;

  CraneQueryResponseModel({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory CraneQueryResponseModel.fromJson(Map<String, dynamic> json) {
    return CraneQueryResponseModel(
      statusCode: json['StatusCode'],
      status: json['Status'],
      message: json['Message'],
      data: (json['data'] as List).map((item) => CraneQueryData.fromJson(item)).toList(),
    );
  }

}

class CraneQueryData {
  String? sitename;
  String? siteAddress1;
  String? siteAddress2;
  String? siteIncharge;
  String? supervisor;
  String? operator;
  String? helper;
  String? craneCategoryID;
  String? craneCategoryName;
  String? craneRegistrationNumber;
  String? mstrCraneID;
  String? manufacturerName;
  String? name;
  String? image;
  String? model;
  String? typeOfOwnership;
  String? poOrHiredDate;
  String? serialNo;
  String? chassisNo;
  String? yearOfManufacturing;
  String? capacity;
  String? statusDesc;
  bool isActive = false;
  String? inactiveReason;
  bool? isUpperEngine;
  bool? isAuxillaryEngine;
  String? upperEngineManufacturerName;
  String? upperEngineModel;
  String? upperEngineSerialNo;
  String? upperEngineNoOfCylinder;
  String? upperEngineOpeningHMR;
  String? upperEngineOpeningKMR;
  String? upperEngineStandardLPH;
  String? upperEngineStandardLPK;
  String? upperEngineLastHMR;
  String? upperEngineLastKMR;
  String? auxillaryEngineManufacturerName;
  String? auxillaryEngineModel;
  String? auxillaryEngineSerialNo;
  String? auxillaryEngineNoOfCylinder;
  String? auxillaryEngineOpeningHMR;
  String? auxillaryEngineStandardLPH;
  String? auxillaryEngineLastHMR;
  String? loadCapacity;
  String? mainBoomLength;
  String? luffingBoomLength;
  String? totalBoomLength;
  String? boomSectionsQty;
  String? wireRopeMake;
  String? wireRopeCapacity;
  String? wireRopeLength;
  String? counterweightQty;
  String? counterweightWeight;
  String? outriggerSpan;
  String? totalAxles;
  String? driveAxles;
  String? steeringAxles;
  String? tyreSize;
  String? transmissionManufacturer;
  String? transmissionModel;
  String? transmissionSerialNo;
  String? breakdownSince;
  String? activeTicketNo;
  String? ticketRaisedBy;
  String? ticketRaisedDate;
  String? expectedResolutionDate;

  CraneQueryData({
    this.sitename,
    this.siteAddress1,
    this.siteAddress2,
    this.siteIncharge,
    this.supervisor,
    this.operator,
    this.helper,
    this.craneCategoryID,
    this.craneCategoryName,
    this.craneRegistrationNumber,
    this.mstrCraneID,
    this.manufacturerName,
    this.name,
    this.image,
    this.model,
    this.typeOfOwnership,
    this.poOrHiredDate,
    this.serialNo,
    this.chassisNo,
    this.yearOfManufacturing,
    this.capacity,
    this.statusDesc,
    this.isActive = false,
    this.inactiveReason,
    this.isUpperEngine,
    this.isAuxillaryEngine,
    this.upperEngineManufacturerName,
    this.upperEngineModel,
    this.upperEngineSerialNo,
    this.upperEngineNoOfCylinder,
    this.upperEngineOpeningHMR,
    this.upperEngineOpeningKMR,
    this.upperEngineStandardLPH,
    this.upperEngineStandardLPK,
    this.upperEngineLastHMR,
    this.upperEngineLastKMR,
    this.auxillaryEngineManufacturerName,
    this.auxillaryEngineModel,
    this.auxillaryEngineSerialNo,
    this.auxillaryEngineNoOfCylinder,
    this.auxillaryEngineOpeningHMR,
    this.auxillaryEngineStandardLPH,
    this.auxillaryEngineLastHMR,
    this.loadCapacity,
    this.mainBoomLength,
    this.luffingBoomLength,
    this.totalBoomLength,
    this.boomSectionsQty,
    this.wireRopeMake,
    this.wireRopeCapacity,
    this.wireRopeLength,
    this.counterweightQty,
    this.counterweightWeight,
    this.outriggerSpan,
    this.totalAxles,
    this.driveAxles,
    this.steeringAxles,
    this.tyreSize,
    this.transmissionManufacturer,
    this.transmissionModel,
    this.transmissionSerialNo,
    this.breakdownSince,
    this.activeTicketNo,
    this.ticketRaisedBy,
    this.ticketRaisedDate,
    this.expectedResolutionDate,
  });

  factory CraneQueryData.fromJson(Map<String, dynamic> json) {
    return CraneQueryData(
      sitename: json['Sitename'],
      siteAddress1: json['SiteAddress1'],
      siteAddress2: json['SiteAddress2'],
      siteIncharge: json['SiteIncharge'],
      supervisor: json['Supervisor'] ?? '',
      operator: json['Operator'] ?? '',
      helper: json['Helper'],
      craneCategoryID: json['CraneCategoryID'],
      craneCategoryName: json['CraneCategoryName'],
      craneRegistrationNumber: json['CraneRegistrationNumber'],
      mstrCraneID: json['MstrCraneID'],
      manufacturerName: json['ManufacturerName'],
      name: json['Name'],
      image: json['Image'],
      model: json['Model'],
      typeOfOwnership: json['TypeOfOwnerShip'],
      poOrHiredDate: json['POOrHiredDate'],
      serialNo: json['SerialNo'],
      chassisNo: json['ChassisNo'],
      yearOfManufacturing: json['YearOfManufecturing'],
      capacity: json['Capacity'],
      statusDesc: json['StatusDesc'],
      isActive: json['IsActive'] == 'True',
      inactiveReason: json['InActiveReason'],
      isUpperEngine: json['IsUpperEngine'] == 'True',
      isAuxillaryEngine: json['IsAuxillaryEngine'] == 'True',
      upperEngineManufacturerName: json['UpperEngineManufacturerName'],
      upperEngineModel: json['UpperEngineModel'],
      upperEngineSerialNo: json['UpperEngineSerialNo'],
      upperEngineNoOfCylinder: json['UpperEngineNoOfCylinder'],
      upperEngineOpeningHMR: json['UpperEngineOpeningHMR'],
      upperEngineOpeningKMR: json['UpperEngineOpeningKMR'],
      upperEngineStandardLPH: json['UpperEngineStandardLPH'],
      upperEngineStandardLPK: json['UpperEngineStandardLPK'],
      upperEngineLastHMR: json['UpperEngineLastHMR'],
      upperEngineLastKMR: json['UpperEngineLastKMR'],
      auxillaryEngineManufacturerName: json['AuxillaryEngineManufacturerName'],
      auxillaryEngineModel: json['AuxillaryEngineModel'],
      auxillaryEngineSerialNo: json['AuxillaryEngineSerialNo'],
      auxillaryEngineNoOfCylinder: json['AuxillaryEngineNoOfCylinder'],
      auxillaryEngineOpeningHMR: json['AuxillaryEngineOpeningHMR'],
      auxillaryEngineStandardLPH: json['AuxillaryEngineStandardLPH'],
      auxillaryEngineLastHMR: json['AuxillaryEngineLastHMR'],
      loadCapacity: json['LoadCapacity'],
      mainBoomLength: json['MainBoomLength'],
      luffingBoomLength: json['LuffingBoomLength'],
      totalBoomLength: json['TotalBoomLength'],
      boomSectionsQty: json['BoomSectionsQty'],
      wireRopeMake: json['WireRopeMake'],
      wireRopeCapacity: json['WireRopeCapacity'],
      wireRopeLength: json['WireRopeLength'],
      counterweightQty: json['CounterweightQty'],
      counterweightWeight: json['CounterweightWeight'],
      outriggerSpan: json['OutriggerSpan'],
      totalAxles: json['TotalAxles'],
      driveAxles: json['DriveAxles'],
      steeringAxles: json['SteeringAxles'],
      tyreSize: json['TyreSize'],
      transmissionManufacturer: json['TransmissionManufacturer'],
      transmissionModel: json['TransmissionModel'],
      transmissionSerialNo: json['TransmissionSerialNo'],
      breakdownSince: json['BreakdownSince'],
      activeTicketNo: json['ActiveTicketno'],
      ticketRaisedBy: json['TicketRaisedBy'],
      ticketRaisedDate: json['TicketRaisedDate'],
      expectedResolutionDate: json['ExpectedResolutionDate'],
    );
  }
}

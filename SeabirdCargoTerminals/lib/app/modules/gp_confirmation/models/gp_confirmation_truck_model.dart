class GPConfirmationTruckDetails {
  int statusCode;
  String status;
  String message;
  TruckDataResponse data;

  GPConfirmationTruckDetails({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory GPConfirmationTruckDetails.fromJson(Map<String, dynamic> json) {
    return GPConfirmationTruckDetails(
      statusCode: json['statuscode'] ?? 0,
      status: json['status'] ?? '',
      message: json['message'] ?? '',
      data: TruckDataResponse.fromJson(json['data'] ?? {}),
    );
  }
}

class TruckDataResponse {
  List<TruckData> truckData;
  List<ContainerData> contData;
  String columnHide;

  TruckDataResponse({
    required this.truckData,
    required this.contData,
    required this.columnHide,
  });

  factory TruckDataResponse.fromJson(Map<String, dynamic> json) {
    return TruckDataResponse(
      truckData: (json['truckdata'] as List?)?.map((e) => TruckData.fromJson(e)).toList() ?? [],
      contData: (json['contdata'] as List?)?.map((e) => ContainerData.fromJson(e)).toList() ?? [],
      columnHide: json['column_hide'] ?? '',
    );
  }
}

class TruckData {
  String truckNo;
  String gatePassDate;
  String transporter;
  String driverName;
  String licenceNumber;
  String fromLocation;
  String billingParty;
  String cargoDesc;
  String toLocation;
  String remarks;
  String cycle;
  String category;
  String type;

  TruckData({
    required this.truckNo,
    required this.gatePassDate,
    required this.transporter,
    required this.driverName,
    required this.licenceNumber,
    required this.fromLocation,
    required this.billingParty,
    required this.cargoDesc,
    required this.toLocation,
    required this.remarks,
    required this.cycle,
    required this.category,
    required this.type,
  });

  factory TruckData.fromJson(Map<String, dynamic> json) {
    return TruckData(
      truckNo: json['truck_no'] ?? '',
      gatePassDate: json['gatepass_date'] ?? '',
      transporter: json['transporter'] ?? '',
      driverName: json['driver_name'] ?? '',
      licenceNumber: json['licence_number'] ?? '',
      fromLocation: json['from_location'] ?? '',
      billingParty: json['billing_party'] ?? '',
      cargoDesc: json['cargo_desc'] ?? '',
      toLocation: json['to_location'] ?? '',
      remarks: json['remarks'] ?? '',
      cycle: json['cycle'] ?? '',
      category: json['category'] ?? '',
      type: json['type'] ?? '',
    );
  }
}

class ContainerData {
  String containerNo;
  String size;
  String type;
  String cargoType;
  String billingParty;
  String cargo;

  ContainerData({
    required this.containerNo,
    required this.size,
    required this.type,
    required this.cargoType,
    required this.billingParty,
    required this.cargo,
  });

  factory ContainerData.fromJson(Map<String, dynamic> json) {
    return ContainerData(
      containerNo: json['container_no'] ?? '',
      size: json['size'] ?? '',
      type: json['type'] ?? '',
      cargoType: json['cargo_type'] ?? '',
      billingParty: json['billing_party'] ?? '',
      cargo: json['cargo'] ?? '',
    );
  }
}

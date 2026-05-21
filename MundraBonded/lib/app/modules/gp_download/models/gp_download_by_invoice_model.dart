class GatePassByInvoiceModel {
  final int statusCode;
  final String status;
  final String message;
  final List<GpDownloadByInvoiceData> data;

  GatePassByInvoiceModel({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory GatePassByInvoiceModel.fromJson(Map<String, dynamic> json) {
    return GatePassByInvoiceModel(
      statusCode: json['statuscode'],
      status: json['status'],
      message: json['message'],
      data: (json['data'] as List?)?.map((item) => GpDownloadByInvoiceData.fromJson(item)).toList() ?? [],
    );
  }
}

class GpDownloadByInvoiceData {
  final String truckNo;
  final String transporter;
  final String driver;
  final String licenceNo;
  final String mobileNo;
  final String gatePassDate;
  final String gatePassPrintPath;

  GpDownloadByInvoiceData({
    required this.truckNo,
    required this.transporter,
    required this.driver,
    required this.licenceNo,
    required this.mobileNo,
    required this.gatePassDate,
    required this.gatePassPrintPath,
  });

  factory GpDownloadByInvoiceData.fromJson(Map<String, dynamic> json) {
    return GpDownloadByInvoiceData(
      truckNo: json['truckno'],
      transporter: json['transporter'],
      driver: json['driver'],
      licenceNo: json['licenceno'],
      mobileNo: json['mobileno'],
      gatePassDate: json['gatepass_date'],
      gatePassPrintPath: json['gatepass_print_path'],
    );
  }
}

class GSTData {
  String vendorGSTIN;
  String gstType;
  String cgst;
  String sgst;
  String igst;
  bool isCGSTApplied;
  bool isSGSTApplied;
  bool isIGSTApplied;

  GSTData({
    this.vendorGSTIN = '', // Default to empty string
    this.gstType = '', // Default to empty string
    this.cgst = '', // Default to empty string
    this.sgst = '', // Default to empty string
    this.igst = '', // Default to empty string
    this.isCGSTApplied = false, // Default to false
    this.isSGSTApplied = false, // Default to false
    this.isIGSTApplied = false, // Default to false
  });

  factory GSTData.fromJson(Map<String, dynamic> json) {
    return GSTData(
      vendorGSTIN: json['VendorGSTIN'] ?? '',
      // Handle null
      gstType: json['GSTType'] ?? '',
      // Handle null
      cgst: json['CGST'] ?? '',
      // Handle null
      sgst: json['SGST'] ?? '',
      // Handle null
      igst: json['IGST'] ?? '',
      // Handle null
      isCGSTApplied: json['IsCGSTApplied'] == "1",
      // Convert to boolean
      isSGSTApplied: json['IsSGSTApplied'] == "1",
      // Convert to boolean
      isIGSTApplied: json['IsIGSTApplied'] == "1", // Convert to boolean
    );
  }
}

class GstInfoResponseModel {
  int statusCode;
  String status;
  String message;
  List<GSTData> data;

  GstInfoResponseModel({
    this.statusCode = 0, // Default to 0
    this.status = '', // Default to empty string
    this.message = '', // Default to empty string
    this.data = const [], // Default to empty list
  });

  factory GstInfoResponseModel.fromJson(Map<String, dynamic> json) {
    return GstInfoResponseModel(
      statusCode: json['StatusCode'] ?? 0, // Handle null
      status: json['Status'] ?? '', // Handle null
      message: json['Message'] ?? '', // Handle null
      data: json['data'] != null
          ? List<GSTData>.from(json['data'].map((item) => GSTData.fromJson(item)))
          : [], // Handle null or empty list
    );
  }
}

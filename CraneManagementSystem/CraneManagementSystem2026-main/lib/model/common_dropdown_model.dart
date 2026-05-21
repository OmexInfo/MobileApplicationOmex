class CommonListResponseModel {
  int? statusCode;
  String? status;
  String? message;
  List<CommonDropdownData>? data;

  CommonListResponseModel({this.statusCode, this.status, this.message, this.data});

  factory CommonListResponseModel.fromJson(Map<String, dynamic> json) {
    return CommonListResponseModel(
      statusCode: json['StatusCode'],
      status: json['Status'],
      message: json['Message'],
      data: json['data'] != null ? (json['data'] as List).map((e) => CommonDropdownData.fromJson(e)).toList() : null,
    );
  }
}

class CommonDropdownData {
  String? text;
  String? value;

  CommonDropdownData({this.text, this.value});

  factory CommonDropdownData.fromJson(Map<String, dynamic> json) {
    return CommonDropdownData(
      text: json['Text'],
      value: json['value'],
    );
  }
}

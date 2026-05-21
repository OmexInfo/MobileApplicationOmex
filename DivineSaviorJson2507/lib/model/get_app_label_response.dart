class GetAppLabelResponse {
  final int statusCode;
  final String status;
  final String message;
  final List<AppLabel> data;

  GetAppLabelResponse({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory GetAppLabelResponse.fromJson(Map<String, dynamic> json) {
    return GetAppLabelResponse(
      statusCode: json['StatusCode'],
      status: json['Status'],
      message: json['Message'],
      data: (json['data'] as List<dynamic>)
          .map((e) => AppLabel.fromJson(e))
          .toList(),
    );
  }
}

class AppLabel {
  final String text;
  final String value;
  final String? doctorAddress;
  final String? username;
  final String? categoryId;

  AppLabel({
    required this.text,
    required this.value,
    this.doctorAddress,
    this.username,
    this.categoryId,
  });

  factory AppLabel.fromJson(Map<String, dynamic> json) {
    return AppLabel(
      text: json['Text'],
      value: json['value'],
      doctorAddress: json['DoctorAddress'],
      username: json['Username'],
      categoryId: json['CategoryID'],
    );
  }
}

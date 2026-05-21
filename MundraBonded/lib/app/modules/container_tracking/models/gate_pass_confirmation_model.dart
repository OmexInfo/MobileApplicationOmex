class GPConfirmationModel {
  final int statusCode;
  final String status;
  final String message;

  GPConfirmationModel({
    required this.statusCode,
    required this.status,
    required this.message,
  });

  factory GPConfirmationModel.fromJson(Map<String, dynamic> json) {
    return GPConfirmationModel(
      statusCode: json['statuscode'] ?? 0,
      status: json['status'] ?? '',
      message: json['message'] ?? '',
    );
  }
}

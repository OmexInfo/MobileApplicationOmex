class SimpleCommonResponse {
  final int statusCode;
  final String status;
  final String message;

  SimpleCommonResponse({
    required this.statusCode,
    required this.status,
    required this.message,
  });

  factory SimpleCommonResponse.fromJson(Map<String, dynamic> json) {
    return SimpleCommonResponse(
      statusCode: json['StatusCode'] ?? 0,
      status: json['Status'] ?? '',
      message: json['Message'] ?? '',
    );
  }
}

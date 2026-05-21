class LoginResponseModel {
  final int statusCode;
  final String status;
  final String message;
  final LoginData? data;

  LoginResponseModel({
    required this.statusCode,
    required this.status,
    required this.message,
    this.data,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      statusCode: json['statuscode'] ?? 0,
      status: json['status'] ?? '',
      message: json['message'] ?? '',
      data: json['data'] != null ? LoginData.fromJson(json['data']) : null,
    );
  }
}

class LoginData {
  final String token;
  final String customerID;
  final String expirationTime;
  final String customerType;
  final String fullName;
  final String userName;
  final String profilePath;
  final bool isSearchFromWeb;

  LoginData({
    required this.token,
    required this.customerID,
    required this.expirationTime,
    required this.customerType,
    required this.fullName,
    required this.userName,
    required this.profilePath,
    required this.isSearchFromWeb,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      token: json['token'] ?? '',
      customerID: json['customer_id']?.toString() ?? "",
      expirationTime: json['expiration_time']?.toString() ?? "",
      customerType: json['customer_type']?.toString() ?? "",
      fullName: json['full_name']?.toString() ?? "Test Admin",
      userName: json['user_name']?.toString() ?? "Test",
      profilePath: json['profile_path']?.toString() ?? "",
      isSearchFromWeb: json['is_search_from_web'] ?? false,
    );
  }
}

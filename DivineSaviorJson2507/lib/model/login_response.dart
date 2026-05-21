class LoginResponse {
  final int statusCode;
  final String status;
  final String message;
  final LoginData data;

  LoginResponse({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      statusCode: json['StatusCode'] ?? 0,
      status: json['Status'] ?? '',
      message: json['Message'] ?? '',
      data: LoginData.fromJson(json['data'] ?? {}),
    );
  }
}

class LoginData {
  final String token;
  final int id;
  final String userName;
  final String fullName;
  final int expirationTime;
  final bool isAdmin;
  final String roleName;
  final String imagePath;
  final String keyValue;
  final String category;

  LoginData({
    required this.token,
    required this.id,
    required this.userName,
    required this.fullName,
    required this.expirationTime,
    required this.isAdmin,
    required this.roleName,
    required this.imagePath,
    required this.keyValue,
    required this.category,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      token: json['token'] ?? '',
      id: json['Id'] ?? 0,
      userName: json['UserName'] ?? '',
      fullName: json['FullName'] ?? '',
      expirationTime: json['ExpirationTime'] ?? 0,
      isAdmin: (json['IsAdmin']?.toString().toLowerCase() == 'true'),
      roleName: json['RoleName'] ?? '',
      imagePath: json['ImagePath'] ?? '',
      keyValue: json['keyvalue'] ?? '',
      category: (json['Category'] ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'Id': id,
      'UserName': userName,
      'FullName': fullName,
      'ExpirationTime': expirationTime,
      'IsAdmin': isAdmin.toString(),
      'RoleName': roleName,
      'ImagePath': imagePath,
      'keyvalue': keyValue,
      'Category': category,
    };
  }
}

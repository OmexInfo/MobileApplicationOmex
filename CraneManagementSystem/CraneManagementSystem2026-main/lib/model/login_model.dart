class LoginResponse {
  int statusCode;
  String status;
  String message;
  LoginData data;

  LoginResponse({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      statusCode: json['StatusCode'],
      status: json['Status'],
      message: json['Message'],
      data: LoginData.fromJson(json['data']),
    );
  }
}

class LoginData {
  String? token;
  int? id;
  String? userName;
  String? fullName;
  int? expirationTime;
  String? isAdmin;
  String? mstrSiteName;
  int? mstrSiteID;
  int? companyID;
  String? isAccess;
  String? roleName;
  String? imagePath;
  String? keyValue;
  String? employeeID;
  String? is24Hour;

  LoginData({
    this.token,
    this.id,
    this.userName,
    this.fullName,
    this.expirationTime,
    this.isAdmin,
    this.mstrSiteName,
    this.mstrSiteID,
    this.companyID,
    this.isAccess,
    this.roleName,
    this.imagePath,
    this.keyValue,
    this.employeeID,
    this.is24Hour,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      token: json['token'],
      id: json['Id'],
      userName: json['UserName'],
      fullName: json['FullName'],
      expirationTime: json['ExpirationTime'],
      isAdmin: json['IsAdmin'],
      mstrSiteName: json['MstrSiteName'],
      mstrSiteID: json['mstrSiteID'],
      companyID: json['CompanyID'],
      isAccess: json['IsAccess'],
      roleName: json['RoleName'],
      imagePath: json['ImagePath'],
      keyValue: json['keyvalue'],
      employeeID: json['EmployeeID'],
      is24Hour: json['is24HourFormat'],
    );
  }
}

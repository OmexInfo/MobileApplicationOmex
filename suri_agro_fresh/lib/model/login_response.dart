class LoginData {
  final String? token;
  final int? userId;
  final String? userName;
  final bool isAdmin;
  final int? userGroupId;
  final String? groupName;
  final String? userGroupCode;
  final int? unitId;

  LoginData({
    required this.token,
    required this.userId,
    required this.userName,
    required this.isAdmin,
    required this.userGroupId,
    required this.unitId,
    required this.groupName,
    required this.userGroupCode,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      token: json['token'] ?? '',
      userId: json['userID'] ?? 0,
      userName: json['userName'] ?? '',
      isAdmin: json['isAdmin'] ?? false,
      userGroupId: json['userGroupId'] ?? 0,
      unitId: json['unitId'] ?? 0,
      groupName: json['userGroupName'] ?? '',
      userGroupCode: json['userGroupCode'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'userID': userId,
      'userName': userName,
      'isAdmin': isAdmin,
      'userGroupId': userGroupId,
      'unitId': unitId,
      'userGroupName': groupName,
    };
  }
}

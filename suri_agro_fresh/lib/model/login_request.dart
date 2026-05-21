class LoginRequest {
  final String userName;
  final String password;
  final String unitCode;
  final String fcmToken;
  final String deviceId;
  final String isTermsAndConditionAccept;
  final String isPrivacyPolicyAccept;
  final String isWeb;

  LoginRequest({
    required this.userName,
    required this.password,
    required this.unitCode,
    required this.fcmToken,
    required this.deviceId,
    required this.isTermsAndConditionAccept,
    required this.isPrivacyPolicyAccept,
    required this.isWeb,
  });

  Map<String, dynamic> toJson() {
    return {
      'userName': userName,
      'password': password,
      'unitCode': unitCode,
      'fcmToken': fcmToken,
      'deviceID': deviceId,
      'isTermsAndConditionAccept': isTermsAndConditionAccept,
      'isPrivacyPolicyAccept': isPrivacyPolicyAccept,
      'IsWeb': isWeb,
    };
  }

  factory LoginRequest.fromJson(Map<String, dynamic> json) {
    return LoginRequest(
      userName: json['UserName'] ?? '',
      password: json['Password'] ?? '',
      unitCode: json['UnitCode'] ?? '',
      fcmToken: json['FCMToken'] ?? '',
      deviceId: json['DeviceID'] ?? '',
      isTermsAndConditionAccept: json['IsTermsAndConditionAccept'] ?? '',
      isPrivacyPolicyAccept: json['IsPrivacyPolicyAccept'] ?? '',
      isWeb: json['IsWeb'] ?? '',
    );
  }
}

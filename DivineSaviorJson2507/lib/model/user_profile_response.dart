class UserProfileResponse {
  final int statusCode;
  final String status;
  final String message;
  final List<UserProfile> data;

  UserProfileResponse({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory UserProfileResponse.fromJson(Map<String, dynamic> json) {
    return UserProfileResponse(
      statusCode: json['StatusCode'] ?? 0,
      status: json['Status'] ?? '',
      message: json['Message'] ?? '',
      data: (json['data'] as List).map((item) => UserProfile.fromJson(item)).toList(),
    );
  }
}

class UserProfile {
  final String userID;
  final String username;
  final String fullName;
  final String password;
  final String contactNo;
  final String email;
  final String profileImage;
  final String imageExt;
  final String updatedBy;
  final bool isChangePassword;
  final bool isUpdateImage;
  final String userAddress;

  UserProfile({
    required this.userID,
    required this.username,
    required this.fullName,
    required this.password,
    required this.contactNo,
    required this.email,
    required this.profileImage,
    required this.imageExt,
    required this.updatedBy,
    required this.isChangePassword,
    required this.isUpdateImage,
    required this.userAddress,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      userID: json['UserID'] ?? '',
      username: json['Username'] ?? '',
      fullName: json['FullName'] ?? '',
      password: json['Password'] ?? '',
      contactNo: json['ContactNo'] ?? '',
      email: json['Email'] ?? '',
      profileImage: json['ProfileImage'] ?? '',
      imageExt: json['ImageExt'] ?? '',
      updatedBy: json['UpdatedBy'] ?? '',
      isChangePassword: json['IsChangePassword'] ?? false,
      isUpdateImage: json['IsUpdateImage'] ?? false,
      userAddress: json['UserAddress'] ?? '',
    );
  }
}

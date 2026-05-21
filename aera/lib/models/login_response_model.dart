class LoginData {
  final int studentId;
  final String firstName;
  final String lastName;
  final String email;
  final String username;
  final String role;
  final String memberID;
  final String companyName;
  final String expiration;
  final String start;
  final String chapterList;
  final String midTermFinalEligibility;
  final String studentType;
  final String token;

  LoginData({
    required this.studentId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.username,
    required this.role,
    required this.memberID,
    required this.companyName,
    required this.expiration,
    required this.start,
    required this.chapterList,
    required this.midTermFinalEligibility,
    required this.studentType,
    required this.token,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      studentId: json['studentId'] ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      role: json['role'] ?? '',
      memberID: json['memberID'] ?? '',
      companyName: json['companyName'] ?? '',
      expiration: json['expiration'] ?? '',
      start: json['start'] ?? '',
      chapterList: json['chapterList'] ?? '',
      midTermFinalEligibility: json['midTermFinalEligibility'] ?? '',
      studentType: json['studentType'] ?? '',
      token: json['token'] ?? '',
    );
  }
}

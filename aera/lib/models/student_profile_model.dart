class StudentProfile {
  final int studentId;
  final String firstName;
  final String lastName;
  final String expiration;

  StudentProfile({
    required this.studentId,
    required this.firstName,
    required this.lastName,
    required this.expiration,
  });

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      studentId: json['studentId'] ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      expiration: json['expiration'] ?? '',
    );
  }

  String get fullName => '$firstName $lastName';
}

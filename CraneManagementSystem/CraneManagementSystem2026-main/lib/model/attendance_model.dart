class AttendanceResponse {
  int statusCode;
  String status;
  String message;
  bool todayPunchStatus;
  String attendanceID;
  List<AttendanceData>? data;

  AttendanceResponse({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.todayPunchStatus,
    required this.attendanceID,
    this.data,
  });

  factory AttendanceResponse.fromJson(Map<String, dynamic> json) {
    return AttendanceResponse(
      statusCode: json['StatusCode'],
      status: json['Status'],
      message: json['Message'],
      todayPunchStatus: json['todayPunchStatus'],
      attendanceID: json['AttendanceID'],
      data: (json['data'] as List).map((item) => AttendanceData.fromJson(item)).toList(),
    );
  }
}

class AttendanceData {
  String? attendanceID;
  String? employeeID;
  String? punchDate;
  String? punchInTime;
  String? punchOutTime;

  AttendanceData({
    this.attendanceID,
    this.employeeID,
    this.punchDate,
    this.punchInTime,
    this.punchOutTime,
  });

  factory AttendanceData.fromJson(Map<String, dynamic> json) {
    return AttendanceData(
      attendanceID: json['AttendanceID'],
      employeeID: json['EmployeeID'],
      punchDate: json['PunchDate'],
      punchInTime: json['PunchInTime'],
      punchOutTime: json['PunchOutTime'], // Null-safe handling
    );
  }
}

class DoctorListResponse {
  final int statusCode;
  final String status;
  final int pageSize;
  final int currentPage;
  final int totalRecords;
  final int totalPages;
  final String message;
  final List<Doctor> data;

  DoctorListResponse({
    required this.statusCode,
    required this.status,
    required this.pageSize,
    required this.currentPage,
    required this.totalRecords,
    required this.totalPages,
    required this.message,
    required this.data,
  });

  factory DoctorListResponse.fromJson(Map<String, dynamic> json) {
    return DoctorListResponse(
      statusCode: json['StatusCode'] ?? 0,
      status: json['Status'] ?? '',
      pageSize: json['Pagesize'] ?? 0,
      currentPage: json['CurrentPage'] ?? 0,
      totalRecords: json['totalRecords'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      message: json['Message'] ?? '',
      data: (json['data'] as List<dynamic>?)?.map((e) => Doctor.fromJson(e)).toList() ?? [],
    );
  }
}

class Doctor {
  final String text;
  final String id;
  final String doctorAddress;
  final String username;
  final List<String> categoryIds;

  Doctor({
    required this.text,
    required this.id,
    required this.doctorAddress,
    required this.username,
    required this.categoryIds,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      text: json['Text'] ?? '',
      id: json['value'] ?? '',
      doctorAddress: json['DoctorAddress'] ?? '',
      username: json['Username'] ?? '',
      // categoryIds: (json['CategoryID']  as String)??'0,0'.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
      categoryIds: ((json['CategoryID'] as String?) ?? '')
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Text': text,
      'value': id,
      'DoctorAddress': doctorAddress,
      'Username': username,
      'CategoryID': categoryIds.join(','),
    };
  }
}

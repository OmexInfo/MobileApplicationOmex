class VehicleResponse {
  final int statusCode;
  final String status;
  final String message;
  final List<Vehicle> data;

  VehicleResponse({required this.statusCode, required this.status, required this.message, required this.data});

  factory VehicleResponse.fromJson(Map<String, dynamic> json) {
    return VehicleResponse(
      statusCode: json['statusCode'],
      status: json['status'],
      message: json['message'],
      data: (json['data'] as List<dynamic>).map((e) => Vehicle.fromJson(e)).toList(),
    );
  }
}

class Vehicle {
  final int vehicleId;
  final String vehicleName;

  Vehicle({required this.vehicleId, required this.vehicleName});

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(vehicleId: json['gatepassId'], vehicleName: json['vehicleNo']);
  }
}

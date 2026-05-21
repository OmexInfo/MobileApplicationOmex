class LoadedContainerDetail {
  int statusCode;
  String status;
  String message;
  List<LoadedContainerData> data;

  LoadedContainerDetail({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory LoadedContainerDetail.fromJson(Map<String, dynamic> json) {
    return LoadedContainerDetail(
      statusCode: json['statuscode'],
      status: json['status'],
      message: json['message'],
      data: (json['data'] as List).map((item) => LoadedContainerData.fromJson(item)).toList(),
    );
  }
}

class LoadedContainerData {
  String containerNo;
  String size;
  String type;
  String cargoType;
  String gateInDate;
  String destuffStuffDate;
  String? gateOutDate; // Nullable field

  LoadedContainerData({
    required this.containerNo,
    required this.size,
    required this.type,
    required this.cargoType,
    required this.gateInDate,
    required this.destuffStuffDate,
    this.gateOutDate,
  });

  factory LoadedContainerData.fromJson(Map<String, dynamic> json) {
    return LoadedContainerData(
      containerNo: json['container_no'] ?? '',
      size: json['size'] ?? '',
      type: json['type'] ?? '',
      cargoType: json['cargo_type'] ?? '',
      gateInDate: json['gate_in_date'] ?? '',
      destuffStuffDate: json['destuff_stuff_date'] ?? '',
      gateOutDate: json['gate_out_date'] ?? '', // Nullable field
    );
  }
}

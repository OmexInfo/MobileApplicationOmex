class ContainerTrackingModel {
  int statusCode;
  String status;
  String message;
  List<ContainerTrackingData> data;

  ContainerTrackingModel({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory ContainerTrackingModel.fromJson(Map<String, dynamic> json) {
    return ContainerTrackingModel(
      statusCode: json['statuscode'],
      status: json['status'],
      message: json['message'],
      data: (json['data'] as List).map((item) => ContainerTrackingData.fromJson(item)).toList(),
    );
  }
}

class ContainerTrackingData {
  String containerNo;
  String size;
  String type;
  String woDate;
  String gateInOutDate;

  ContainerTrackingData({
    required this.containerNo,
    required this.size,
    required this.type,
    required this.woDate,
    required this.gateInOutDate,
  });

  factory ContainerTrackingData.fromJson(Map<String, dynamic> json) {
    return ContainerTrackingData(
      containerNo: json['container_no'],
      size: json['size'],
      type: json['type'],
      woDate: json['wo_date'],
      gateInOutDate: json['gate_in_out_date'],
    );
  }
}

import 'package:seabird_cargo_terminals/app/data/models/dropdown_model.dart';

class EmptyContainerModel {
  int statuscode;
  String status;
  String message;
  List<DropdownData> data;

  EmptyContainerModel({
    required this.statuscode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory EmptyContainerModel.fromJson(Map<String, dynamic> json) {
    return EmptyContainerModel(
      statuscode: json['statuscode'],
      status: json['status'],
      message: json['message'],
      data: List<DropdownData>.from(
        json['data'].map((item) => DropdownData.fromJson(item)),
      ),
    );
  }
}
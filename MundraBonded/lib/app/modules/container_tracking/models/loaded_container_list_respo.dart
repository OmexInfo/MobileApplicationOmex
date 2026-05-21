class LoadedContainerListRespo {
  int statuscode;
  String status;
  String message;
  List<DataItem> data;

  LoadedContainerListRespo({required this.statuscode, required this.status, required this.message, required this.data});

  factory LoadedContainerListRespo.fromJson(Map<String, dynamic> json) {
    return LoadedContainerListRespo(
      statuscode: json['statuscode'],
      status: json['status'],
      message: json['message'],
      data: List<DataItem>.from(json['data'].map((item) => DataItem.fromJson(item))),
    );
  }
}

class DataItem {
  final int value;
  final String text;
  final String type;

  DataItem({required this.value, required this.text, this.type = ''});

  factory DataItem.fromJson(Map<String, dynamic> json) {
    return DataItem(value: json['value'], text: json['text'], type: json['type']??'');
  }

  Map<String, dynamic> toJson() {
    return {'value': value, 'text': text, 'type': type};
  }
}

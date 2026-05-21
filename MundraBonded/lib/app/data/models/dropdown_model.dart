class DropdownData {
  int value;
  String text;

  DropdownData({
    required this.value,
    required this.text,
  });

  factory DropdownData.fromJson(Map<String, dynamic> json) {
    return DropdownData(
      value: json['value'],
      text: json['text'],
    );
  }
}

class MultipleSelectDropDownModel {
  final String value;
  final String text;
  final String username;

  MultipleSelectDropDownModel({
    required this.value,
    required this.text,
    required this.username,
  });

  @override
  String toString() {
    return value;
  }
}

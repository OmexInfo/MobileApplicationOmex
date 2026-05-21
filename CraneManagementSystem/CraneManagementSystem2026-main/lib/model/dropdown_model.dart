class DropdownModel {
  final String text;
  final String value;

  DropdownModel({required this.text, required this.value});

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DropdownModel && value == other.value;
  }

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() {
    return text;
  }
}

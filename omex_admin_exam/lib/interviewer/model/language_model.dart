class Language {
  final String languageId;
  final String name;
  final String addedBy;

  Language({required this.languageId, required this.name, required this.addedBy});

  factory Language.fromJson(Map<String, dynamic> json) {
    return Language(languageId: json['language_id'] as String, name: json['name'] as String, addedBy: json['added_by'] as String);
  }

  Map<String, dynamic> toJson() {
    return {'language_id': languageId, 'name': name, 'added_by': addedBy};
  }

  @override
  bool operator ==(Object other) => identical(this, other) || other is Language && runtimeType == other.runtimeType && languageId == other.languageId;

  @override
  int get hashCode => languageId.hashCode;

  @override
  String toString() => 'Language(languageId: $languageId, name: $name)';
}

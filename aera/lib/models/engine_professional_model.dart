class EngineProfessional {
  final int id;
  final String code;
  final String title;
  final String description;
  final String imagePath;
  final String link;
  final int setOrder;
  final DateTime fromDate;
  final DateTime toDate;

  EngineProfessional({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.link,
    required this.setOrder,
    required this.fromDate,
    required this.toDate,
  });

  factory EngineProfessional.fromJson(Map<String, dynamic> json) {
    return EngineProfessional(
      id: json['id'] ?? 0,
      code: json['code'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imagePath: json['imagePath'] ?? '',
      link: json['link'] ?? '',
      setOrder: json['setOrder'] ?? 0,
      fromDate: DateTime.parse(json['fromDate']),
      toDate: DateTime.parse(json['toDate']),
    );
  }
}

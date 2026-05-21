class ConferenceEvent {
  final int id;
  final String code;
  final String title;
  final String description;
  final String imagePath;
  final String link;
  final int setOrder;
  final DateTime? fromDate;
  final DateTime? toDate;

  ConferenceEvent({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.link,
    required this.setOrder,
    this.fromDate,
    this.toDate,
  });

  factory ConferenceEvent.fromJson(Map<String, dynamic> json) {
    return ConferenceEvent(
      id: json['id'] ?? 0,
      code: json['code'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imagePath: json['imagePath'] ?? '',
      link: json['link'] ?? '',
      setOrder: json['setOrder'] ?? 0,
      fromDate:
      json['fromDate'] != null ? DateTime.parse(json['fromDate']) : null,
      toDate:
      json['toDate'] != null ? DateTime.parse(json['toDate']) : null,
    );
  }
}

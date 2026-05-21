class TopicModel {
  final int topicId;
  final int chapterId;
  final int parentId;
  final int number;
  final String title;

  TopicModel({
    required this.topicId,
    required this.chapterId,
    required this.parentId,
    required this.number,
    required this.title,
  });

  factory TopicModel.fromJson(Map<String, dynamic> json) {
    return TopicModel(
      topicId: json['topicId'] ?? 0,
      chapterId: json['chapterId'] ?? 0,
      parentId: json['parentId'] ?? 0,
      number: json['number'] ?? 0,
      title: json['title'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'topicId': topicId,
      'chapterId': chapterId,
      'parentId': parentId,
      'number': number,
      'title': title,
    };
  }
}

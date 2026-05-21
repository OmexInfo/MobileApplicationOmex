class ChapterModel {
  final int chapterId;
  final int number;
  final String title;
  final int parentId;
  final bool isTermExam;
  final bool isRequired;
  final double? score;

  ChapterModel({
    required this.chapterId,
    required this.number,
    required this.title,
    required this.parentId,
    required this.isTermExam,
    required this.isRequired,
    this.score = 0.0,
  });

  factory ChapterModel.fromJson(Map<String, dynamic> json) {
    return ChapterModel(
      chapterId: json['chapterId'],
      number: json['number'],
      title: json['title'],
      parentId: json['parentId'],
      isTermExam: json['isTermExam'],
      isRequired: json['isRequired'],
      score: json['score'] != null ? json['score']?.toDouble() : 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chapterId': chapterId,
      'number': number,
      'title': title,
      'parentId': parentId,
      'isTermExam': isTermExam,
      'isRequired': isRequired,
      'score': score,
    };
  }
}

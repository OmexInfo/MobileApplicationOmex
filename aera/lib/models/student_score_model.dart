class StudentScoreModel {
  final int chapterId;
  final int chapterNumber;
  final String title;
  final int score;
  final bool isTermExam;

  StudentScoreModel({
    required this.chapterId,
    required this.chapterNumber,
    required this.title,
    required this.score,
    required this.isTermExam,
  });

  factory StudentScoreModel.fromJson(Map<String, dynamic> json) {
    return StudentScoreModel(
      chapterId: json['chapterId'] ?? 0,
      chapterNumber: json['chapterNumber'] ?? 0,
      title: json['title'] ?? '',
      score: json['score'] ?? -1,
      isTermExam: json['isTermExam'] ?? false,
    );
  }
}

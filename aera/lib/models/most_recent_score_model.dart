class MostRecentScoreModel {
  final int chapterId;
  final String title;
  final double score;
  final double originalScore;
  final DateTime testDate;

  MostRecentScoreModel({
    required this.chapterId,
    required this.title,
    required this.score,
    required this.originalScore,
    required this.testDate,
  });

  factory MostRecentScoreModel.fromJson(Map<String, dynamic> json) {
    return MostRecentScoreModel(
      chapterId: json['chapterId'] ?? 0,
      title: json['title'] ?? '',
      score: (json['score'] ?? 0).toDouble(),
      originalScore: (json['originalScore'] ?? 0).toDouble(),
      testDate: DateTime.parse(json['testDate']),
    );
  }
}

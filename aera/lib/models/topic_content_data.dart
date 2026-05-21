// ─── topic_content_data.dart ─────────────────────────────────────────────────
// Models that represent the shape of the API response.
// Used by ChapterController.loadChaptersTopicsContant().
// ─────────────────────────────────────────────────────────────────────────────

class TopicContentData {
  final String topicId;
  final List<TopicText> texts;
  final List<TopicImage> images;
  final List<TopicVideo> videos;

  TopicContentData({
    required this.topicId,
    required this.texts,
    required this.images,
    required this.videos,
  });

  factory TopicContentData.fromJson(Map<String, dynamic> json) {
    return TopicContentData(
      topicId: json['topicId'] != null ? json['topicId'].toString() : "0",
      texts: json['texts'] != null
          ? (json['texts'] as List)
          .map((text) => TopicText.fromJson(text))
          .toList()
          : [],
      images: json['images'] != null
          ? (json['images'] as List)
          .map((img) => TopicImage.fromJson(img))
          .toList()
          : [],
      videos: json['videos'] != null
          ? (json['videos'] as List)
          .map((vid) => TopicVideo.fromJson(vid))
          .toList()
          : [],
    );
  }
}

class TopicText {
  String? id;
  String? content;

  TopicText({required this.id, required this.content});

  factory TopicText.fromJson(Map<String, dynamic> json) {
    return TopicText(
      id: json['id'] != null ? json['id'].toString() : "",
      content: json['content'] ?? "",
    );
  }
}

class TopicImage {
  final int id;
  final String path;
  final String title;
  final String? caption;
  final int number;

  TopicImage({
    required this.id,
    required this.path,
    required this.title,
    this.caption,
    required this.number,
  });

  factory TopicImage.fromJson(Map<String, dynamic> json) {
    return TopicImage(
      id: json['id'] as int? ?? 0,
      path: json['path'] as String? ?? '',
      title: json['title'] as String? ?? '',
      caption: json['caption'] as String?,
      number: json['number'] as int? ?? 0,
    );
  }
}

class TopicVideo {
  final int id;
  final String path;
  final String title;
  final String? caption;
  final int number;

  TopicVideo({
    required this.id,
    required this.path,
    required this.title,
    this.caption,
    required this.number,
  });

  factory TopicVideo.fromJson(Map<String, dynamic> json) {
    return TopicVideo(
      id: json['id'] as int? ?? 0,
      path: json['path'] as String? ?? '',
      title: json['title'] as String? ?? '',
      caption: json['caption'] as String?,
      number: json['number'] as int? ?? 0,
    );
  }
}
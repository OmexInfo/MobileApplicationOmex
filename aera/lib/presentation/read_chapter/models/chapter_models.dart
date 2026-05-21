// ─── chapter_models.dart ────────────────────────────────────────────────────
// All shared data-models used by ChapterDataService, the reader UI, and
// HighlightService.  Nothing changed from the original except adding the
// missing toJson / fromJson on TextHighlight (required by HighlightService).
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:ui';

enum ContentBlockType { header, description, figure }

class ContentBlock {
  final ContentBlockType type;
  final String content;          // header text  OR  description text
  final String? imagePath;       // only for .figure
  final String? imageCaption;    // only for .figure

  // ── private constructor ──────────────────────────────────────────────────
  const ContentBlock._({
    required this.type,
    this.content = '',
    this.imagePath,
    this.imageCaption,
  });

  // ── named constructors ───────────────────────────────────────────────────
  factory ContentBlock.header(String text) =>
      ContentBlock._(type: ContentBlockType.header, content: text);

  factory ContentBlock.description(String text) =>
      ContentBlock._(type: ContentBlockType.description, content: text);

  factory ContentBlock.figure({required String path, String? caption}) =>
      ContentBlock._(
        type: ContentBlockType.figure,
        imagePath: path,
        imageCaption: caption,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
class ContentPage {
  final List<ContentBlock> blocks;
  const ContentPage({required this.blocks});
}

// ─────────────────────────────────────────────────────────────────────────────
class FigureData {
  final String imagePath;
  final String title;
  const FigureData({required this.imagePath, required this.title});
}

// ─────────────────────────────────────────────────────────────────────────────
class TopicData {
  final String title;
  final List<ContentPage> pages;
  final List<FigureData> relatedImages;

  const TopicData({
    required this.title,
    required this.pages,
    required this.relatedImages,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
class ChapterData {
  final int id;
  final String title;
  final List<TopicData> topics;

  const ChapterData({
    required this.id,
    required this.title,
    required this.topics,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// TextHighlight – persisted by HighlightService via SharedPreferences.
// ─────────────────────────────────────────────────────────────────────────────
class TextHighlight {
  final int chapterId;
  final int topicId;
  final String topicTitle;
  final int pageIndex;
  final int blockIndex;
  final String text;
  final int startIndex;
  final int endIndex;
  final Color color;            // package:flutter/material.dart Color
  final DateTime createdAt;

  TextHighlight({
    required this.chapterId,
    required this.topicId,
    required this.topicTitle,
    required this.pageIndex,
    required this.blockIndex,
    required this.text,
    required this.startIndex,
    required this.endIndex,
    required this.color,
    required this.createdAt,
  });

  // ── JSON ─────────────────────────────────────────────────────────────────
  Map<String, dynamic> toJson() => {
    'chapterId': chapterId,
    'topicId': topicId,
    'topicTitle': topicTitle,
    'pageIndex': pageIndex,
    'blockIndex': blockIndex,
    'text': text,
    'startIndex': startIndex,
    'endIndex': endIndex,
    'colorValue': color.value,
    'createdAt': createdAt.toIso8601String(),
  };

  factory TextHighlight.fromJson(Map<String, dynamic> json) => TextHighlight(
    chapterId: json['chapterId'] as int,
    topicId: json['topicId'] as int,
    topicTitle: json['topicTitle'] as String,
    pageIndex: json['pageIndex'] as int,
    blockIndex: json['blockIndex'] as int,
    text: json['text'] as String,
    startIndex: json['startIndex'] as int,
    endIndex: json['endIndex'] as int,
    color: Color(json['colorValue'] as int),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
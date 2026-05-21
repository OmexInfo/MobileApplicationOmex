// ─── highlight_service.dart ──────────────────────────────────────────────────
// Singleton that reads / writes TextHighlight list to SharedPreferences.
// Cache layer avoids repeated async disk reads within the same session.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chapter_models.dart';

class HighlightService {
  static const String _key = 'text_highlights';
  static HighlightService? _instance;
  List<TextHighlight>? _cachedHighlights;

  HighlightService._();

  factory HighlightService() {
    _instance ??= HighlightService._();
    return _instance!;
  }

  // ── read ────────────────────────────────────────────────────────────────
  Future<List<TextHighlight>> loadHighlights() async {
    if (_cachedHighlights != null) return _cachedHighlights!;

    final prefs = await SharedPreferences.getInstance();
    final String? jsonStr = prefs.getString(_key);

    if (jsonStr == null) {
      _cachedHighlights = [];
      return [];
    }

    final List<dynamic> jsonList = json.decode(jsonStr);
    _cachedHighlights = jsonList.map((j) => TextHighlight.fromJson(j)).toList();
    return _cachedHighlights!;
  }

  // ── write ────────────────────────────────────────────────────────────────
  Future<void> saveHighlights(List<TextHighlight> highlights) async {
    _cachedHighlights = highlights;
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = json.encode(highlights.map((h) => h.toJson()).toList());
    await prefs.setString(_key, jsonStr);
  }

  /// Return only the highlights that belong to a specific chapter + topic.
  Future<List<TextHighlight>> loadHighlightsForTopic({
    required int chapterId,
    required int topicId,
  }) async {
    final all = await loadHighlights();
    return all.where((h) => h.chapterId == chapterId && h.topicId == topicId).toList();
  }

  Future<void> addHighlight(TextHighlight highlight) async {
    final highlights = await loadHighlights();
    highlights.add(highlight);
    await saveHighlights(highlights);
  }

  /// Remove a single highlight identified by chapterId + topicId + startIndex + endIndex.
  /// These four together are unique — no two highlights on the same topic can
  /// share the same start/end range.
  Future<void> removeHighlight({
    required int chapterId,
    required int topicId,
    required int startIndex,
    required int endIndex,
  }) async {
    final highlights = await loadHighlights();
    highlights.removeWhere(
          (h) =>
      h.chapterId == chapterId &&
          h.topicId == topicId &&
          h.startIndex == startIndex &&
          h.endIndex == endIndex,
    );
    await saveHighlights(highlights);
  }

  void clearCache() {
    _cachedHighlights = null;
  }
}
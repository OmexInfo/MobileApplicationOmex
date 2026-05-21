import 'package:get/get.dart';

import '../models/chapter_model.dart';
import '../models/topic_content_data.dart';
import '../models/topics_model.dart';
import '../services/api_service.dart';

class ChapterController extends GetxController {
  final chapters = <ChapterModel>[].obs;
  final isLoadingChapters = false.obs;
  final chaptersTopics = <TopicModel>[].obs;
  final isLoadingChaptersTopics = false.obs;
  TopicContentData? topicContentData;

  @override
  void onInit() {
    super.onInit();
    loadChapters();
  }

  Future<void> loadChapters() async {
    isLoadingChapters.value = true;
    final response = await ApiService.getChapters();

    if (response.success && response.data != null) {
      chapters.assignAll(response.data!);
    }
    isLoadingChapters.value = false;
  }

  Future<void> loadChaptersTopics(chapterId) async {
    isLoadingChaptersTopics.value = true;
    final response = await ApiService.getChapterTopics(chapterId);

    if (response.success && response.data != null) {
      chaptersTopics.assignAll(response.data!);
    }
    isLoadingChaptersTopics.value = false;
  }
  Future<void> loadChaptersTopicsContant(chapterId) async {
    isLoadingChaptersTopics.value = true;
    final response = await ApiService.getTopicContent(chapterId);

    if (response.success && response.data != null) {
      topicContentData = response.data!;
    }
    isLoadingChaptersTopics.value = false;
  }

}

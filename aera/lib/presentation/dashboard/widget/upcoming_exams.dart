import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:neubrutalism_ui/neubrutalism_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../../controllers/chapter_controller.dart';
import '../../../core/theme/theme_controller.dart';

class UpcomingExams extends StatelessWidget {
  UpcomingExams({super.key});

  final ChapterController chapterController = Get.put(ChapterController());
  final ThemeController themeController = Get.put(ThemeController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final upcomingChapters = chapterController.chapters
          .where((chapter) => chapter.score == 0.0)
          .take(3)
          .toList();

      if (chapterController.isLoadingChapters.value) {
        return _buildShimmer();
      }

      if (upcomingChapters.isEmpty) {
        return _buildEmptyState();
      }

      return NeuContainer(
        color: themeController.backgroundColor,
        width: double.maxFinite,
        borderRadius: BorderRadius.circular(16),
        borderColor: themeController.borderColor,
        borderWidth: 2,
        shadowColor: themeController.borderColor,
        offset: const Offset(3, 3),
        child: Column(
          children: upcomingChapters
              .map((chapter) => UpcomingExamItem(chapter: chapter.title))
              .toList(),
        ),
      );
    });
  }

  Widget _buildShimmer() {
    return NeuContainer(
      color: themeController.backgroundColor,
      width: double.maxFinite,
      borderRadius: BorderRadius.circular(16),
      borderColor: themeController.borderColor,
      borderWidth: 2,
      shadowColor: themeController.borderColor,
      offset: const Offset(3, 3),
      child: Column(
        children: List.generate(3, (index) {
          return Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: themeController.borderColor,
                    width: 1,
                  ),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Expanded(child: Container(height: 16, color: Colors.white)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildEmptyState() {
    return NeuContainer(
      color: themeController.backgroundColor,
      width: double.maxFinite,
      borderRadius: BorderRadius.circular(16),
      borderColor: themeController.borderColor,
      borderWidth: 2,
      shadowColor: themeController.borderColor,
      offset: const Offset(3, 3),
      child: const Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          children: [
            Icon(Icons.event_busy_rounded, size: 40),
            SizedBox(height: 12),
            Text(
              "No Upcoming Exams",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class UpcomingExamItem extends StatelessWidget {
  final String chapter;

  const UpcomingExamItem({super.key, required this.chapter});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.find<ThemeController>();

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: themeController.borderColor, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              chapter,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: themeController.textColorDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

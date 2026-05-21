import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:neubrutalism_ui/neubrutalism_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../../controllers/chapter_controller.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../models/chapter_model.dart';
import '../../read_chapter/widget/select_chapter_widget.dart';

class ChapterListWidget extends StatefulWidget {
  const ChapterListWidget({super.key});

  @override
  State<ChapterListWidget> createState() => _ChapterListWidgetState();
}

class _ChapterListWidgetState extends State<ChapterListWidget> {
  final ChapterController controller = Get.put(ChapterController());
  final ThemeController themeController = Get.put(ThemeController());

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Obx(() {
        if (controller.isLoadingChapters.value) {
          return _buildShimmerLoading();
        }

        if (controller.chapters.isEmpty) {
          return _buildEmptyState();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...controller.chapters.asMap().entries.map((entry) {
              return _buildAnimatedCard(entry.value, entry.key);
            }).toList(),
          ],
        );
      }),
    );
  }

  Widget _buildAnimatedCard(ChapterModel chapter, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, value, child) {
        return Opacity(opacity: value, child: child);
      },
      child: chapterCard(chapter: chapter, index: index),
    );
  }

  Widget _buildEmptyState() {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height - 200,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: themeController.borderColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_stories_outlined,
              size: 64,
              color: themeController.textColorDark.withOpacity(0.3),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "No Chapters Yet",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: themeController.textColorDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "New chapters will appear here",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: themeController.textColorDark.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerLoading() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [...List.generate(10, (index) => _buildShimmerCard(isDark))],
    );
  }

  Widget _buildShimmerCard(bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? Colors.grey.shade900 : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black26 : Colors.grey.shade300,
              offset: const Offset(5, 5),
              blurRadius: 0,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Shimmer.fromColors(
            baseColor: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
            highlightColor: isDark
                ? Colors.grey.shade700
                : Colors.grey.shade100,
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 80,
                        height: 14,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        height: 18,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget chapterCard({required ChapterModel chapter, required int index}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = (chapter.score ?? 0.0).clamp(0.0, 100.0);
    final isCompleted = progress >= 100.0;
    final isStarted = progress > 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Get.to(
            () => ReadChapterDynamic(chapter: chapter),
            transition: Transition.fadeIn,
            duration: const Duration(milliseconds: 250),
          );
        },
        borderRadius: BorderRadius.circular(24),
        child: NeuContainer(
          color: themeController.backgroundColor,
          borderRadius: BorderRadius.circular(24),
          borderColor: themeController.borderColor,
          borderWidth: 2,
          shadowColor: themeController.borderColor,
          offset: const Offset(3, 3),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // _buildChapterCircle(chapter.chapterId ?? 0, isCompleted),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CHAPTER ${chapter.number}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: themeController.textColorDark.withOpacity(0.5),
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Title
                      Text(
                        chapter.title.toString(),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: themeController.textColorDark,
                          height: 1.2,
                          letterSpacing: -0.5,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      if (isStarted) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Stack(
                                  children: [
                                    Container(
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Colors.grey.shade800
                                            : Colors.grey.shade200,
                                      ),
                                    ),
                                    FractionallySizedBox(
                                      widthFactor: progress / 100,
                                      child: Container(
                                        height: 6,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: isCompleted
                                                ? [
                                                    Colors.green,
                                                    Colors.green.shade700,
                                                  ]
                                                : [
                                                    Color(0xFF1976D2),
                                                    Color(0xFF1565C0),
                                                  ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${progress.toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: isCompleted
                                    ? Colors.green
                                    : Color(0xFF1976D2),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // Action button
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1976D2), Color(0xFF1565C0)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: themeController.textColorDark,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.auto_stories_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChapterCircle(int chapterNumber, bool isCompleted) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isCompleted
              ? [Colors.green, Colors.green.shade700]
              : [
                  Color(0xFF1976D2).withOpacity(0.2),
                  Color(0xFF1565C0).withOpacity(0.15),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted ? Colors.green : Color(0xFF1976D2),
          width: 2.5,
        ),
      ),
      child: Center(
        child: isCompleted
            ? Icon(Icons.check_rounded, color: Colors.white, size: 32)
            : Text(
                chapterNumber.toString(),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1976D2),
                ),
              ),
      ),
    );
  }
}

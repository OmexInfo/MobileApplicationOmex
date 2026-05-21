import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:neubrutalism_ui/neubrutalism_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../../controllers/dashboard_controller.dart';
import '../../../core/theme/theme_controller.dart';

class MostRecentScore extends StatelessWidget {
  MostRecentScore({super.key});

  final DashboardController controller = Get.put(DashboardController());
  final ThemeController themeController = Get.put(ThemeController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingMostRecentScores.value) {
        return _buildShimmer();
      }
      if (controller.mostRecentScores.isEmpty) {
        return _buildEmptyState();
      }

      return Column(
        children: [
          NeuContainer(
            color: themeController.backgroundColor,
            width: double.maxFinite,
            borderRadius: BorderRadius.circular(16),
            borderColor: themeController.borderColor,
            borderWidth: 2,
            shadowColor: themeController.borderColor,
            child: Column(
              children: List.generate(controller.mostRecentScores.length, (
                index,
              ) {
                final item = controller.mostRecentScores[index];

                return ScoreItem(
                  chapter: item.title,
                  score: item.score,
                  color: _getScoreColor(item.score),
                  isLast: index == controller.mostRecentScores.length - 1,
                );
              }),
            ),
          ),
        ],
      );
      // return _buildShimmer();
    });
  }

  Color _getScoreColor(double score) {
    if (score >= 85) return Colors.green;
    if (score >= 70) return Colors.orange;
    return Colors.red;
  }

  Widget _buildShimmer() {
    final ThemeController themeController = Get.find<ThemeController>();

    return Column(
      children: [
        NeuContainer(
          color: themeController.backgroundColor,
          width: double.maxFinite,
          borderRadius: BorderRadius.circular(16),
          borderColor: themeController.borderColor,
          borderWidth: 2,
          shadowColor: themeController.borderColor,
          child: Shimmer.fromColors(
            baseColor: themeController.borderColor.withValues(alpha: 0.2),
            highlightColor: themeController.borderColor.withValues(alpha: 0.05),
            child: Column(
              children: List.generate(4, (index) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: themeController.borderColor,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Left text skeleton
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 14,
                              width: 180,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 12,
                              width: 100,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Score box skeleton
                      Container(
                        height: 36,
                        width: 70,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        NeuContainer(
          color: themeController.backgroundColor,
          width: double.maxFinite,
          borderRadius: BorderRadius.circular(16),
          borderColor: themeController.borderColor,
          borderWidth: 2,
          shadowColor: themeController.borderColor,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black, width: 3),
                  ),
                  child: const Icon(
                    Icons.assessment_outlined,
                    size: 40,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "No Scores Yet",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: themeController.textColorDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Complete a chapter exam to see your recent performance here.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: themeController.textColorDark.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ScoreItem extends StatelessWidget {
  final String chapter;
  final double score;
  final Color color;
  final bool isFirst;
  final bool isLast;

  const ScoreItem({
    super.key,
    required this.chapter,
    required this.score,
    required this.color,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.put(ThemeController());

    return Container(
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: themeController.borderColor,
                  width: 1,
                ),
              ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chapter,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: themeController.textColorDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Completed',
                  style: TextStyle(
                    fontSize: 13,
                    color: themeController.textColorDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color, width: 2),
            ),
            child: Text(
              '${score.toStringAsFixed(0)}%',
              style: GoogleFonts.anton(
                textStyle: TextStyle(
                  fontSize: 18,
                  color: themeController.textColorDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

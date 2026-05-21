import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:neubrutalism_ui/neubrutalism_ui.dart';
import 'package:shimmer/shimmer.dart';
import '../../../controllers/dashboard_controller.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../widgets/html_content_view.dart';

class TipsTestimonialsWidget extends StatelessWidget {
  TipsTestimonialsWidget({super.key});

  final DashboardController controller = Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingTipsTestimonials.value) {
        return _buildShimmer();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: controller.tipsTestimonialsList.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _TipCard(title: item.title, body: item.description),
              );
            }).toList(),
          ),
        ],
      );
      // return _buildShimmer();
    });
  }
}

Widget _buildShimmer() {
  final ThemeController themeController = Get.find<ThemeController>();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Column(
        children: List.generate(2, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: NeuContainer(
              color: themeController.backgroundColor,
              width: double.maxFinite,
              borderRadius: BorderRadius.circular(16),
              borderColor: themeController.borderColor,
              borderWidth: 2,
              shadowColor: themeController.borderColor,
              offset: const Offset(3, 3),
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Shimmer.fromColors(
                  baseColor: themeController.borderColor.withOpacity(0.2),
                  highlightColor: themeController.borderColor.withOpacity(0.05),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title skeleton
                      Container(
                        height: 16,
                        width: 180,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Body skeleton lines
                      ...List.generate(6, (i) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            height: 12,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    ],
  );
}

class _TipCard extends StatelessWidget {
  final String title;
  final String body;

  const _TipCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.put(ThemeController());

    return Obx(
      () => NeuContainer(
        color: themeController.backgroundColor,
        width: double.maxFinite,
        borderRadius: BorderRadius.circular(16),
        borderColor: themeController.borderColor,
        borderWidth: 2,
        shadowColor: themeController.borderColor,
        offset: Offset(3, 3),
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: themeController.textColorDark,
                ),
              ),
              const SizedBox(height: 8),

              // ✅ HTML with clickable links
              HtmlContentView(html: body),
            ],
          ),
        ),
      ),
    );
  }
}

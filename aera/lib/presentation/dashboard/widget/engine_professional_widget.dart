import 'package:aera/presentation/dashboard/widget/section_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:neubrutalism_ui/neubrutalism_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../../controllers/dashboard_controller.dart';
import '../../../core/theme/theme_controller.dart';
import '../../Magezine/magazine_web_view.dart';

class EngineProfessionalWidget extends StatelessWidget {
  EngineProfessionalWidget({super.key});

  final DashboardController controller = Get.put(DashboardController());
  final ThemeController themeController = Get.put(ThemeController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingEngineProfessional.value) {
        return _buildShimmer();
      }

      final item = controller.engineProfessionalList.first;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NeuContainer(
            color: themeController.backgroundColor,
            width: double.maxFinite,
            borderRadius: BorderRadius.circular(16),
            borderColor: themeController.borderColor,
            borderWidth: 2,
            shadowColor: themeController.borderColor,
            offset: Offset(3, 3),

            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NeuContainer(
                        color: const Color(0xFFE3F2FD),
                        height: 140,
                        width: 100,
                        borderRadius: BorderRadius.circular(12),
                        borderWidth: 2,
                        borderColor: Colors.white,
                        shadowColor: Colors.white,
                        offset: const Offset(3, 3),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            "assets/images/ep.jpg",
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1976D2),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _stripHtml(item.description),
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: themeController.textColorDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  NeuTextButton(
                    buttonColor: Color(0xFF1976D2),
                    borderRadius: BorderRadius.circular(12),
                    borderColor: themeController.textColorDark,
                    borderWidth: 2,
                    shadowColor: themeController.textColorDark,
                    buttonHeight: 55,
                    buttonWidth: double.infinity,
                    enableAnimation: true,
                    onPressed: () {
                      Get.to(() => WebViewScreen(url: item.link));
                    },
                    text: Text(
                      "Read",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
      // return _buildShimmer();
    });
  }

  /// 🧹 Remove HTML tags from description
  String _stripHtml(String html) {
    return html.replaceAll(RegExp(r'<[^>]*>'), '');
  }
}

Widget _buildShimmer() {
  final ThemeController themeController = Get.find<ThemeController>();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      NeuContainer(
        color: themeController.backgroundColor,
        width: double.maxFinite,
        borderRadius: BorderRadius.circular(16),
        borderColor: themeController.borderColor,
        borderWidth: 2,
        shadowColor: themeController.borderColor,
        offset: const Offset(3, 3),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Shimmer.fromColors(
            baseColor: themeController.borderColor.withOpacity(0.2),
            highlightColor: themeController.borderColor.withOpacity(0.05),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image skeleton
                    Container(
                      height: 140,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    const SizedBox(width: 16),

                    // Text skeleton
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 16,
                            width: 180,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            height: 12,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 12,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 12,
                            width: 220,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Button skeleton
                Container(
                  height: 55,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

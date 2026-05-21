import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:neubrutalism_ui/neubrutalism_ui.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../controllers/dashboard_controller.dart';
import '../../../core/theme/theme_controller.dart';

class ConferencesEventsWidget extends StatelessWidget {
  ConferencesEventsWidget({super.key});

  final DashboardController controller = Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingConferencesEvents.value) {
        return _buildShimmer();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: List.generate(controller.conferencesEventsList.length, (
              index,
            ) {
              final item = controller.conferencesEventsList[index];
              return Column(
                children: [
                  _EventBlock(
                    title: item.title,
                    body: item.description,
                    isFirst: index == 0,
                    isLast:
                        index == controller.conferencesEventsList.length - 1,
                  ),
                  SizedBox(height: 15),
                ],
              );
            }),
          ),
        ],
      );
      // return _buildShimmer();
    });
  }

  Widget _buildShimmer() {
    final ThemeController themeController = Get.find<ThemeController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: List.generate(2, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: NeuContainer(
                color: themeController.backgroundColor,
                width: double.maxFinite,
                height: 250,
                borderRadius: BorderRadius.circular(16),
                borderColor: themeController.borderColor,
                borderWidth: 2,
                shadowColor: themeController.borderColor,
                offset: const Offset(3, 3),
                child: Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Shimmer.fromColors(
                    baseColor: themeController.borderColor.withValues(
                      alpha: 0.2,
                    ),
                    highlightColor: themeController.borderColor.withValues(
                      alpha: 0.05,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 16,
                          width: 200,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(7, (i) {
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
}

class _EventBlock extends StatelessWidget {
  final String title;
  final String body;
  final bool isFirst;
  final bool isLast;

  const _EventBlock({
    required this.title,
    required this.body,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.put(ThemeController());
    final unescape = HtmlUnescape();

    return NeuContainer(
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
            const SizedBox(height: 6),
            Html(
              data: unescape.convert(body),
              style: {
                "body": Style(
                  fontSize: FontSize(14),
                  color: themeController.textColorDark,
                  margin: Margins.zero,
                  padding: HtmlPaddings.zero,
                ),
                "a": Style(
                  color: Colors.blue,
                  textDecoration: TextDecoration.none,
                ),
              },
              onLinkTap: (url, _, __) async {
                if (url != null) {
                  await launchUrl(Uri.parse(url));
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

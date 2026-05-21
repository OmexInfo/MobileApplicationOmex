import 'package:flutter/material.dart';
import '../../core/theme/theme_controller.dart';
import 'widget/chapter_list_widget.dart';
import 'package:get/get.dart';

class ChapterScreen extends StatefulWidget {
  const ChapterScreen({super.key});

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<ChapterScreen> {
  late final themeController = Get.put(ThemeController());

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: RefreshIndicator(
        onRefresh: _onRefresh,
        color: themeController.appBarBgColor,
        backgroundColor: Colors.white,
        displacement: 40.0,
        strokeWidth: 3.0,
        child: Scaffold(
          backgroundColor: themeController.backgroundColor,
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(65.0),
            child: AppBar(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              elevation: 0,
              title: const Text(
                "Chapter",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              iconTheme: const IconThemeData(color: Colors.white),
            ),
          ),
          body: SingleChildScrollView(
            child: Column(children: [ChapterListWidget()]),
          ),
        ),
      ),
    );
  }

  Future<void> _onRefresh() async {
    try {} catch (e) {
      // Handle errors gracefully
      Get.snackbar(
        'Error',
        'Failed to refresh dashboard',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    }
  }
}

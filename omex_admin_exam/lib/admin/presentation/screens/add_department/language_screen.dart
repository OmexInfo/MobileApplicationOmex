 import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/core/constants/color.dart';
import 'package:omex_admin_exam/core/constants/strings.dart';
import '../../../controller/data_mode_controller.dart';
import '../../../../common/responsive_helper.dart';
import 'controller/language_controller.dart';
import 'widgets/add_language_widget.dart';
import 'widgets/view_language_widget.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );
  final LanguageController languageController = Get.put(LanguageController());
  late final responsive = ResponsiveHelper(context);

  @override
  void dispose() {
    languageController.languageFieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          addLanguageText,
          style: TextStyle(
            fontSize: responsive.isTablet ? 24 : 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: appBarColor,
        foregroundColor: appBarTextColor,
        elevation: 0,
        actions: [
          Obx(
            () => Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: Text(
                    dataModeAdminPanelController.isAdminMode
                        ? 'DEVELOPMENT'
                        : 'LIVE',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(maxWidth: responsive.cardMaxWidth),
          child: Column(children: [AddLanguageWidget(), ViewLanguageWidget()]),
        ),
      ),
    );
  }
}

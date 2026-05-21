import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/admin/presentation/screens/add_question/widget/language_widget.dart';
import 'package:omex_admin_exam/admin/presentation/screens/add_question/widget/level_widget.dart';
import 'package:omex_admin_exam/admin/presentation/screens/add_question/widget/question_section_card_widget.dart';
import 'package:omex_admin_exam/admin/presentation/screens/add_question/widget/question_type_widget.dart';
import 'package:omex_admin_exam/core/constants/color.dart';
import 'package:omex_admin_exam/core/constants/strings.dart';

import '../../../../common/device_type_utils.dart';
import 'controller/add_question_controller.dart';

class AddQuestionScreen extends StatefulWidget {
  const AddQuestionScreen({super.key});

  @override
  _AddQuestionScreenState createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final AddQuestionController addQuestionController = Get.put(
    AddQuestionController(),
  );

  @override
  void dispose() {
    // addQuestionController.option1Controller.removeListener(
    //   _updateDropdownOptions,
    // );
    // addQuestionController.option2Controller.removeListener(
    //   _updateDropdownOptions,
    // );
    // addQuestionController.option3Controller.removeListener(
    //   _updateDropdownOptions,
    // );
    // addQuestionController.option4Controller.removeListener(
    //   _updateDropdownOptions,
    // );
    addQuestionController.questionController.dispose();
    addQuestionController.option1Controller.dispose();
    addQuestionController.option2Controller.dispose();
    addQuestionController.option3Controller.dispose();
    addQuestionController.option4Controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    addQuestionController.option1Controller.addListener(_updateDropdownOptions);
    addQuestionController.option2Controller.addListener(_updateDropdownOptions);
    addQuestionController.option3Controller.addListener(_updateDropdownOptions);
    addQuestionController.option4Controller.addListener(_updateDropdownOptions);
  }

  void _updateDropdownOptions(){
    setState(() {

    });
  }

  bool get isTablet {
    final data = MediaQuery.of(context);
    return data.size.shortestSide >= 600;
  }

  bool get isLargeTablet {
    final data = MediaQuery.of(context);
    return data.size.shortestSide >= 900;
  }

  double get screenWidth => MediaQuery.of(context).size.width;

  double get screenHeight => MediaQuery.of(context).size.height;

  double get horizontalPadding {
    if (isLargeTablet) return screenWidth * 0.15;
    if (DeviceUtils.isTablet(context)) return screenWidth * 0.1;
    return 20.0;
  }

  double get cardMaxWidth {
    if (isLargeTablet) return 800;
    if (DeviceUtils.isTablet(context)) return 600;
    return double.infinity;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(
            addQuestionText,
            style: TextStyle(
              fontSize: DeviceUtils.isTablet(context) ? 24 : 20,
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
                      addQuestionController
                              .dataModeAdminPanelController
                              .isAdminMode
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
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                  minWidth: constraints.maxWidth,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: DeviceUtils.isTablet(context) ? 32 : 20,
                  ),
                  child: Form(
                    key: addQuestionController.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        LanguageWidget(),
                        SizedBox(
                          height: DeviceUtils.isTablet(context) ? 24 : 16,
                        ),
                        LevelWidget(),
                        SizedBox(
                          height: DeviceUtils.isTablet(context) ? 24 : 16,
                        ),
                        QuestionTypeWidget(),
                        SizedBox(
                          height: DeviceUtils.isTablet(context) ? 32 : 24,
                        ),
                        Container(
                          width: double.infinity,
                          constraints: BoxConstraints(maxWidth: cardMaxWidth),
                          child: saveButton(),
                        ),
                        SizedBox(
                          height: DeviceUtils.isTablet(context) ? 32 : 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget saveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: addQuestionController.saveQuestion,
        icon: Icon(
          Icons.save,
          color: Colors.white,
          size: DeviceUtils.isTablet(context) ? 24 : 20,
        ),
        label: Text(
          "Save Question",
          style: TextStyle(
            fontSize: DeviceUtils.isTablet(context) ? 18 : 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          padding: EdgeInsets.symmetric(
            vertical: DeviceUtils.isTablet(context) ? 20 : 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              DeviceUtils.isTablet(context) ? 12 : 10,
            ),
          ),
          elevation: DeviceUtils.isTablet(context) ? 3 : 2,
        ),
      ),
    );
  }
}

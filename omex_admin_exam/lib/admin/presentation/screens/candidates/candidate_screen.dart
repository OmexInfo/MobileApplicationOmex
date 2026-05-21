import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/admin/presentation/screens/candidates/widget/education_background_widget.dart';
import 'package:omex_admin_exam/admin/presentation/screens/candidates/widget/other_info_widget.dart';
import 'package:omex_admin_exam/admin/presentation/screens/candidates/widget/personal_info_widget.dart';
import 'package:omex_admin_exam/admin/presentation/screens/candidates/widget/profecional_info_widget.dart';
import 'package:omex_admin_exam/admin/presentation/screens/candidates/widget/question_answer_widget.dart';

import '../../../../core/constants/color.dart';
import '../../../../core/constants/strings.dart';
import 'controller/candidate_history_controller.dart';
import 'widget/review_static_widget.dart';

class CandidateHistoryScreen extends StatelessWidget {
  final Map<String, dynamic> interviewerData;
  final String userId;

  CandidateHistoryScreen({
    super.key,
    required this.interviewerData,
    required this.userId,
  });

  late final CandidateHistoryController controller = Get.put(
    CandidateHistoryController(userId: userId),
    tag: userId,
  );

  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      child: SafeArea(
        top: false,
        child: Scaffold(
          appBar: AppBar(
            title: const Text(
              candidateHistoryText,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: false,
            backgroundColor: appBarColor,
            foregroundColor: appBarTextColor,
            actions: [
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'export') controller.sharePdf();
                  if (value == 'print') controller.printPdf();
                  if (value == 'save') controller.savePdfToDevice();
                },
                itemBuilder:
                    (context) => [
                      const PopupMenuItem(
                        value: 'save',
                        child: Row(
                          children: [
                            Icon(Icons.save, color: Colors.green),
                            SizedBox(width: 8),
                            Text('Save'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'export',
                        child: Row(
                          children: [
                            Icon(Icons.picture_as_pdf, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Export'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'print',
                        child: Row(
                          children: [
                            Icon(Icons.print, color: Colors.blue),
                            SizedBox(width: 8),
                            Text('Print'),
                          ],
                        ),
                      ),
                    ],
              ),
            ],
          ),
          body: Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: primaryColor),
              );
            }
            if (controller.userDetails.isEmpty) {
              return const Center(child: Text("No data found"));
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  PersonalInfoWidget(
                    userDetails: controller.userDetails,
                    controller: controller,
                  ),
                  EducationBackgroundWidget(
                    userDetails: controller.userDetails,
                    controller: controller,
                  ),
                  ProfessionalInfoWidget(userDetails: controller.userDetails),
                  ReviewStatisticsWidget(controller: controller),
                  QuestionAnswerWidget(controller: controller),
                  OtherInfoWidget(userDetails: controller.userDetails),
                  const SizedBox(height: 20),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

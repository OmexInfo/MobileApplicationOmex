import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/admin/controller/data_mode_controller.dart';
import 'package:omex_admin_exam/core/constants/strings.dart';
import '../../../../core/constants/color.dart';
import 'controller/candidate_all_information_controller.dart';

// Import your new widgets
import 'widgets/personal_info_card.dart';
import 'widgets/education_card.dart';
import 'widgets/professional_info_card.dart';
import 'widgets/statistics_card.dart';
import 'widgets/interview_section_card.dart';
import 'widgets/status_card.dart';

class CandidateInformationScreen extends StatefulWidget {
  const CandidateInformationScreen({super.key});

  @override
  State<CandidateInformationScreen> createState() =>
      _CandidateInformationScreenState();
}

class _CandidateInformationScreenState
    extends State<CandidateInformationScreen> {
  late final CandidateAllInformationController controller;
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );

  @override
  void initState() {
    super.initState();
    controller = Get.put(CandidateAllInformationController());
    final args = Get.arguments;
    controller.initializeData(args['userId'], args['docId']);
  }

  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      child: SafeArea(
        top: false,
        child: Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            title: Text(allInformationText),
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
          body: SingleChildScrollView(
            child: StreamBuilder<DocumentSnapshot>(
              stream:
                  controller.addInterviewerData
                      .doc(controller.docId)
                      .snapshots(),
              builder: (context, userSnapshot) {
                if (userSnapshot.connectionState == ConnectionState.waiting)
                  return _buildLoadingWidget();
                if (userSnapshot.hasError)
                  return _buildErrorWidget(userSnapshot.error.toString());
                if (!userSnapshot.hasData || userSnapshot.data?.data() == null)
                  return _buildNoDataWidget();

                var userData =
                    userSnapshot.data!.data() as Map<String, dynamic>;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Personal Info
                    PersonalInfoCard(userData: userData),

                    // 2. Education
                    EducationCard(userData: userData),

                    // 3. Professional Info
                    ProfessionalInfoCard(userData: userData),

                    // 4. Statistics (only if in review)
                    if (userData['verification_status'] == 'in_review')
                      StatisticsCard(controller: controller),

                    // 5. Interview Section
                    InterviewSectionCard(
                      controller: controller,
                      userData: userData,
                    ),

                    // 6. Application Status
                    ApplicationStatusCard(
                      userData: userData,
                      controller: controller,
                    ),

                    const SizedBox(height: 20),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return SizedBox(
      height: 400,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
            ),
            const SizedBox(height: 16),
            Text(
              'Loading candidate information...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Text("Error: $error", style: const TextStyle(color: Colors.red)),
    );
  }

  Widget _buildNoDataWidget() {
    return const Center(child: Text("No Data Found"));
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/core/common/utils.dart';
import 'package:omex_admin_exam/core/constants/color.dart';
import 'package:omex_admin_exam/interviewer/model/language_model.dart';

import '../../../admin/controller/data_mode_controller.dart';
import '../../controller/registration_controller.dart';
import '../../model/education_model.dart';
import 'widgets/education_info_widget.dart';
import 'widgets/personal_info_widget.dart';
import 'widgets/professional_info_widget.dart';

class RegistrationScreen extends StatefulWidget {
  final String? documentId;
  final Map<String, dynamic>? existingData;

  const RegistrationScreen({super.key, this.documentId, this.existingData});

  @override
  State<RegistrationScreen> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationScreen> {
  final controller = Get.put(RegistrationController());
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );
  final DataModeInterviewPanelController dataModeInterviewPanelController =
      Get.put(DataModeInterviewPanelController());
  CollectionReference get languagesCollection => FirebaseFirestore.instance
      .collection(dataModeInterviewPanelController.mainAdminRootName)
      .doc('programming_languages')
      .collection("languages");
  CollectionReference get expLevelCollection => FirebaseFirestore.instance
      .collection(dataModeInterviewPanelController.mainAdminRootName)
      .doc('experience_levels')
      .collection("levels");

  @override
  void initState() {
    super.initState();
    if (widget.existingData != null) {
      final data = widget.existingData!;
      controller.nameController.text = data['name'] ?? '';
      controller.emailController.text = data['email'] ?? '';
      controller.mobileController.text = data['mobile'] ?? '';
      controller.dobController.text = data['dob'] ?? '';
      controller.addressController.text = data['address'] ?? '';
      controller.totalExpController.text = data['total_experience'] ?? '';
      controller.gender.value = data['gender'] ?? '';

      if (data['language_id'] != null && data['language'] != null) {
        controller.languageId.value = data['language_id'];
        controller.langName.value = data['language'];
        controller.selectedLanguage.value = Language(
          languageId: data['language_id'],
          name: data['language'],
          addedBy: '',
        );
      }

      // Set experience level
      if (data['experience_level'] != null) {
        controller.experienceLevel.value = data['experience_level'];
      }

      // Load educations
      if (data['educations'] != null) {
        final List educationsData = data['educations'];
        controller.educations.value =
            educationsData.map((e) {
              return EducationModel(
                course: e['course'] ?? '',
                institute: e['institute'] ?? '',
                cgpa: e['cgpa'] ?? '',
                year: e['year'] ?? '',
              );
            }).toList();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: Text(
            "Interviewer Registration",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.red,
          automaticallyImplyLeading: false,
        ),
        body: Form(
          key: controller.formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(spaceBWField),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PersonalInfoWidget(),
                const SizedBox(height: spaceBWSection),
                ProfessionalInfoWidget(),
                const SizedBox(height: spaceBWSection),
                EducationInfoWidget(),
                const SizedBox(height: spaceBWSection),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: Obx(
                    () => ElevatedButton(
                      onPressed:
                          controller.isLoading.value
                              ? null
                              : () => controller.submitForm(
                                documentId: widget.documentId,
                              ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child:
                          controller.isLoading.value
                              ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                  strokeWidth: 3,
                                ),
                              )
                              : const Text(
                                "Save Registration",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                    ),
                  ),
                ),

                const SizedBox(height: spaceBWField),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

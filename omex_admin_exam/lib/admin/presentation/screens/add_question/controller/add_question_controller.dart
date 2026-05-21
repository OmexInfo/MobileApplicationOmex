import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/utils/custom_snackbar.dart';
import '../../../../controller/data_mode_controller.dart';

class AddQuestionController extends GetxController {
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );

  CollectionReference get languagesCollection => FirebaseFirestore.instance
      .collection(dataModeAdminPanelController.mainAdminRootName)
      .doc('programming_languages')
      .collection("languages");
  CollectionReference get levelCollection => FirebaseFirestore.instance
      .collection(dataModeAdminPanelController.mainAdminRootName)
      .doc('experience_levels')
      .collection("levels");
  CollectionReference get questionsCollection => FirebaseFirestore.instance
      .collection(dataModeAdminPanelController.mainAdminRootName)
      .doc('questions')
      .collection('question');

  String? selectedLanguage;
  String? selectedLanguageDocId;
  String? selectedLevelDocId;
  String? selectedQuestionType = 'mcq';
  bool isLoadingLevels = false;
  List<String> selectedLevels = [];

  final TextEditingController questionController = TextEditingController();
  final TextEditingController option1Controller = TextEditingController();
  final TextEditingController option2Controller = TextEditingController();
  final TextEditingController option3Controller = TextEditingController();
  final TextEditingController option4Controller = TextEditingController();
  String? correctOption;
  bool? isTrue = true;

  final formKey = GlobalKey<FormState>();

  Future<void> saveQuestion() async {
    final now = DateTime.now();
    final date =
        "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}";
    final time =
        "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";

    if (!formKey.currentState!.validate()) {
      return;
    }

    if (selectedLanguage == null) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Please select a programming language..!',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    if (selectedLevels.isEmpty) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Please select at least one level..!',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    if (selectedQuestionType == 'true_false' && isTrue == null) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Please select True or False..!',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    String questionId = questionsCollection.doc().id;

    Map<String, dynamic> questionData = {
      'question_id': questionId,
      'language_id': selectedLanguageDocId,
      'language': selectedLanguage,
      'levels': selectedLevels,
      'question_type': selectedQuestionType,
      'question_text': questionController.text.trim(),
      'added_by': FirebaseAuth.instance.currentUser!.email,
      'created_at': "$date $time",
      'updated_at': "$date $time",
    };

    if (selectedQuestionType == 'mcq') {
      questionData['options'] = [
        option1Controller.text.trim(),
        option2Controller.text.trim(),
        option3Controller.text.trim(),
        option4Controller.text.trim(),
      ];
      questionData['correct_option'] = correctOption;
    } else if (selectedQuestionType == 'true_false') {
      questionData['correct_answer'] = isTrue;
    }

    try {
      await questionsCollection.doc(questionId).set(questionData);

      SnackbarUtil.show(
        title: 'Success',
        message: 'Question added successfully!',
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );

      questionController.clear();
      option1Controller.clear();
      option2Controller.clear();
      option3Controller.clear();
      option4Controller.clear();

      correctOption = null;
      isTrue = null;
      selectedQuestionType = 'mcq';
      selectedLevels = [];
      selectedLanguage = null;
      selectedLanguageDocId = null;
    } catch (e) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Failed to add question: ${e.toString()}',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }
}

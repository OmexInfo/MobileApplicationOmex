import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../../common/get_firebase_collection.dart';
import '../../../../controller/data_mode_controller.dart';

class AllQuestionController extends GetxController {
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );
  final TextEditingController searchController = TextEditingController();
  String get languagesPath =>
      '${dataModeAdminPanelController.mainAdminRootName}/programming_languages/languages';
  String get levelsPath =>
      '${dataModeAdminPanelController.mainAdminRootName}/experience_levels/levels';

  CollectionReference get questionsCollection => FirebaseFirestore.instance
      .collection(dataModeAdminPanelController.mainAdminRootName)
      .doc('questions')
      .collection('question');

  // Observables
  final Rx<String?> selectedLanguage = Rx<String?>(null);
  final Rx<String?> selectedLevel = Rx<String?>(null);
  final Rx<String?> selectedType = Rx<String?>(null);
  final RxString searchText = ''.obs;

  // CHANGED: Make isLoading reactive so Obx can listen to it
  final RxBool isLoading = false.obs;

  // Animation State
  late AnimationController filterAnimationController;
  late Animation<double> filterAnimation;
  bool isFilterExpanded = false;

  List<String> languagesList = [];
  List<String> levelsList = [];
  List<String> questionTypes = ['mcq', 'true_false', 'question_only'];

  @override
  void onClose() {
    // ADD THIS: Clean up the controller when the screen is closed
   }

  Future<void> loadFilterData() async {
    isLoading.value = true;

    try {
      final futures = await Future.wait([
        fetchStringListFromCollection(
          collectionPath: languagesPath,
          fieldName: 'name',
        ),
        fetchStringListFromCollection(
          collectionPath: levelsPath,
          fieldName: 'add_levels',
        ),
      ]);

      languagesList = futures[0];
      levelsList = futures[1];
    } catch (e) {
      showErrorSnackBar('Failed to load filter data: $e');
    } finally {
      isLoading.value = false; // CHANGED: use .value
      update(); // Still useful to update the dropdown lists in the UI if GetBuilder is used there
    }
  }

  List<DocumentSnapshot> filterQuestions(List<DocumentSnapshot> questions) {
    return questions.where((doc) {
      final data = doc.data() as Map<String, dynamic>?;
      if (data == null) return false;

      final questionText =
          data['question_text']?.toString().toLowerCase() ?? '';

      final matchesLanguage =
          selectedLanguage.value == null ||
          selectedLanguage.value == data['language'];

      final matchesLevel =
          selectedLevel.value == null ||
          (data['levels'] is List
              ? (data['levels'] as List).contains(selectedLevel.value)
              : data['levels'] == selectedLevel.value);

      final matchesType =
          selectedType.value == null ||
          selectedType.value == data['question_type'];

      final matchesSearch =
          searchText.value.isEmpty ||
          questionText.contains(searchText.value.toLowerCase());

      return matchesLanguage && matchesLevel && matchesType && matchesSearch;
    }).toList();
  }

  void toggleFilters() {
    isFilterExpanded = !isFilterExpanded;
    if (isFilterExpanded) {
      filterAnimationController.forward();
    } else {
      filterAnimationController.reverse();
    }
    update(['filter_icon']);
  }

  void clearAllFilters() {
    selectedLanguage.value = null;
    selectedLevel.value = null;
    selectedType.value = null;

    // ADD THIS: Clear the text field visually and the reactive variable
    searchController.clear();
    searchText.value = '';

    update();
  }
  bool get hasActiveFilters =>
      selectedLanguage.value != null ||
      selectedLevel.value != null ||
      selectedType.value != null;

  int get activeFilterCount {
    int count = 0;
    if (selectedLanguage.value != null) count++;
    if (selectedLevel.value != null) count++;
    if (selectedType.value != null) count++;
    return count;
  }

  void showErrorSnackBar(String message) {
    Get.snackbar(
      "Error",
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../core/utils/custom_snackbar.dart';
import '../../../../controller/data_mode_controller.dart';

class CandidateAllInformationController extends GetxController {
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );
  CollectionReference get addInterviewerData => FirebaseFirestore.instance
      .collection(dataModeAdminPanelController.mainUserRootName)
      .doc('interviewer')
      .collection('registration');
  RxInt totalQuestions = 0.obs;

  late String userId;
  late String docId;

  var checkCount = 0.obs;
  var removeCount = 0.obs;
  RxMap questionStates = {}.obs;

  void initializeData(String userIdParam, String docIdParam) {
    userId = userIdParam;
    docId = docIdParam;
    _resetStates();
    _loadExistingStates();
  }

  void _resetStates() {
    questionStates.clear();
    checkCount.value = 0;
    removeCount.value = 0;
  }

  Future<void> _loadExistingStates() async {
    try {
      var answersSnapshot =
          await FirebaseFirestore.instance
              .collection(dataModeAdminPanelController.mainUserRootName)
              .doc('user_answer')
              .collection('answers')
              .where('user_id', isEqualTo: userId)
              .get();

      if (answersSnapshot.docs.isNotEmpty) {
        String userAnswerDocId = answersSnapshot.docs.first.id;
        DocumentSnapshot userAnswersDoc =
            await FirebaseFirestore.instance
                .collection(dataModeAdminPanelController.mainUserRootName)
                .doc('user_answer')
                .collection('answers')
                .doc(userAnswerDocId)
                .get();

        if (userAnswersDoc.exists) {
          Map<String, dynamic>? docData =
              userAnswersDoc.data() as Map<String, dynamic>?;
          if (docData != null &&
              docData.containsKey('answers') &&
              docData['answers'] is List) {
            List<dynamic> currentAnswersData = List.from(docData['answers']);

            // Set total questions
            totalQuestions.value = currentAnswersData.length;

            for (var i = 0; i < currentAnswersData.length; i++) {
              String questionId = '${userAnswersDoc.id}_$i';
              var questionDetails =
                  currentAnswersData[i] is Map<String, dynamic>
                      ? currentAnswersData[i] as Map<String, dynamic>
                      : <String, dynamic>{};

              String status = questionDetails['status'] ?? 'not_reviewed';
              if (status == 'approved') {
                questionStates[questionId] = 'approved';
                checkCount.value++;
              } else if (status == 'rejected') {
                questionStates[questionId] = 'rejected';
                removeCount.value++;
              }
            }
          }
        }
      }
    } catch (e) {
      print('Error loading existing states: $e');
    }
  }

  @override
  void onClose() {
    _resetStates();
    super.onClose();
  }

  void handleCheck(String questionId, Map<String, dynamic> questionData) {
    if (questionStates[questionId] == 'rejected') {
      removeCount.value--;
    }
    if (questionStates[questionId] != 'approved') {
      checkCount.value++;
    }
    questionStates[questionId] = 'approved';
    _updateQuestionStatusInFirestore(questionId, 'approved');
  }

  void handleRemove(String questionId, Map<String, dynamic> questionData) {
    if (questionStates[questionId] == 'approved') {
      checkCount.value--;
    }

    if (questionStates[questionId] != 'rejected') {
      removeCount.value++;
    }
    questionStates[questionId] = 'rejected';
    _updateQuestionStatusInFirestore(questionId, 'rejected');
  }

  Future<void> _updateQuestionStatusInFirestore(
    String questionId,
    String status,
  ) async {
    try {
      var answersSnapshot =
          await FirebaseFirestore.instance
              .collection(dataModeAdminPanelController.mainUserRootName)
              .doc('user_answer')
              .collection('answers')
              .where('user_id', isEqualTo: userId)
              .get();

      if (answersSnapshot.docs.isNotEmpty) {
        String userAnswerDocId = answersSnapshot.docs.first.id;
        DocumentReference userAnswersDocRef = FirebaseFirestore.instance
            .collection(dataModeAdminPanelController.mainUserRootName)
            .doc('user_answer')
            .collection('answers')
            .doc(userAnswerDocId);

        DocumentSnapshot userAnswersDoc = await userAnswersDocRef.get();

        if (userAnswersDoc.exists) {
          Map<String, dynamic>? docData =
              userAnswersDoc.data() as Map<String, dynamic>?;
          if (docData != null &&
              docData.containsKey('answers') &&
              docData['answers'] is List) {
            List<dynamic> currentAnswersData = List.from(docData['answers']);
            int questionIndex = int.tryParse(questionId.split('_').last) ?? -1;

            if (questionIndex >= 0 &&
                questionIndex < currentAnswersData.length) {
              (currentAnswersData[questionIndex]
                      as Map<String, dynamic>)['status'] =
                  status;
              await userAnswersDocRef.update({'answers': currentAnswersData});
            }
          }
        }
      }
    } catch (e) {
      print('Error updating question status in Firestore: $e');
    }
  }

  Future<void> saveUserHistory() async {
    try {
      var answersSnapshot =
          await FirebaseFirestore.instance
              .collection(dataModeAdminPanelController.mainUserRootName)
              .doc('user_answer')
              .collection('answers')
              .where('user_id', isEqualTo: userId)
              .get();

      List<dynamic> answersList = [];
      List<Map<String, dynamic>> allQuestionsForHistory = [];

      if (answersSnapshot.docs.isNotEmpty) {
        String userAnswerDocId = answersSnapshot.docs.first.id;
        DocumentSnapshot userAnswersDoc =
            await FirebaseFirestore.instance
                .collection(dataModeAdminPanelController.mainUserRootName)
                .doc('user_answer')
                .collection('answers')
                .doc(userAnswerDocId)
                .get();

        if (userAnswersDoc.exists) {
          Map<String, dynamic>? docData =
              userAnswersDoc.data() as Map<String, dynamic>?;
          if (docData != null &&
              docData.containsKey('answers') &&
              docData['answers'] is List) {
            List<dynamic> currentAnswersData = List.from(docData['answers']);
            answersList.addAll(currentAnswersData);

            for (var i = 0; i < currentAnswersData.length; i++) {
              String questionId = '${userAnswersDoc.id}_$i';
              var questionDetails =
                  currentAnswersData[i] is Map<String, dynamic>
                      ? currentAnswersData[i] as Map<String, dynamic>
                      : <String, dynamic>{};

              questionDetails['status'] =
                  questionStates[questionId] ?? 'not_reviewed';
              allQuestionsForHistory.add(questionDetails);

              currentAnswersData[i] = questionDetails;
            }

            docData['answers'] = currentAnswersData;
          }
        }
      }

      int totalQuestions = questionStates.length;
      int correctCount = checkCount.value;
      int incorrectCount = removeCount.value;

      if (answersSnapshot.docs.isNotEmpty) {
        String userAnswerDocId = answersSnapshot.docs.first.id;
        await FirebaseFirestore.instance
            .collection(dataModeAdminPanelController.mainUserRootName)
            .doc('user_answer')
            .collection('answers')
            .doc(userAnswerDocId)
            .update({
              'counts': {
                'correct': correctCount,
                'incorrect': incorrectCount,
                'total': totalQuestions,
              },
              'answers': allQuestionsForHistory,
              'review_timestamp': FieldValue.serverTimestamp(),
            });
      }

      SnackbarUtil.show(
        title: "Success",
        message: "User history saved successfully.",
        backgroundColor: Colors.green,
      );
    } catch (e) {
      SnackbarUtil.show(
        title: "Error",
        message: "Failed to save user history.",
        backgroundColor: Colors.redAccent,
      );
    }
  }

  Future<void> handleInReviewTap(BuildContext context) async {
    final answersSnapshot =
        await FirebaseFirestore.instance
            .collection(dataModeAdminPanelController.mainUserRootName)
            .doc('user_answer')
            .collection('answers')
            .where('user_id', isEqualTo: userId)
            .get();
    int totalQuestions = 0;
    if (answersSnapshot.docs.isNotEmpty) {
      final firstDocData = answersSnapshot.docs.first.data();
      if (firstDocData.containsKey('answers') &&
          firstDocData['answers'] is List) {
        final answersData = firstDocData['answers'] as List;
        totalQuestions = answersData.length;
      }
    }

    if (totalQuestions > 0 &&
        checkCount.value + removeCount.value == totalQuestions) {
      String? approverName = await showDialog<String>(
        context: context,
        builder: (BuildContext context) {
          TextEditingController controller = TextEditingController();
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            contentPadding: const EdgeInsets.all(24),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.check_circle_outline,
                        color: Colors.green.shade600,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Confirm Approval',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Text(
                  'Please enter your name to confirm this approval action.',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 20),

                TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    labelText: 'Approver Name',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: Colors.green.shade600,
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  textCapitalization: TextCapitalization.words,
                  autofocus: true,
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Get.back(),
                style: TextButton.styleFrom(
                  elevation: 0,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: Colors.grey, width: 1),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cancel_outlined, color: Colors.grey.shade700),
                    SizedBox(width: 8),
                    Text(
                      'Cancel',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  final approverName = controller.text.trim();
                  if (approverName.isNotEmpty) {
                    await saveUserHistory();

                    await addInterviewerData.doc(docId).update({
                      'verification_status': 'approved',
                      'approved_timestamp': FieldValue.serverTimestamp(),
                      'approved_by': approverName,
                    });

                    Get.back();
                    Get.back();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Approve',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
    } else {
      String message = "Please review all questions before approving.";
      if (totalQuestions == 0) {
        message = "No questions found for this user. Cannot approve.";
      } else if (checkCount.value + removeCount.value != totalQuestions) {
        message =
            "Not all questions have been reviewed. Please check all questions.";
      }
      SnackbarUtil.show(
        title: "Error",
        message: message,
        backgroundColor: Colors.redAccent,
      );
    }
  }

  void handleIncorrectButtonTap(
    String questionId,
    Map<String, dynamic> answer,
  ) {
    String correctAnswerText = answer['correct_answer']?.toString() ?? '';
    if (answer['selected_answer']?.toString() == correctAnswerText) {
      SnackbarUtil.show(
        title: 'Warning',
        message:
            "The answer is correct, but you clicked on an incorrect option. Please note this.",
        backgroundColor: Colors.orangeAccent,
      );
    }
    handleRemove(questionId, answer);
  }
}

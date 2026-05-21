import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/admin/controller/data_mode_controller.dart';
import '../controller/candidate_all_information_controller.dart';
import 'common_info_widgets.dart';

class InterviewSectionCard extends StatelessWidget {
  final CandidateAllInformationController controller;
  final Map<String, dynamic> userData;
  final DataModeAdminPanelController dataModeController = Get.find();

  InterviewSectionCard({
    super.key,
    required this.controller,
    required this.userData,
  });

  @override
  Widget build(BuildContext context) {
    return CommonInfoCard(
      title: "Interview Question And Answer",
      icon: Icons.assessment_outlined,
      children: [
        StreamBuilder<QuerySnapshot>(
          stream:
              FirebaseFirestore.instance
                  .collection(dataModeController.mainUserRootName)
                  .doc('user_answer')
                  .collection('answers')
                  .where('user_id', isEqualTo: controller.userId)
                  .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Container(
                padding: const EdgeInsets.all(40),
                child: const Center(child: CircularProgressIndicator()),
              );
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(
                child: Container(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    children: [
                      Icon(
                        Icons.quiz_outlined,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Interview Data Available',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This candidate has\'t completed any interviews yet.',
                        style: TextStyle(color: Colors.grey[500]),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              child: Column(
                children:
                    snapshot.data!.docs
                        .map((doc) => _buildInterviewDoc(context, doc))
                        .toList(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildInterviewDoc(BuildContext context, QueryDocumentSnapshot doc) {
    final answers = (doc.data() as Map<String, dynamic>)['answers'] as List;
    controller.totalQuestions = answers.length.obs;
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (answers.isNotEmpty)
                _buildBadge("Total Question : ${answers.length}"),
              // _buildBadge("Duration : ${userData['exam_duration'] ?? '00:00'}"),
            ],
          ),
          const SizedBox(height: 16),
          ...answers.asMap().entries.map((entry) {
            final index = entry.key;
            final answer = entry.value;
            final questionId = '${doc.id}_$index';
            return _buildQuestionCard(questionId, answer, index);
          }),
        ],
      ),
    );
  }

  Widget _buildBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey[700],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(
    String questionId,
    Map<String, dynamic> answer,
    int index,
  ) {
    return Obx(
      () => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:
              controller.questionStates[questionId] == 'approved'
                  ? Colors.green[50]
                  : controller.questionStates[questionId] == 'rejected'
                  ? Colors.red[50]
                  : Colors.amber[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                controller.questionStates[questionId] == 'approved'
                    ? Colors.green
                    : controller.questionStates[questionId] == 'rejected'
                    ? Colors.red
                    : Colors.amber,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Q${index + 1}. ${answer['question']}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            if (answer['options'] != null && answer['options'] is List) ...[
              const SizedBox(height: 12),
              ...((answer['options'] as List).asMap().entries.map((
                optionEntry,
              ) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    '${String.fromCharCode(65 + optionEntry.key)}. ${optionEntry.value}',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                );
              }).toList()),
            ],
            const SizedBox(height: 12),
            // ... Logic for Answers display ...
            Row(
              children: [
                Expanded(
                  child: _buildAnswerText(
                    'Candidate\'s Answer:',
                    answer['selected_answer']?.toString() ?? 'No answer',
                  ),
                ),
                if (answer['question_type'] != 'question_only') ...[
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildAnswerText(
                      'Correct Answer:',
                      answer['correct_answer']?.toString() ?? 'Not specified',
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildActionButton(true, questionId, answer)),
                const SizedBox(width: 12),
                Expanded(child: _buildActionButton(false, questionId, answer)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerText(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.black)),
      ],
    );
  }

  Widget _buildActionButton(
    bool isApprove,
    String questionId,
    Map<String, dynamic> answer,
  ) {
    final isSelected =
        isApprove
            ? controller.questionStates[questionId] == 'approved'
            : controller.questionStates[questionId] == 'rejected';

    return ElevatedButton.icon(
      onPressed:
          () =>
              isApprove
                  ? controller.handleCheck(questionId, answer)
                  : controller.handleIncorrectButtonTap(questionId, answer),
      icon: Icon(
        isSelected
            ? (isApprove ? Icons.check_circle : Icons.cancel)
            : (isApprove ? Icons.check : Icons.close),
        color: Colors.white,
        size: 20,
      ),
      label: Text(
        isSelected
            ? 'SELECTED'
            : (isApprove ? 'Mark Correct' : 'Mark Incorrect'),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor:
            isSelected
                ? (isApprove ? Colors.green[700] : Colors.red[700])
                : (isApprove ? Colors.green : Colors.red),
        padding: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

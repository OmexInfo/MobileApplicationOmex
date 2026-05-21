import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/admin/routes/admin_route.dart';
import 'package:omex_admin_exam/common/delete_confirm_dialog.dart';
import '../../../../../common/question_card.dart';
import '../../../../../core/utils/custom_snackbar.dart';
import '../controller/all_question_controller.dart';
import 'status_widgets.dart';

class QuestionsListCard extends StatelessWidget {
  final AllQuestionController controller;
  final bool isTablet;

  const QuestionsListCard({
    super.key,
    required this.controller,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 16 : 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: isTablet ? 15 : 10),
            Row(
              children: [
                SizedBox(width: isTablet ? 12 : 8),
                Icon(Icons.quiz, color: Colors.red, size: isTablet ? 28 : 24),
                SizedBox(width: isTablet ? 12 : 8),
                Text(
                  "All Questions",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: isTablet ? 20 : 16,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            SizedBox(height: isTablet ? 15 : 10),
            Container(
              constraints: BoxConstraints(
                minHeight: isTablet ? 500 : 400,
                maxHeight: isTablet ? 700 : 600,
              ),
              child: _buildQuestionsStream(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionsStream(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: controller.questionsCollection.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ErrorStateWidget(
            error: snapshot.error.toString(),
            onRetry: controller.loadFilterData,
            isTablet: isTablet,
          );
        }

        if (!snapshot.hasData) {
          return ShimmerLoadingList(isTablet: isTablet);
        }

        // WRAP ONLY THE FILTERED LIST INSIDE OBX
        return Obx(() {
          if (controller.isLoading.value) {
            return ShimmerLoadingList(isTablet: isTablet);
          }

          final questions = controller.filterQuestions(snapshot.data!.docs);

          if (questions.isEmpty) {
            return EmptyStateWidget(isTablet: isTablet);
          }

          return RefreshIndicator(
            onRefresh: controller.loadFilterData,
            color: Colors.red,
            child: ListView.separated(
              itemCount: questions.length,
              padding: EdgeInsets.only(bottom: isTablet ? 20 : 10),
              separatorBuilder: (_, __) => SizedBox(height: isTablet ? 16 : 12),
              itemBuilder:
                  (context, index) =>
                      _buildQuestionCard(context, questions[index], index),
            ),
          );
        });
      },
    );
  }

  Widget _buildQuestionCard(
    BuildContext context,
    DocumentSnapshot document,
    int index,
  ) {
    final questionData = document.data() as Map<String, dynamic>?;
    if (questionData == null) return const SizedBox.shrink();

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 50)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: QuestionCard(
          index: index + 1,
          questionData: questionData,
          questionId: document.id,
          onEdit:
              () => Get.toNamed(
                AdminAppRoutes.editQuestionScreen,
                arguments: {
                  'questionData': questionData,
                  'questionId': document.id,
                },
              ),
          onDelete:
              () => showDialog(
                context: context,
                builder:
                    (ctx) => DeleteConfirmDialog(
                      onConfirm: () => _deleteQuestion(document.id),
                    ),
              ),
        ),
      ),
    );
  }

  Future<void> _deleteQuestion(String questionId) async {
    try {
      await controller.questionsCollection.doc(questionId).delete();
      SnackbarUtil.show(
        title: 'Success',
        message: 'Question deleted successfully',
        backgroundColor: Colors.green,
      );
    } catch (error) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Failed to delete question',
        backgroundColor: Colors.red,
      );
    }
  }
}

import 'package:flutter/material.dart';

import '../core/constants/color.dart';

class QuestionCard extends StatelessWidget {
  final int index;
  final Map<String, dynamic> questionData;
  final String questionId;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const QuestionCard({
    required this.index,
    required this.questionData,
    required this.questionId,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildChip(
                  "$index" ?? 'N/A',
                  Icons.numbers,
                  Colors.black,
                ),
                const SizedBox(width: 10),
                _buildHeader(),
              ],
            ),
            const SizedBox(height: 16),
            _buildQuestionText(),
            const SizedBox(height: 16),
            if (questionData['question_type'] == 'mcq') MCQOptions(),
            if (questionData['question_type'] == 'true_false' &&
                questionData['correct_answer'] != null)
              _buildTrueFalseAnswer(),
            const SizedBox(height: 20),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    List<Widget> chips = [
      _buildChip(
        questionData['language'] ?? 'N/A',
        Icons.language,
        Colors.red.shade400,
      ),
    ];

    if (questionData['levels'] is List) {
      for (String levels in questionData['levels']) {
        chips.add(_buildChip(levels, Icons.bar_chart, Colors.red.shade400));
      }
    } else {
      chips.add(
        _buildChip(
          questionData['levels'] ?? 'N/A',
          Icons.bar_chart,
          Colors.red.shade400,
        ),
      );
    }

    chips.add(
      _buildChip(
        questionData['question_type'] ?? 'N/A',
        Icons.quiz,
        Colors.red.shade400,
      ),
    );

    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }

  Widget _buildChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionText() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
      ),
      child: Text(
        questionData['question_text'] ?? "No Question Text",
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: questionTextColor,
          height: 1.4,
        ),
      ),
    );
  }

  Widget MCQOptions() {
    final options = questionData['options'] as List<dynamic>?;
    if (options == null || options.isEmpty) {
      return const Text('No options available');
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.list, color: Colors.grey[700], size: 18),
              const SizedBox(width: 8),
              Text(
                "Options:",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...options.asMap().entries.map((entry) {
            final index = entry.key + 1;
            final option = entry.value.toString();
            final isCorrect =
                questionData['correct_option'] == index.toString();

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isCorrect ? Colors.green[50] : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isCorrect ? Colors.green : Colors.grey[300]!,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isCorrect ? Colors.green : Colors.grey[200],
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        index.toString(),
                        style: TextStyle(
                          color: isCorrect ? Colors.white : Colors.grey[700],
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      option,
                      style: TextStyle(
                        color: isCorrect ? Colors.green[800] : Colors.grey[800],
                        fontWeight:
                            isCorrect ? FontWeight.w500 : FontWeight.normal,
                      ),
                    ),
                  ),
                  if (isCorrect)
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 20,
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTrueFalseAnswer() {
    final answer = questionData['correct_answer'] as bool? ?? false;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: answer ? Colors.green[50] : Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: answer ? Colors.green : Colors.red),
      ),
      child: Row(
        children: [
          Icon(
            answer ? Icons.check_circle : Icons.cancel,
            color: answer ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 12),
          Text(
            "Answer: ${answer ? true : false}",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: answer ? Colors.green[800] : Colors.red[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _buildActionButton(
          icon: Icons.delete_outline,
          label: 'Delete',
          color: Colors.red,
          onPressed: onDelete,
        ),
        const SizedBox(width: 12),
        _buildActionButton(
          icon: Icons.edit_outlined,
          label: 'Edit',
          color: Colors.black87,
          onPressed: onEdit,
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

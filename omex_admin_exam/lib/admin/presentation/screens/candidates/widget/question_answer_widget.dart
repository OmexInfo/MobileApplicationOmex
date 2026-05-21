import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/color.dart';
import '../controller/candidate_history_controller.dart';
import 'section_container_widget.dart';

class QuestionAnswerWidget extends StatelessWidget {
  final CandidateHistoryController controller;

  const QuestionAnswerWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      icon: Icons.question_answer_rounded,
      title: 'Interview Questions & Answers',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Obx(
          () => ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: controller.answers.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _QuestionCard(
                answer: controller.answers[index],
                index: index,
                controller: controller,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final Map<String, dynamic> answer;
  final int index;
  final CandidateHistoryController controller;

  const _QuestionCard({
    required this.answer,
    required this.index,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final status = answer['status']?.toString().toLowerCase() ?? 'pending';
    final isApproved = status == 'approved';
    final isRejected = status == 'rejected';
    final questionType = answer['question_type']?.toString() ?? 'unknown';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color:
              isApproved
                  ? const Color(0xFF22C55E).withOpacity(0.4)
                  : isRejected
                  ? const Color(0xFFEF4444).withOpacity(0.4)
                  : const Color(0xFFE2E8F0),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardHeader(
            questionType: questionType,
            isApproved: isApproved,
            isRejected: isRejected,
            index: index,
            controller: controller,
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question
                _QuestionBox(index: index, answer: answer),

                // MCQ Options
                if (questionType == 'mcq' &&
                    answer['options'] != null &&
                    answer['options'] is List) ...[
                  const SizedBox(height: 12),
                  _OptionsSection(
                    options: answer['options'] as List<dynamic>,
                    selectedAnswer: answer['selected_answer']?.toString(),
                    correctAnswer: answer['correct_answer']?.toString(),
                  ),
                ],

                // Candidate Answer (non-MCQ)
                if (questionType != 'mcq' &&
                    answer['selected_answer'] != null) ...[
                  const SizedBox(height: 12),
                  _AnswerBox(
                    label: 'Candidate Answer',
                    value: answer['selected_answer']?.toString() ?? '',
                    icon: Icons.person_outline_rounded,
                  ),
                ],

                // Correct Answer (non-MCQ)
                if (questionType != 'mcq' &&
                    answer['correct_answer'] != null) ...[
                  const SizedBox(height: 8),
                  _AnswerBox(
                    label: 'Correct Answer',
                    value: answer['correct_answer']?.toString() ?? '',
                    icon: Icons.check_circle_outline_rounded,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Header ─────────────────────────────────────────────────────────────────

class _CardHeader extends StatelessWidget {
  final String questionType;
  final bool isApproved;
  final bool isRejected;
  final int index;
  final CandidateHistoryController controller;

  const _CardHeader({
    required this.questionType,
    required this.isApproved,
    required this.isRejected,
    required this.index,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
        border: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade300, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_typeIcon(questionType), size: 13, color: Colors.black),
                const SizedBox(width: 5),
                Text(
                  questionType.toUpperCase(),
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Action buttons
          _ActionButton(
            label: 'Approve',
            icon: Icons.check_rounded,
            active: isApproved,
            activeColor: const Color(0xFF22C55E),
            onTap:
                isApproved
                    ? null
                    : () => controller.updateAnswerStatus(index, 'Approved'),
          ),
          const SizedBox(width: 6),
          _ActionButton(
            label: 'Reject',
            icon: Icons.close_rounded,
            active: isRejected,
            activeColor: const Color(0xFFEF4444),
            onTap:
                isRejected
                    ? null
                    : () => controller.updateAnswerStatus(index, 'Rejected'),
          ),
        ],
      ),
    );
  }

  IconData _typeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'mcq':
        return Icons.radio_button_checked_rounded;
      case 'coding':
        return Icons.code_rounded;
      case 'essay':
        return Icons.edit_note_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }
}

// ─── Action Button ───────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final Color activeColor;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? activeColor : const Color(0xFFCBD5E1),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: active ? Colors.white : const Color(0xFF64748B),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : const Color(0xFF64748B),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Question Box ────────────────────────────────────────────────────────────

class _QuestionBox extends StatelessWidget {
  final int index;
  final Map<String, dynamic> answer;

  const _QuestionBox({required this.index, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              answer['question']?.toString() ?? '',
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1E293B),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Options Section ─────────────────────────────────────────────────────────

class _OptionsSection extends StatelessWidget {
  final List<dynamic> options;
  final String? selectedAnswer;
  final String? correctAnswer;

  const _OptionsSection({
    required this.options,
    this.selectedAnswer,
    this.correctAnswer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Options',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 8),
        ...options.asMap().entries.map((entry) {
          final i = entry.key;
          final option = entry.value.toString();
          final label = String.fromCharCode(65 + i);
          final isCorrect = option == correctAnswer;
          final isSelected = option == selectedAnswer;
          final isWrongSelected = isSelected && !isCorrect;

          Color borderColor = const Color(0xFFE2E8F0);
          Color bgColor = Colors.white;
          Color labelBg = const Color(0xFFE2E8F0);
          Color labelFg = const Color(0xFF64748B);

          if (isCorrect) {
            borderColor = const Color(0xFF22C55E);
            bgColor = const Color(0xFFF0FDF4);
            labelBg = const Color(0xFF22C55E);
            labelFg = Colors.white;
          } else if (isWrongSelected) {
            borderColor = const Color(0xFFEF4444);
            bgColor = const Color(0xFFFFF1F2);
            labelBg = const Color(0xFFEF4444);
            labelFg = Colors.white;
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 7),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: labelBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: labelFg,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    option,
                    style: TextStyle(
                      fontSize: 13.5,
                      color:
                          isCorrect
                              ? const Color(0xFF15803D)
                              : isWrongSelected
                              ? const Color(0xFFB91C1C)
                              : const Color(0xFF334155),
                      fontWeight:
                          (isCorrect || isWrongSelected)
                              ? FontWeight.w600
                              : FontWeight.normal,
                    ),
                  ),
                ),
                if (isCorrect)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF22C55E),
                    size: 18,
                  ),
                if (isWrongSelected)
                  const Icon(
                    Icons.cancel_rounded,
                    color: Color(0xFFEF4444),
                    size: 18,
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

// ─── Answer Box ──────────────────────────────────────────────────────────────

class _AnswerBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _AnswerBox({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isNotEmpty ? value : 'Not provided',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

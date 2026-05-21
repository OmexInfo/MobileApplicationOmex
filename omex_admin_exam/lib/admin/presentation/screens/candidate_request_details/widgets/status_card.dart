import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/color.dart';
import '../../../../../core/utils/custom_snackbar.dart';
import '../../../../../notification_send.dart';
import '../controller/candidate_all_information_controller.dart';
import 'common_info_widgets.dart';

class ApplicationStatusCard extends StatelessWidget {
  final Map<String, dynamic> userData;
  final CandidateAllInformationController controller;
  // final NotificationSend _send = NotificationSend();

  ApplicationStatusCard({
    super.key,
    required this.userData,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    String currentStatus = userData['verification_status'] ?? 'unknown';
    return CommonInfoCard(
      title: 'Application Status',
      icon: Icons.verified_user,
      children: [
        if (userData['verification_status'] == 'pending')
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: _buildActionButtons(context),
          )
        else if (userData['verification_status'] == 'rejected')
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Text("This application is rejected."),
          )
        else
          _buildStatusButtons(currentStatus, context),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildDecisionButton(
            context: context,
            label: "Approve",
            color: Colors.green,
            icon: Icons.check,
            onTap: () async {
              String? approverName = await _showApproverDialog(
                context,
                "Approve",
              );
              if (approverName != null && approverName.isNotEmpty) {
                controller.addInterviewerData.doc(controller.docId).update({
                  'verification_status': 'in_progress',
                  'application_review_by': approverName,
                  'application_review_timestamp': FieldValue.serverTimestamp(),
                });
                // _send.sendNotificationToInterviewer(
                //   controller.docId,
                //   "Approved",
                //   "HR has approved your registration. Please start the exam.",
                // );
              }
            },
          ),
        ),
        const SizedBox(width: 12),
        // Expanded(
        //   child: _buildDecisionButton(
        //     context: context,
        //     label: "Reject",
        //     color: Colors.red,
        //     icon: Icons.close,
        //     onTap: () async {
        //       String? approverName = await _showApproverDialog(context, "Reject");
        //       if (approverName != null && approverName.isNotEmpty) {
        //         controller.addInterviewerData.doc(controller.docId).update({
        //           'verification_status': 'rejected',
        //           'approved_by': approverName,
        //           'approved_timestamp': FieldValue.serverTimestamp(),
        //         });
        //         _send.sendNotificationToInterviewer(controller.docId, "Rejected", "Your interview registration is rejected by HR.");
        //         SnackbarUtil.show(title: 'Application Rejected', message: 'The candidate application has been rejected.', backgroundColor: Colors.redAccent);
        //       }
        //     },
        //   ),
        // ),
        Expanded(
          child: GestureDetector(
            onTap: () async {
              String? approverName = await _showApproverDialog(
                context,
                "Reject",
              );
              if (approverName != null && approverName.isNotEmpty) {
                controller.addInterviewerData.doc(controller.docId).update({
                  'verification_status': 'rejected',
                  'approved_by': approverName,
                  'approved_timestamp': FieldValue.serverTimestamp(),
                });
                // _send.sendNotificationToInterviewer(
                //   controller.docId,
                //   "Rejected",
                //   "Your interview registration is rejected by HR. Please contact HR or Administrator.",
                // );
                SnackbarUtil.show(
                  title: 'Application Rejected',
                  message: 'The candidate application has been rejected.',
                  backgroundColor: Colors.redAccent,
                );
              }
            },
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.close, color: Colors.white, size: 24),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      "Reject",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDecisionButton({
    required BuildContext context,
    required String label,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusButtons(String currentStatus, BuildContext context) {
    final isPhoneSize = MediaQuery.of(context).size.width < 600;
    final statusButtons = [
      StatusButton(status: 'in_progress', currentStatus: currentStatus),
      StatusButton(status: 'in_exam', currentStatus: currentStatus),
      StatusButton(
        status: 'in_review',
        currentStatus: currentStatus,
        onInReviewTap:
            currentStatus == 'in_review'
                ? () => controller.handleInReviewTap(context)
                : null,
      ),
      StatusButton(status: 'approved', currentStatus: currentStatus),
    ];

    if (isPhoneSize) {
      return Column(children: _buildTimeline(statusButtons, true));
    } else {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: _buildTimeline(statusButtons, false),
        ),
      );
    }
  }

  List<Widget> _buildTimeline(List<StatusButton> buttons, bool isVertical) {
    List<Widget> items = [];
    for (int i = 0; i < buttons.length; i++) {
      items.add(isVertical ? buttons[i] : Expanded(child: buttons[i]));
      if (i < buttons.length - 1) {
        items.add(
          isVertical
              ? Icon(
                Icons.keyboard_arrow_down,
                color: Colors.grey.shade400,
                size: 24,
              )
              : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Icon(
                  Icons.arrow_forward,
                  color: Colors.grey.shade400,
                  size: 20,
                ),
              ),
        );
      }
    }
    return items;
  }

  Future<String?> _showApproverDialog(BuildContext context, String action) {
    final TextEditingController controller = TextEditingController();

    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final isValid = controller.text.trim().isNotEmpty;

            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),

              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Confirm $action',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),

              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter your full name to authorize this action.',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: controller,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) {
                      if (isValid) {
                        Navigator.of(context).pop(controller.text.trim());
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Your name',
                      prefixIcon: const Icon(Icons.person_outline),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.black),
                  ),
                ),

                ElevatedButton(
                  onPressed:
                      isValid
                          ? () =>
                              Navigator.of(context).pop(controller.text.trim())
                          : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    disabledBackgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(action, style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class StatusButton extends StatelessWidget {
  final String status;
  final String currentStatus;
  final VoidCallback? onInReviewTap;

  const StatusButton({
    required this.status,
    required this.currentStatus,
    this.onInReviewTap,
  });

  @override
  Widget build(BuildContext context) {
    bool isActive = status == currentStatus;
    return GestureDetector(
      onTap: status == 'in_review' ? onInReviewTap : null,
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isActive ? primaryColor : Colors.grey,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_getStatusIcon(status), color: Colors.white, size: 24),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    _getStatusText(status),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.pending;
      case 'in_progress':
        return Icons.timelapse;
      case 'in_review':
        return Icons.visibility;
      case 'in_exam':
        return Icons.quiz;
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'Pending Review';
      case 'in_progress':
        return 'In Progress';
      case 'in_review':
        return 'In Review';
      case 'in_exam':
        return 'In Exam';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return 'Unknown';
    }
  }
}

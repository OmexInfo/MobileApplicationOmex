import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:omex_admin_exam/interviewer/screen/verification_screen.dart';

import '../../admin/controller/data_mode_controller.dart';
import '../../core/constants/color.dart';
import 'exam_que_screen.dart';
import 'interviewer_registration/interviewer_registration.dart';

class WelcomeScreen extends StatefulWidget {
  final String documentId;

  const WelcomeScreen({super.key, required this.documentId});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  final DataModeInterviewPanelController dataModeInterviewPanelController =
      Get.put(DataModeInterviewPanelController());

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            "OMEX INFOTECH",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          backgroundColor: Colors.red,
          actions: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.white),
              onPressed: () async {
                final docSnapshot =
                    await FirebaseFirestore.instance
                        .collection(
                          dataModeInterviewPanelController.mainUserRootName,
                        )
                        .doc('interviewer')
                        .collection('registration')
                        .doc(widget.documentId)
                        .get();

                if (docSnapshot.exists) {
                  final userData = docSnapshot.data() as Map<String, dynamic>;
                  Get.to(
                    () => RegistrationScreen(
                      documentId: widget.documentId,
                      existingData: userData,
                    ),
                  );
                } else {
                  Get.snackbar('Error', 'User data not found for editing.');
                }
              },
            ),
          ],
        ),
        body: StreamBuilder<DocumentSnapshot>(
          stream:
              FirebaseFirestore.instance
                  .collection(dataModeInterviewPanelController.mainUserRootName)
                  .doc('interviewer')
                  .collection('registration')
                  .doc(widget.documentId)
                  .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return loadingState();
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return errorState();
            }

            final userData = snapshot.data!.data() as Map<String, dynamic>;
            final bool isPending = userData['verification_status'] == 'pending';
            final bool isRejected =
                userData['verification_status'] == 'rejected';
            final bool inReview =
                userData['verification_status'] == 'in_review';
            final bool approved = userData['verification_status'] == 'approved';
            bool inProgress = false;
            if (userData['verification_status'] == 'in_progress' ||
                userData['verification_status'] == 'in_exam') {
              inProgress = true;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  welcomeHeader(userData),
                  const SizedBox(height: 24),
                  profileCard(userData),
                  const SizedBox(height: 24),
                  statusCard(
                    inProgress,
                    isRejected,
                    inReview,
                    approved,
                    isPending,
                    userData['verification_status'] == 'in_exam',
                  ),
                  const SizedBox(height: 24),
                  if (inReview || approved || isRejected)
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          Get.offAll(() => VerificationScreen());
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          foregroundColor: Colors.white,
                          elevation: 8,
                          shadowColor: Colors.blue.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.home_rounded),
                            SizedBox(width: 8),
                            Text(
                              "Back to Home",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  if (inReview || approved || isRejected)
                    const SizedBox.shrink()
                  else
                    actionButton(userData, inProgress),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ─── Loading State ────────────────────────────────────────────────────────

  Widget loadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
          ),
          const SizedBox(height: 16),
          Text(
            "Loading your profile...",
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  // ─── Error State ──────────────────────────────────────────────────────────

  Widget errorState() {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/animation/no_user.json',
            height: 400,
            width: 400,
            fit: BoxFit.contain,
          ),
          Text(
            "User not found",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.red[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Please contact HR regarding your account.",
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 300,
            height: 56,
            child: ElevatedButton(
              onPressed: () {
                Get.offAll(() => VerificationScreen());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
                elevation: 8,
                shadowColor: Colors.blue.withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.home_rounded),
                  const SizedBox(width: 8),
                  Text(
                    "Back to Home",
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Welcome Header ───────────────────────────────────────────────────────

  Widget welcomeHeader(Map<String, dynamic> userData) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryColor.withValues(alpha: 0.1),
            primaryColor.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.person, size: 40, color: primaryColor),
          ),
          const SizedBox(height: 16),
          Text(
            userData['name'] ?? 'User',
            style: TextStyle(
              color: primaryColor,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Profile Card ─────────────────────────────────────────────────────────

  Widget profileCard(Map<String, dynamic> userData) {
    return Card(
      elevation: 4,
      shadowColor: primaryColor.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person_outline, color: primaryColor),
                const SizedBox(width: 8),
                Text(
                  "Profile Information",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            infoRow(Icons.email_outlined, "Email", userData['email']),
            infoRow(Icons.phone_outlined, "Mobile", userData['mobile']),
            infoRow(Icons.cake_outlined, "Date of Birth", userData['dob']),
            infoRow(
              Icons.work_outline,
              "Experience Level",
              userData['experience_level'],
            ),
            infoRow(Icons.language_outlined, "Language", userData['language']),
            infoRow(
              Icons.timeline_outlined,
              "Total Experience",
              userData['total_experience'],
            ),
          ],
        ),
      ),
    );
  }

  Widget infoRow(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value ?? 'Not provided',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Status Card ──────────────────────────────────────────────────────────

  Widget statusCard(
    bool isInProgress,
    bool isRejected,
    bool inReview,
    bool approved,
    bool isPending,
    bool inExam,
  ) {
    Color statusColor;
    IconData statusIcon;
    String statusText;
    String statusDescription;

    if (isPending) {
      statusColor = Colors.amber;
      statusIcon = Icons.hourglass_empty;
      statusText = "Pending Review";
      statusDescription =
          "Your application is under review. We'll notify you once it is processed.";
    } else if (isInProgress) {
      statusColor = Colors.green;
      statusIcon = Icons.check_circle_outline;
      statusText = "Approved";
      statusDescription =
          "Your application has been approved. You can now proceed with the exam.";
    } else if (inExam) {
      statusColor = Colors.blue;
      statusIcon = Icons.pending_actions;
      statusText = "Exam In Progress";
      statusDescription = "You have started the exam. Please complete it.";
    } else if (isRejected) {
      statusColor = Colors.red;
      statusIcon = Icons.cancel_outlined;
      statusText = "Rejected";
      statusDescription =
          "Your application has been rejected. Please contact HR for more information.";
    } else if (inReview) {
      statusColor = Colors.black;
      statusIcon = Icons.dashboard;
      statusText = "Pending Review";
      statusDescription =
          "Candidate application is under review. HR check candidate answers.";
    } else if (approved) {
      statusColor = Colors.green;
      statusIcon = Icons.check_circle_outline;
      statusText = "Exam Finish";
      statusDescription =
          "The candidate has completed the entire exam. To view this candidate's details, please go to the admin panel.";
    } else {
      statusColor = Colors.red;
      statusIcon = Icons.close;
      statusText = "Something went wrong.";
      statusDescription = "Please meet HR.";
    }

    return Card(
      elevation: 1,
      shadowColor: statusColor.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: statusColor.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(statusIcon, size: 48, color: statusColor),
            const SizedBox(height: 12),
            Text(
              statusText,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              statusDescription,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ─── Action Button ────────────────────────────────────────────────────────

  Widget actionButton(Map<String, dynamic> userData, bool isActionable) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed:
            isActionable ? () => _showExamInstructionsDialog(userData) : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isActionable ? buttonColor : Colors.grey[300],
          foregroundColor: isActionable ? buttonTextColor : Colors.grey[600],
          elevation: isActionable ? 4 : 0,
          shadowColor: primaryColor.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          disabledBackgroundColor: Colors.grey[300],
          disabledForegroundColor: Colors.grey[600],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isActionable) ...[
              const Icon(Icons.play_arrow, size: 24),
              const SizedBox(width: 8),
            ],
            Text(
              isActionable
                  ? (userData['verification_status'] == 'in_exam'
                      ? "Resume Exam"
                      : "Start Exam")
                  : "Waiting for Approval",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  void _showExamInstructionsDialog(Map<String, dynamic> userData) {
    final List<Map<String, dynamic>> instructions =
        [
          {
            'text':
                'This examination is conducted under strict supervision. You are seated within CCTV-monitored areas.',
          },
          {
            'text':
                'The use of internet, mobile phones, smart devices, or any external assistance during the exam is strictly prohibited.',
          },
          {
            'text':
                'Accessing or attempting to access external devices (including mobile phones) will result in immediate disqualification.',
          },
          {
            'text':
                'Any suspicious activity recorded via CCTV will be reviewed and may result in cancellation of the exam.',
          },
        ].map((e) => {...e, 'checked': false}).toList();

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black38,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final int checkedCount =
                instructions.where((i) => i['checked'] == true).length;
            final bool allChecked = checkedCount == instructions.length;
            final double progress = checkedCount / instructions.length;

            return Center(
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.75,
                child: Dialog(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 0,
                  insetPadding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 40,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── Header ──────────────────────────────────────────
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 24, 16, 20),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: primaryColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.assignment_outlined,
                                  color: primaryColor,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Exam instructions',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF111111),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    const Text(
                                      'Read and acknowledge each instruction before proceeding',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Color(0xFF6B7280),
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.black,
                                      width: 1,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    size: 15,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ── Progress bar ─────────────────────────────────────
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: progress),
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOut,
                          builder:
                              (_, value, __) => LinearProgressIndicator(
                                value: value,
                                backgroundColor: primaryColor,
                                valueColor: const AlwaysStoppedAnimation(
                                  primaryColor,
                                ),
                                minHeight: 3,
                              ),
                        ),

                        // ── Instructions ─────────────────────────────────────
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                          child: Column(
                            children:
                                instructions.asMap().entries.map((entry) {
                                  final int i = entry.key;
                                  final item = entry.value;
                                  final bool isChecked =
                                      item['checked'] as bool;

                                  return GestureDetector(
                                    onTap:
                                        () => setDialogState(() {
                                          instructions[i]['checked'] =
                                              !isChecked;
                                        }),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 180,
                                      ),
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.white),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 180,
                                            ),
                                            width: 20,
                                            height: 20,
                                            margin: const EdgeInsets.only(
                                              top: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  isChecked
                                                      ? primaryColor
                                                      : Colors.white,
                                              border: Border.all(
                                                color:
                                                    isChecked
                                                        ? primaryColor
                                                        : Colors.black,
                                                width: 1.5,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child:
                                                isChecked
                                                    ? const Icon(
                                                      Icons.check,
                                                      size: 12,
                                                      color: Colors.white,
                                                    )
                                                    : null,
                                          ),
                                          const SizedBox(width: 12),
                                          // ── Label ────────────────────────────
                                          Expanded(
                                            child: Text(
                                              item['text'] as String,
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.black,
                                                height: 1.55,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                          ),
                        ),

                        // ── Footer ───────────────────────────────────────────
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                          child: Column(
                            children: [
                              AnimatedOpacity(
                                opacity: allChecked ? 0 : 1,
                                duration: const Duration(milliseconds: 200),
                                child: const Padding(
                                  padding: EdgeInsets.only(bottom: 12),
                                  child: Text(
                                    'Tap each item to acknowledge',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF9CA3AF),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed:
                                      allChecked
                                          ? () async {
                                            Navigator.pop(context);
                                            await _startExam(userData);
                                          }
                                          : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        allChecked
                                            ? primaryColor
                                            : const Color(0xFFF3F4F6),
                                    foregroundColor:
                                        allChecked
                                            ? Colors.white
                                            : const Color(0xFF9CA3AF),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    disabledBackgroundColor: const Color(
                                      0xFFF3F4F6,
                                    ),
                                    disabledForegroundColor: const Color(
                                      0xFF9CA3AF,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        allChecked
                                            ? Icons.arrow_forward_rounded
                                            : Icons.lock_outline_rounded,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        allChecked
                                            ? 'I agree — start exam'
                                            : 'Acknowledge all instructions',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (!allChecked) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE5E7EB),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            '$checkedCount / ${instructions.length}',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: Color(0xFF6B7280),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _startExam(Map<String, dynamic> userData) async {
    final currentStatus = userData['verification_status'];
    if (currentStatus == 'in_progress' || currentStatus == 'in_exam') {
      if (currentStatus == 'in_progress') {
        await FirebaseFirestore.instance
            .collection(dataModeInterviewPanelController.mainUserRootName)
            .doc('interviewer')
            .collection('registration')
            .doc(widget.documentId)
            .update({
              'verification_status': 'in_exam',
              'exam_start_time': FieldValue.serverTimestamp(),
            });
      }

      Get.offAll(
        () => ExamQueScreen(
          documentId: widget.documentId,
          selectedLanguageID: userData['language_id'],
          expLevel: userData['experience_level'],
        ),
      );
    }
  }
}

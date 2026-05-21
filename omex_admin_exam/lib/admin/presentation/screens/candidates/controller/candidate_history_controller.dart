import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/utils/custom_snackbar.dart';
import '../../../../controller/data_mode_controller.dart';

const _navy = PdfColor.fromInt(0xFF1A2E5A);
const _grey = PdfColor.fromInt(0xFF6B7280);
const _lightGrey = PdfColor.fromInt(0xFFF3F4F6);
const _borderGrey = PdfColor.fromInt(0xFFE5E7EB);
const _bodyText = PdfColor.fromInt(0xFF1F2937);
const _green = PdfColor.fromInt(0xFF16A34A);
const _red = PdfColor.fromInt(0xFFDC2626);
const _pageMargin = pw.EdgeInsets.symmetric(horizontal: 28, vertical: 20);

class CandidateHistoryController extends GetxController {
  final String userId;
  CandidateHistoryController({required this.userId});

  final DataModeAdminPanelController dataModeController = Get.find();

  var isLoading = true.obs;
  var userDetails = <String, dynamic>{}.obs;
  var answers = <Map<String, dynamic>>[].obs;
  var correctCount = 0.obs;
  var incorrectCount = 0.obs;
  var totalCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserDetailsAndAnswers();
  }

  // ─────────────────────────────────────────────
  //  DATA FETCHING
  // ─────────────────────────────────────────────

  Future<void> fetchUserDetailsAndAnswers() async {
    try {
      isLoading.value = true;

      final userDoc =
          await FirebaseFirestore.instance
              .collection(dataModeController.mainUserRootName)
              .doc('interviewer')
              .collection('registration')
              .doc(userId)
              .get();

      final answersSnapshot =
          await FirebaseFirestore.instance
              .collection(dataModeController.mainUserRootName)
              .doc('user_answer')
              .collection('answers')
              .where('user_id', isEqualTo: userId)
              .get();

      final userAnswersList =
          answersSnapshot.docs.map((doc) => doc.data()).toList();
      final userAnswerData =
          userAnswersList.isNotEmpty
              ? userAnswersList.first
              : <String, dynamic>{};

      userDetails.value = userDoc.data() ?? {};

      if (userAnswerData.isNotEmpty) {
        answers.value = List<Map<String, dynamic>>.from(
          userAnswerData['answers'] ?? [],
        );
        final counts = userAnswerData['counts'] ?? {};
        correctCount.value = counts['correct'] ?? 0;
        incorrectCount.value = counts['incorrect'] ?? 0;
        totalCount.value = counts['total'] ?? 0;
      }
    } catch (e) {
      SnackbarUtil.show(title: 'Error', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateAnswerStatus(int answerIndex, String newStatus) async {
    if (answerIndex >= answers.length) return;

    final oldStatus = answers[answerIndex]['status']?.toString().toLowerCase();
    final updatedAnswer = Map<String, dynamic>.from(answers[answerIndex]);
    updatedAnswer['status'] = newStatus;
    answers[answerIndex] = updatedAnswer;

    if (oldStatus == 'approved') correctCount.value--;
    if (oldStatus == 'rejected') incorrectCount.value--;
    if (newStatus.toLowerCase() == 'approved') correctCount.value++;
    if (newStatus.toLowerCase() == 'rejected') incorrectCount.value++;
    totalCount.value = correctCount.value + incorrectCount.value;

    try {
      final answersQuery =
          await FirebaseFirestore.instance
              .collection(dataModeController.mainUserRootName)
              .doc('user_answer')
              .collection('answers')
              .where('user_id', isEqualTo: userId)
              .limit(1)
              .get();

      if (answersQuery.docs.isNotEmpty) {
        await answersQuery.docs.first.reference.update({
          'answers': answers,
          'counts': {
            'correct': correctCount.value,
            'incorrect': incorrectCount.value,
            'total': totalCount.value,
          },
          'updated_at': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      fetchUserDetailsAndAnswers();
      SnackbarUtil.show(title: 'Error', message: 'Failed to update status');
    }
  }

  // ─────────────────────────────────────────────
  //  UTILITIES
  // ─────────────────────────────────────────────

  Future<void> launchMaps(String? address) async {
    final query = Uri.encodeComponent(address ?? 'Not specified');
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$query',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      SnackbarUtil.show(title: 'Error', message: 'Could not open the map.');
    }
  }

  Future<void> openMail(String mail) async {
    final uri = Uri(
      scheme: 'mailto',
      path: mail,
      queryParameters: {
        'subject': 'Exam Confirmation',
        'body': 'Exam Completed.',
      },
    );
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  // ─────────────────────────────────────────────
  //  PDF GENERATION
  // ─────────────────────────────────────────────

  Future<Uint8List> _generatePdfData() async {
    final pdf = pw.Document();

    final imageData = await rootBundle.load('assets/images/omexLogo.png');
    final imageBytes = imageData.buffer.asUint8List();
    final logo = pw.MemoryImage(imageBytes);

    // ── Page 1: Profile + Summary ──────────────────────────────────────
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: _pageMargin,
        header: (ctx) => _buildPageHeader(logo, ctx),
        footer: (ctx) => _buildPageFooter(ctx),
        build:
            (ctx) => [
              pw.SizedBox(height: 8),
              _sectionHeader('Personal Information'),
              pw.SizedBox(height: 6),
              _personalInfoGrid(),
              pw.SizedBox(height: 8),
              _sectionHeader('Education Background'),
              pw.SizedBox(height: 6),
              _educationCards(),
              pw.SizedBox(height: 8),
              _sectionHeader('Professional Information'),
              pw.SizedBox(height: 6),
              _professionalInfoRow(),
              pw.SizedBox(height: 8),
              _sectionHeader('Performance Summary'),
              pw.SizedBox(height: 6),
              _performanceSummaryBar(),
            ],
      ),
    );

    // ── Page 2+: Interview Q&A ──────────────────────────────────────────
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: _pageMargin,
        header: (ctx) => _buildPageHeader(logo, ctx),
        footer: (ctx) => _buildPageFooter(ctx),
        build:
            (ctx) => [
              _sectionHeader('Interview Assessment'),
              pw.SizedBox(height: 6),
              ..._questionAnswerList(),
            ],
      ),
    );

    return pdf.save();
  }

  // ─────────────────────────────────────────────
  //  PAGE HEADER
  // ─────────────────────────────────────────────

  pw.Widget _buildPageHeader(pw.MemoryImage logo, pw.Context ctx) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'CANDIDATE REPORT',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: _navy,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  userDetails['name'] ?? '',
                  style: pw.TextStyle(fontSize: 10, color: _grey),
                ),
              ],
            ),
            pw.SizedBox(height: 36, child: pw.Image(logo)),
          ],
        ),
        pw.SizedBox(height: 6),
        pw.Container(height: 1, color: _borderGrey),
        pw.SizedBox(height: 4),
      ],
    );
  }

  // ─────────────────────────────────────────────
  //  PAGE FOOTER
  // ─────────────────────────────────────────────

  pw.Widget _buildPageFooter(pw.Context ctx) {
    return pw.Column(
      children: [
        pw.Container(height: 1, color: _borderGrey),
        pw.SizedBox(height: 4),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Generated on ${DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now())}',
              style: pw.TextStyle(fontSize: 8, color: _grey),
            ),
            pw.Text(
              'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
              style: pw.TextStyle(fontSize: 8, color: _grey),
            ),
          ],
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  //  SECTION HEADER
  // ─────────────────────────────────────────────

  pw.Widget _sectionHeader(String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title.toUpperCase(),
          style: pw.TextStyle(
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            color: _navy,
            letterSpacing: 1,
          ),
        ),
        pw.SizedBox(height: 3),
        pw.Container(height: 1, color: _borderGrey),
      ],
    );
  }

  // ─────────────────────────────────────────────
  //  PERSONAL INFO GRID
  // ─────────────────────────────────────────────

  pw.Widget _personalInfoGrid() {
    final left = [
      _InfoPair('Full Name', userDetails['name'] ?? 'Not Provided'),
      _InfoPair('Email', userDetails['email'] ?? 'Not Provided'),
      _InfoPair('Phone', userDetails['mobile'] ?? 'Not Provided'),
      _InfoPair('Address', userDetails['address'] ?? 'Not Provided'),
    ];
    final right = [
      _InfoPair('Status', userDetails['verification_status'] ?? 'Not Provided'),
      _InfoPair('Date of Birth', userDetails['dob'] ?? 'Not Provided'),
      _InfoPair('Gender', userDetails['gender'] ?? 'Not Provided'),
      _InfoPair('Registered On', userDetails['created_at'] ?? 'Not Provided'),
    ];

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(child: _infoColumn(left)),
        pw.SizedBox(width: 20),
        pw.Expanded(child: _infoColumn(right)),
      ],
    );
  }

  pw.Widget _infoColumn(List<_InfoPair> items) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children:
          items
              .map(
                (item) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 6),
                  child: _infoCell(item.label, item.value),
                ),
              )
              .toList(),
    );
  }

  pw.Widget _infoCell(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: pw.TextStyle(fontSize: 7.5, color: _grey)),
        pw.SizedBox(height: 1),
        pw.Text(value, style: pw.TextStyle(fontSize: 9, color: _bodyText)),
      ],
    );
  }

  // ─────────────────────────────────────────────
  //  EDUCATION CARDS
  // ─────────────────────────────────────────────

  pw.Widget _educationCards() {
    final educations = userDetails['educations'] as List?;

    if (educations == null || educations.isEmpty) {
      return pw.Text(
        'No education information provided.',
        style: pw.TextStyle(fontSize: 9, color: _grey),
      );
    }

    return pw.Column(
      children:
          educations.map<pw.Widget>((edu) {
            final e = edu as Map<String, dynamic>;
            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 5),
              padding: const pw.EdgeInsets.all(7),
              decoration: pw.BoxDecoration(
                color: _lightGrey,
                borderRadius: pw.BorderRadius.circular(3),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        e['course'] ?? 'Unknown Course',
                        style: pw.TextStyle(
                          fontSize: 9.5,
                          fontWeight: pw.FontWeight.bold,
                          color: _bodyText,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        e['institute'] ?? 'Not Provided',
                        style: pw.TextStyle(fontSize: 8.5, color: _grey),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Year: ${e['year'] ?? 'N/A'}',
                        style: pw.TextStyle(fontSize: 8, color: _grey),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'CGPA: ${e['cgpa'] ?? 'N/A'}',
                        style: pw.TextStyle(fontSize: 8, color: _grey),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }

  // ─────────────────────────────────────────────
  //  PROFESSIONAL INFO ROW
  // ─────────────────────────────────────────────

  pw.Widget _professionalInfoRow() {
    final items = [
      _InfoPair('Language', userDetails['language'] ?? 'Not Provided'),
      _InfoPair(
        'Experience Level',
        userDetails['experience_level'] ?? 'Not Provided',
      ),
      _InfoPair(
        'Total Experience',
        userDetails['total_experience'] ?? 'Not Provided',
      ),
    ];

    return pw.Row(
      children:
          items
              .map(
                (item) => pw.Expanded(
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.only(right: 8),
                    child: _infoCell(item.label, item.value),
                  ),
                ),
              )
              .toList(),
    );
  }

  // ─────────────────────────────────────────────
  //  PERFORMANCE SUMMARY
  // ─────────────────────────────────────────────

  pw.Widget _performanceSummaryBar() {
    final total = totalCount.value > 0 ? totalCount.value : 1;
    final correctPct = correctCount.value / total;
    final remainingFlex = total - correctCount.value;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          children: [
            _statBox('Correct', correctCount.value.toString(), _green),
            pw.SizedBox(width: 10),
            _statBox('Incorrect', incorrectCount.value.toString(), _red),
            pw.SizedBox(width: 10),
            _statBox('Total', totalCount.value.toString(), _grey),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          '${(correctPct * 100).toStringAsFixed(1)}% correct',
          style: pw.TextStyle(fontSize: 8, color: _grey),
        ),
        pw.SizedBox(height: 3),
        pw.ClipRRect(
          horizontalRadius: 4,
          verticalRadius: 4,
          child: pw.Row(
            children: [
              if (correctCount.value > 0)
                pw.Expanded(
                  flex: correctCount.value,
                  child: pw.Container(height: 8, color: _green),
                ),
              if (remainingFlex > 0)
                pw.Expanded(
                  flex: remainingFlex,
                  child: pw.Container(height: 8, color: _borderGrey),
                ),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _statBox(String label, String value, PdfColor color) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 10),
        decoration: pw.BoxDecoration(
          color: _lightGrey,
          borderRadius: pw.BorderRadius.circular(3),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: color,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(label, style: pw.TextStyle(fontSize: 8, color: _grey)),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  Q&A LIST
  // ─────────────────────────────────────────────

  List<pw.Widget> _questionAnswerList() {
    final widgets = <pw.Widget>[];

    answers.asMap().entries.forEach((entry) {
      final index = entry.key;
      final answer = entry.value;
      final status = (answer['status'] ?? '').toString().toLowerCase();

      final isApproved = status == 'approved';
      final isRejected = status == 'rejected';
      final statusColor =
          isApproved
              ? _green
              : isRejected
              ? _red
              : _grey;
      final statusLabel =
          isApproved
              ? 'Correct'
              : isRejected
              ? 'Incorrect'
              : 'Pending';

      final candidateAnswer =
          (answer['selected_answer'] ?? '').toString().trim();
      final correctAnswer = (answer['correct_answer'] ?? '').toString().trim();
      final showCandidate =
          candidateAnswer.isNotEmpty && candidateAnswer != '_';
      final showCorrect = correctAnswer.isNotEmpty;

      // ── Question header (never split from its first line) ──
      widgets.add(
        pw.Container(
          padding: const pw.EdgeInsets.only(
            left: 7,
            right: 7,
            top: 5,
            bottom: 3,
          ),
          decoration: pw.BoxDecoration(
            color: _lightGrey,
            borderRadius: pw.BorderRadius.only(
              topLeft: const pw.Radius.circular(3),
              topRight: const pw.Radius.circular(3),
              bottomLeft: pw.Radius.circular(
                showCandidate || showCorrect ? 0 : 3,
              ),
              bottomRight: pw.Radius.circular(
                showCandidate || showCorrect ? 0 : 3,
              ),
            ),
          ),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                '${index + 1}. ',
                style: pw.TextStyle(
                  fontSize: 8.5,
                  fontWeight: pw.FontWeight.bold,
                  color: _navy,
                ),
              ),
              pw.Expanded(
                child: pw.Text(
                  answer['question'] ?? 'Not Provided',
                  style: pw.TextStyle(
                    fontSize: 8.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _bodyText,
                  ),
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Text(
                statusLabel,
                style: pw.TextStyle(
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ),
      );

      // ── Candidate answer (separate widget so it can reflow) ──
      if (showCandidate) {
        widgets.add(
          pw.Container(
            padding: const pw.EdgeInsets.only(
              left: 7,
              right: 7,
              top: 2,
              bottom: 2,
            ),
            color: _lightGrey,
            child: _answerRow('Candidate:', candidateAnswer, _bodyText),
          ),
        );
      }
      if (showCorrect) {
        widgets.add(
          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 2),
            padding: const pw.EdgeInsets.only(
              left: 7,
              right: 7,
              top: 2,
              bottom: 5,
            ),
            decoration: pw.BoxDecoration(
              color: _lightGrey,
              borderRadius: const pw.BorderRadius.only(
                bottomLeft: pw.Radius.circular(3),
                bottomRight: pw.Radius.circular(3),
              ),
            ),
            child: _answerRow('Correct:', correctAnswer, _green),
          ),
        );
      } else {
        // Add bottom margin to the last segment if no correct answer
        widgets.add(pw.SizedBox(height: 2));
      }
    });

    return widgets;
  }

  pw.Widget _answerRow(String prefix, String text, PdfColor color) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          prefix,
          style: pw.TextStyle(
            fontSize: 7.5,
            fontWeight: pw.FontWeight.bold,
            color: color,
          ),
        ),
        pw.SizedBox(width: 5),
        pw.Expanded(
          child: pw.Text(
            text,
            style: pw.TextStyle(fontSize: 7.5, color: _bodyText),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  //  SAVE / SHARE / PRINT
  // ─────────────────────────────────────────────

  Future<void> savePdfToDevice() async {
    try {
      final pdfBytes = await _generatePdfData();
      final fileName = userDetails['name'] ?? 'Candidate';
      await FileSaver.instance.saveFile(
        name: fileName,
        bytes: pdfBytes,
        mimeType: MimeType.pdf,
      );
      SnackbarUtil.show(title: 'Success', message: 'PDF saved successfully!');
    } catch (e) {
      SnackbarUtil.show(title: 'Error', message: 'Failed to save: $e');
    }
  }

  Future<void> sharePdf() async {
    final pdfBytes = await _generatePdfData();
    final tempFile = XFile.fromData(
      pdfBytes,
      name: 'Candidate_Report_${userDetails['name']}.pdf',
      mimeType: 'application/pdf',
    );
    await Share.shareXFiles([tempFile], text: 'Candidate Report');
  }

  Future<void> printPdf() async {
    final pdfBytes = await _generatePdfData();
    await Printing.layoutPdf(onLayout: (format) => pdfBytes);
  }
}

class _InfoPair {
  const _InfoPair(this.label, this.value);
  final String label;
  final String value;
}

import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../admin/controller/data_mode_controller.dart';
import '../../core/constants/color.dart';
import '../../core/utils/custom_snackbar.dart';
import 'exam_complete_screen.dart';

class ExamQueScreen extends StatefulWidget {
  final String documentId;
  final String selectedLanguageID;
  final String expLevel;

  const ExamQueScreen({
    super.key,
    required this.documentId,
    required this.selectedLanguageID,
    required this.expLevel,
  });

  @override
  _ExamQueScreenState createState() => _ExamQueScreenState();
}

class _ExamQueScreenState extends State<ExamQueScreen>
    with WidgetsBindingObserver {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isLoading = true;
  List<Map<String, dynamic>> _questionsData = [];
  bool _isFinishing = false;
  List<dynamic> _selectedAnswers = [];
  final TextEditingController _textEditingController = TextEditingController();
  final FocusNode _textFieldFocusNode = FocusNode();
  final Random _random = Random();
  Color _backgroundColor = Colors.grey[100]!;
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );
  final DataModeInterviewPanelController dataModeInterviewPanelController =
      Get.put(DataModeInterviewPanelController());

  late DocumentReference<Map<String, dynamic>> _userAnswerDocRef;

  // ── Countdown timer ──────────────────────────────────────────────────────
  Timer? _timer;
  int _remainingSeconds = 0;
  int _elapsedSeconds = 0;
  bool _isRunning = false;
  bool _timeLimitLoaded = false;
  SharedPreferences? _prefs;

  // Per-user pref keys so multiple users on the same device don't clash
  String get _remainingKey => 'exam_remaining_${widget.documentId}';
  String get _elapsedKey => 'exam_elapsed_${widget.documentId}';

  @override
  void initState() {
    super.initState();
    // Register observer FIRST so we catch lifecycle events immediately
    WidgetsBinding.instance.addObserver(this);
    _userAnswerDocRef = FirebaseFirestore.instance
        .collection(dataModeInterviewPanelController.mainUserRootName)
        .doc('user_answer')
        .collection('answers')
        .doc(widget.documentId);
    fetchQuestions();
    changeBackgroundColor();
    _initCountdownTimer();
  }

  // ── App lifecycle observer ────────────────────────────────────────────────
  // This is the KEY fix: fires immediately when app goes background/foreground
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        // App going background or screen closed — stop timer and save
        _stopAndSave();
        break;
      case AppLifecycleState.resumed:
        // App coming back to foreground — restart timer
        if (_timeLimitLoaded && !_isRunning && _remainingSeconds > 0) {
          _startTimer();
        }
        break;
      case AppLifecycleState.hidden:
        _stopAndSave();
        break;
    }
  }

  // ── Timer init ────────────────────────────────────────────────────────────
  Future<void> _initCountdownTimer() async {
    // Cache SharedPreferences — dispose will reuse it synchronously
    _prefs = await SharedPreferences.getInstance();

    final savedRemaining = _prefs!.getInt(_remainingKey);
    final savedElapsed = _prefs!.getInt(_elapsedKey);

    if (savedRemaining != null && savedElapsed != null) {
      // Restore exactly from last session
      if (!mounted) return;
      setState(() {
        _remainingSeconds = savedRemaining;
        _elapsedSeconds = savedElapsed;
        _timeLimitLoaded = true;
      });
      if (_remainingSeconds <= 0) {
        _onTimeUp();
        return;
      }
    } else {
      // First open — fetch limit from Firebase
      try {
        final doc =
            await FirebaseFirestore.instance
                .collection(dataModeInterviewPanelController.mainAdminRootName)
                .doc('examTimer')
                .get();

        int limitSeconds = 30 * 60;
        if (doc.exists && doc.data() != null) {
          final raw = doc.data()!['time']?.toString() ?? '';
          int mins = 0;
          if (raw.contains(':')) {
            final p = raw.split(':');
            mins = (int.tryParse(p[0]) ?? 0) * 60 + (int.tryParse(p[1]) ?? 0);
          } else {
            mins = int.tryParse(raw) ?? 0;
          }
          if (mins > 0) limitSeconds = mins * 60;
        }

        if (!mounted) return;
        setState(() {
          _remainingSeconds = limitSeconds;
          _elapsedSeconds = 0;
          _timeLimitLoaded = true;
        });
      } catch (e) {
        debugPrint('Timer fetch error: $e');
        if (!mounted) return;
        setState(() {
          _remainingSeconds = 30 * 60;
          _timeLimitLoaded = true;
        });
      }
    }
    _startTimer();
  }

  void _startTimer() {
    if (_isRunning) return;
    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        _isRunning = false;
        return;
      }
      setState(() {
        _elapsedSeconds++;
        if (_remainingSeconds > 0) _remainingSeconds--;
        if (_remainingSeconds == 0 && _timeLimitLoaded) {
          t.cancel();
          _isRunning = false;
          _onTimeUp();
        }
      });
    });
  }

  /// Stop timer and synchronously persist state to prefs
  void _stopAndSave() {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
    // setInt on a cached instance is synchronous — safe to call in dispose
    _prefs?.setInt(_remainingKey, _remainingSeconds);
    _prefs?.setInt(_elapsedKey, _elapsedSeconds);
  }

  /// Clear prefs when exam is fully submitted
  void _clearTimerPrefs() {
    _prefs?.remove(_remainingKey);
    _prefs?.remove(_elapsedKey);
  }

  /// Auto-submit when countdown hits zero
  Future<void> _onTimeUp() async {
    if (_isFinishing) return;
    if (mounted) setState(() => _isFinishing = true);

    if (_questionsData.isNotEmpty) {
      if (_questionsData[_currentPage]['question_type'] == 'question_only') {
        _selectedAnswers[_currentPage] = _textEditingController.text.trim();
      }
      await saveAnswerAtIndex(_currentPage);
    }

    _clearTimerPrefs();

    try {
      await FirebaseFirestore.instance
          .collection(dataModeInterviewPanelController.mainUserRootName)
          .doc('interviewer')
          .collection('registration')
          .doc(widget.documentId)
          .update({
            'verification_status': 'in_review',
            'exam_finish_time': FieldValue.serverTimestamp(),
            'exam_duration': formattedElapsed,
            'auto_submitted': true,
          });
      if (mounted) Get.offAll(() => ExamCompleteScreen());
    } catch (e) {
      if (mounted) setState(() => _isFinishing = false);
      SnackbarUtil.show(
        title: "Error",
        message: "Failed to submit. Please try again.",
        backgroundColor: Colors.redAccent,
      );
    }
  }

  // ── Formatted strings ─────────────────────────────────────────────────────

  String get formattedTime {
    final h = (_remainingSeconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((_remainingSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return h == '00' ? '$m:$s' : '$h:$m:$s';
  }

  String get formattedElapsed {
    final h = (_elapsedSeconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((_elapsedSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return h == '00' ? '$m:$s' : '$h:$m:$s';
  }

  bool get _isLowTime => _timeLimitLoaded && _remainingSeconds <= 300;

  void changeBackgroundColor() {
    final colors = [
      const Color(0xFFF8F9FA),
      const Color(0xFFE9F5FF),
      const Color(0xFFF0F7FF),
      const Color(0xFFF5F0FF),
    ];
    setState(() {
      _backgroundColor = colors[_random.nextInt(colors.length)];
    });
  }

  Future<void> fetchQuestions() async {
    try {
      // First, check if user already has saved questions and answers
      final existingDoc = await _userAnswerDocRef.get();

      if (existingDoc.exists && existingDoc.data() != null) {
        final data = existingDoc.data()!;

        // Check if we have saved questions
        if (data['questions'] != null && data['questions'] is List<dynamic>) {
          print("Loading existing questions from saved data...");

          // Load the same questions that were originally assigned
          List<dynamic> savedQuestions = data['questions'];
          _questionsData =
              savedQuestions.map((q) => Map<String, dynamic>.from(q)).toList();

          // Load the saved answers
          if (data['answers'] is List<dynamic>) {
            List<dynamic> savedAnswers = data['answers'];
            _selectedAnswers = List<dynamic>.filled(
              _questionsData.length,
              null,
            );

            for (
              int i = 0;
              i < savedAnswers.length && i < _selectedAnswers.length;
              i++
            ) {
              _selectedAnswers[i] = savedAnswers[i]['selected_answer'];
            }
          } else {
            _selectedAnswers = List<dynamic>.filled(
              _questionsData.length,
              null,
            );
          }

          // Find the first unanswered question and navigate to it
          int firstUnansweredIndex = 0;
          for (int i = 0; i < _selectedAnswers.length; i++) {
            if (_selectedAnswers[i] == null ||
                (_selectedAnswers[i] is String &&
                    (_selectedAnswers[i] as String).trim().isEmpty)) {
              firstUnansweredIndex = i;
              break;
            }
            // If all questions are answered, stay at the last question
            if (i == _selectedAnswers.length - 1) {
              firstUnansweredIndex = i;
            }
          }

          setState(() {
            _currentPage = firstUnansweredIndex;
            _isLoading = false;
          });

          // Jump to the first unanswered question
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_pageController.hasClients) {
              _pageController.jumpToPage(firstUnansweredIndex);
            }

            // Set text for question_only type
            if (_questionsData[firstUnansweredIndex]['question_type'] ==
                    'question_only' &&
                _selectedAnswers[firstUnansweredIndex] != null &&
                _selectedAnswers[firstUnansweredIndex] is String) {
              _textEditingController.text =
                  _selectedAnswers[firstUnansweredIndex] as String;
            }
          });

          return;
        }
      }

      // If no existing questions, fetch new ones (first time starting exam)
      print("Fetching new questions for first time...");

      final docSnapshot =
          await FirebaseFirestore.instance
              .collection(dataModeInterviewPanelController.mainAdminRootName)
              .doc('questionsSize')
              .get();

      int mcqSize = 2;
      int trueFalseSize = 2;
      int questionOnlySize = 2;

      if (docSnapshot.exists) {
        final data = docSnapshot.data();
        if (data != null) {
          mcqSize = int.tryParse(data['mcq'] ?? '2') ?? 2;
          trueFalseSize = int.tryParse(data['trueFalse'] ?? '2') ?? 2;
          questionOnlySize = int.tryParse(data['questionOnly'] ?? '2') ?? 2;
        }
      }

      final QuerySnapshot snapshot =
          await FirebaseFirestore.instance
              .collection(dataModeInterviewPanelController.mainAdminRootName)
              .doc('questions')
              .collection('question')
              .where('language_id', isEqualTo: widget.selectedLanguageID)
              .where('levels', arrayContains: widget.expLevel)
              .get();

      if (snapshot.docs.isEmpty) {
        print(
          "No questions found for language: ${widget.selectedLanguageID} and level: ${widget.expLevel}",
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final List<Map<String, dynamic>> questions =
          snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return {
              'question_text': data['question_text'],
              'question_type': data['question_type'] ?? 'mcq',
              'options': List<String>.from(data['options'] ?? []),
              'correct_option': data['correct_option'],
              'correct_answer': data['correct_answer'],
              'language': data['language'],
              'level': data['level'],
            };
          }).toList();

      List<Map<String, dynamic>> mcqQuestions =
          questions.where((q) => q['question_type'] == 'mcq').toList();
      List<Map<String, dynamic>> trueFalseQuestions =
          questions.where((q) => q['question_type'] == 'true_false').toList();
      List<Map<String, dynamic>> questionOnlyQuestions =
          questions
              .where((q) => q['question_type'] == 'question_only')
              .toList();

      mcqQuestions.shuffle(_random);
      trueFalseQuestions.shuffle(_random);
      questionOnlyQuestions.shuffle(_random);

      List<Map<String, dynamic>> selectedMcq =
          mcqQuestions.take(mcqSize).toList();
      List<Map<String, dynamic>> selectedTrueFalse =
          trueFalseQuestions.take(trueFalseSize).toList();
      List<Map<String, dynamic>> selectedQuestionOnly =
          questionOnlyQuestions.take(questionOnlySize).toList();

      _questionsData = [
        ...selectedMcq,
        ...selectedTrueFalse,
        ...selectedQuestionOnly,
      ];
      _questionsData.shuffle(_random);

      _selectedAnswers = List<dynamic>.filled(_questionsData.length, null);

      // Save the questions to Firestore so they persist across sessions
      await _userAnswerDocRef.set({
        'user_id': widget.documentId,
        'timestamp': FieldValue.serverTimestamp(),
        'language': widget.selectedLanguageID,
        'level': widget.expLevel,
        'questions': _questionsData, // Save the questions!
        'answers': [], // Initialize empty answers array
      }, SetOptions(merge: true));

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      print(
        "Error fetching questions for lang: ${widget.selectedLanguageID}, level: ${widget.expLevel}: $e",
      );
      setState(() {
        _isLoading = false;
      });

      SnackbarUtil.show(
        title: "Error",
        message: "Failed to load questions. Please try again.",
        backgroundColor: Colors.redAccent,
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopAndSave(); // cancel timer + write prefs synchronously
    _pageController.dispose();
    _textEditingController.dispose();
    _textFieldFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: WillPopScope(
        onWillPop: () async => false,
        child: Scaffold(
          backgroundColor: _backgroundColor,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text("OMEX INFOTECH", style: TextStyle(letterSpacing: 5)),
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_currentPage + 1}/${_questionsData.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color:
                          _isLowTime
                              ? Colors.red.withValues(alpha: 0.85)
                              : Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border:
                          _isLowTime
                              ? Border.all(color: Colors.white, width: 1.5)
                              : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isLowTime
                              ? Icons.timer_off_outlined
                              : Icons.timer_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          formattedTime,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          body:
              _isLoading
                  ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: primaryColor),
                        SizedBox(height: 20),
                        Text(
                          'Preparing your assessment...',
                          style: TextStyle(fontSize: 16, color: cardTextColor),
                        ),
                      ],
                    ),
                  )
                  : Column(
                    children: [
                      progressIndicator(),
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _questionsData.length,
                          onPageChanged: (index) {
                            setState(() {
                              _currentPage = index;
                              changeBackgroundColor();

                              if (_questionsData[_currentPage]['question_type'] ==
                                      'question_only' &&
                                  _selectedAnswers[index] != null &&
                                  _selectedAnswers[index] is String) {
                                _textEditingController.text =
                                    _selectedAnswers[index] as String;
                              } else {
                                _textEditingController.clear();
                              }

                              if (_questionsData[_currentPage]['question_type'] ==
                                  'question_only') {
                                FocusScope.of(
                                  context,
                                ).requestFocus(_textFieldFocusNode);
                              }
                            });
                          },
                          itemBuilder: (context, index) {
                            final question = _questionsData[index];
                            final String questionType =
                                question['question_type'];
                            final List<String> options = List<String>.from(
                              question['options'] ?? [],
                            );

                            return SingleChildScrollView(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  questionCard(question['question_text']),
                                  const SizedBox(height: 25),
                                  questionInputWidget(
                                    questionType,
                                    options,
                                    index,
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      navigationButtons(),
                    ],
                  ),
        ),
      ),
    );
  }

  Future<void> saveAnswerAtIndex(int index) async {
    final question = _questionsData[index];
    dynamic answer = _selectedAnswers[index];

    if (question['question_type'] == 'mcq' &&
        answer is int &&
        answer >= 0 &&
        answer < (question['options'] as List).length) {
      answer = (question['options'] as List)[answer];
    } else if (question['question_type'] == 'true_false' && answer is int) {
      answer = (answer == 0) ? true : false;
    }

    try {
      final currentDoc = await _userAnswerDocRef.get();

      List<dynamic> updatedAnswers = [];

      dynamic correctAnswer = question['correct_option'];
      if (question['question_type'] == 'true_false') {
        correctAnswer = question['correct_answer'];
      }

      final Map<String, dynamic> currentAnswerEntry = {
        'question': question['question_text'],
        'question_type': question['question_type'],
        'selected_answer': answer,
        'correct_answer': correctAnswer,
        'options': question['options'],
      };

      if (currentDoc.exists &&
          currentDoc.data() != null &&
          currentDoc.data()!['answers'] is List<dynamic>) {
        updatedAnswers = List<dynamic>.from(currentDoc.data()!['answers']);

        updatedAnswers.removeWhere((element) => element == null);

        int existingIndex = updatedAnswers.indexWhere(
          (element) =>
              element != null &&
              element['question'] == question['question_text'],
        );

        if (existingIndex != -1) {
          updatedAnswers[existingIndex] = currentAnswerEntry;
        } else {
          updatedAnswers.add(currentAnswerEntry);
        }
      } else {
        updatedAnswers = [currentAnswerEntry];
      }

      await _userAnswerDocRef.set({
        'user_id': widget.documentId,
        'timestamp': FieldValue.serverTimestamp(),
        'language': widget.selectedLanguageID,
        'level': widget.expLevel,
        'questions': _questionsData, // Keep questions saved
        'answers': updatedAnswers,
      }, SetOptions(merge: true));
    } catch (e) {
      print("Error saving answer at index $index: $e");
      SnackbarUtil.show(
        title: "Error",
        message: "Failed to save answer. Please check your connection.",
        backgroundColor: Colors.redAccent,
      );
    }
  }

  Future<void> goToNextPage() async {
    isDisabled.value = true;

    FocusScope.of(context).unfocus();
    String questionType = _questionsData[_currentPage]['question_type'];
    dynamic currentAnswer = _selectedAnswers[_currentPage];

    if (questionType == 'question_only') {
      currentAnswer = _textEditingController.text.trim();
      _selectedAnswers[_currentPage] = currentAnswer;
    }

    bool isValid = false;
    if (questionType == 'question_only') {
      isValid = currentAnswer != null && (currentAnswer as String).isNotEmpty;
    } else {
      isValid = currentAnswer != null;
    }

    if (!isValid) {
      SnackbarUtil.show(
        title: 'Answer Required',
        message: 'Please provide an answer before proceeding.',
        backgroundColor: Colors.orangeAccent,
      );
      isDisabled.value = false;
      return;
    }

    await saveAnswerAtIndex(_currentPage);

    if (_currentPage < _questionsData.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
      );
      _textEditingController.clear();

      if (_questionsData[_currentPage + 1]['question_type'] ==
          'question_only') {
        FocusScope.of(context).requestFocus(_textFieldFocusNode);
      }
      isDisabled.value = false;
    } else {
      setState(() {
        _isFinishing = true;
      });

      try {
        await saveAnswerAtIndex(_currentPage);
        _clearTimerPrefs();

        await FirebaseFirestore.instance
            .collection(dataModeInterviewPanelController.mainUserRootName)
            .doc('interviewer')
            .collection('registration')
            .doc(widget.documentId)
            .update({
              'verification_status': 'in_review',
              'exam_finish_time': FieldValue.serverTimestamp(),
              'exam_duration': formattedElapsed,
            })
            .then((_) {
              setState(() {
                _isFinishing = false;
              });
              Get.offAll(() => ExamCompleteScreen());
            })
            .catchError((error) {
              _isFinishing = false;
              SnackbarUtil.show(
                title: "Error",
                message: "Failed to update status. Please try again.",
                backgroundColor: Colors.redAccent,
              );
            });
      } catch (e) {
        print("Error completing assessment: $e");
        setState(() {
          _isFinishing = false;
        });
        SnackbarUtil.show(
          title: "Error",
          message: "An error occurred while completing the assessment.",
          backgroundColor: Colors.redAccent,
        );
      } finally {}
    }
    isDisabled.value = false;
  }

  Widget progressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      child: LinearProgressIndicator(
        value:
            _questionsData.isEmpty
                ? 0
                : (_currentPage + 1) / _questionsData.length,
        backgroundColor: Colors.grey[300],
        valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
        minHeight: 8,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget questionCard(String questionText) {
    return Container(
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.2),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: primaryColor.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.help_outline,
                    color: primaryColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Question:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              questionText,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: cardTextColor,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget questionInputWidget(
    String questionType,
    List<String> options,
    int questionIndex,
  ) {
    switch (questionType) {
      case 'mcq':
        return options.isNotEmpty
            ? optionsList(options, questionIndex)
            : noOptionsText();
      case 'true_false':
        return trueFalseOptions(questionIndex);
      case 'question_only':
        return textFieldInput(questionIndex);
      default:
        return noOptionsText();
    }
  }

  Widget optionsList(List<String> options, int questionIndex) {
    return Container(
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey[200]!, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        child: Column(
          children: List.generate(options.length, (optionIndex) {
            String optionText = options[optionIndex];
            bool isSelected = _selectedAnswers[questionIndex] == optionIndex;

            return InkWell(
              onTap: () {
                setState(() {
                  _selectedAnswers[questionIndex] = optionIndex;
                });
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                decoration: BoxDecoration(
                  color:
                      isSelected
                          ? Colors.grey.withValues(alpha: 0.1)
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.grey[300]!,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.grey[400]!,
                            width: 2,
                          ),
                          color: Colors.grey[400],
                        ),
                        child:
                            isSelected
                                ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                )
                                : null,
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Text(
                          optionText,
                          style: TextStyle(
                            fontSize: 16,
                            color: cardTextColor,
                            fontWeight:
                                isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget trueFalseOptions(int questionIndex) {
    return Container(
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey[200]!, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        child: Column(
          children: [
            trueFalseOption(
              questionIndex,
              0,
              'True',
              Icons.check_circle_outline,
              Colors.grey,
            ),
            trueFalseOption(
              questionIndex,
              1,
              'False',
              Icons.highlight_off,
              Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget trueFalseOption(
    int questionIndex,
    int value,
    String text,
    IconData icon,
    Color color,
  ) {
    bool isSelected = _selectedAnswers[questionIndex] == value;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedAnswers[questionIndex] = value;
        });
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? color : Colors.grey[400],
                size: 28,
              ),
              const SizedBox(width: 15),
              Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  color: isSelected ? color : cardTextColor,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget textFieldInput(int questionIndex) {
    // if (_selectedAnswers[questionIndex] is String && _selectedAnswers[questionIndex] != null) {
    //   _textEditingController.text = _selectedAnswers[questionIndex] as String;
    //   _textEditingController.selection = TextSelection.fromPosition(
    //     TextPosition(offset: _textEditingController.text.length),
    //   );
    // } else {
    // _textEditingController.clear();
    // }

    return Container(
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey[200]!, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Candidate Answer:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _textEditingController,
              focusNode: _textFieldFocusNode,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              minLines: 5,
              decoration: InputDecoration(
                hintText: 'Type your detailed answer here...',
                hintStyle: const TextStyle(color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: primaryColor, width: 2),
                ),
                fillColor: Colors.grey[50],
                filled: true,
                contentPadding: const EdgeInsets.all(15),
              ),
              style: const TextStyle(fontSize: 16),
              onChanged: (text) {
                _selectedAnswers[questionIndex] = text;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget noOptionsText() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: const Column(
        children: [
          Icon(Icons.error_outline, color: Colors.grey, size: 40),
          SizedBox(height: 10),
          Text(
            "No options available for this question.",
            style: TextStyle(fontSize: 16, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  var isDisabled = false.obs;

  Widget navigationButtons() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _isFinishing
              ? const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
              )
              : Obx(
                () => ElevatedButton(
                  onPressed: isDisabled.value ? null : goToNextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonColor,
                    foregroundColor: buttonTextColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 25,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 4,
                    shadowColor: primaryColor.withValues(alpha: 0.1),

                    minimumSize: const Size(150, 48),
                  ),

                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _currentPage == _questionsData.length - 1
                            ? 'Submit'
                            : 'Next',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        _currentPage == _questionsData.length - 1
                            ? Icons.check
                            : Icons.arrow_forward,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

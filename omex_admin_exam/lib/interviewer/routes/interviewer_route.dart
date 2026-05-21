import 'package:flutter/material.dart';

 import '../screen/exam_complete_screen.dart';
import '../screen/interviewer_registration/interviewer_registration.dart';

class InterviewerAppRoutes {
  static const String examCompleteScreen = '/exam-complete-screen';
  static const String examQuestionsScreen = '/exam-questions-screen';
  static const String registrationScreen = '/registration-screen';
  static const String welcomeScreen = '/welcome-screen';

  static Map<String, WidgetBuilder> routes = {
    examCompleteScreen: (context) => ExamCompleteScreen(),
    // examQuestionsScreen: (context) => ExamQueScreen(documentId: '',, selectedLanguageID: '',, expLevel: '',),
    registrationScreen: (context) => RegistrationScreen(),
    // welcomeScreen: (context) => WelcomeScreen(documentId: '',),
  };
}

import 'package:get/get.dart';
import '../presentation/screens/Login/login_screen.dart';
import '../presentation/screens/add_department/language_screen.dart';
import '../presentation/screens/add_level/level_screen.dart';
import '../presentation/screens/add_question/add_question_screen.dart';
import '../presentation/screens/all_question/all_questions_screen.dart';
import '../presentation/screens/candidate_request_details/candidate_information_screen.dart';
import '../presentation/screens/edit_interview_timer/edit_interview_timer_screen.dart';
import '../presentation/screens/past_candidate/past_candidates_screen.dart';
import '../presentation/screens/request/view_request_screen.dart';
import 'auth_middleware.dart';
import '../presentation/screens/dashboard/dashboard_screen.dart';
import '../presentation/screens/edit_question/edit_question_screen.dart';
import '../presentation/screens/question_size/edit_question_size.dart';

class AdminAppRoutes {
  static const String addLanguageScreen = '/add_language_screen';
  static const String addLevelScreen = '/add_level_screen';
  static const String addQuestionScreen = '/add_question_screen';
  static const String allInformationScreen = '/all_information_screen';
  static const String dashboardScreen = '/dashboard_screen';
  static const String editQuestionScreen = '/edit_question';
  static const String editQuestionSizeScreen = '/edit_question_size_screen';
  static const String editInterviewTimerSizeScreen = '/edit_interview_timer_size';
  static const String loginScreen = '/login_screen';
  static const String pastCandidateScreen = '/past_complete_screen';
  static const String viewQuestionsScreen = '/view_questions_screen';
  static const String requestScreen = '/view_request_screen';

  static final List<GetPage> routes = [
    GetPage(name: loginScreen, page: () => LoginScreen()),

    // PROTECTED SCREENS → ADD MIDDLEWARE
    GetPage(
      name: dashboardScreen,
      page: () => DashboardScreen(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: addLanguageScreen,
      page: () => LanguageScreen(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: addLevelScreen,
      page: () => LevelScreen(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: addQuestionScreen,
      page: () => AddQuestionScreen(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: allInformationScreen,
      page: () => CandidateInformationScreen(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: editQuestionScreen,
      page: () => EditQuestionScreen(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: editQuestionSizeScreen,
      page: () => EditQuestionSizeView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: editInterviewTimerSizeScreen,
      page: () => EditInterviewTimerScreen(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: pastCandidateScreen,
      page: () => PastCandidateScreen(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: viewQuestionsScreen,
      page: () => AllQuestionsScreen(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: requestScreen,
      page: () => RequestScreen(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}

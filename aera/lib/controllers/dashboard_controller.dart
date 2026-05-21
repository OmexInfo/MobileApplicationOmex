import 'package:get/get.dart';

import '../models/engine_professional_model.dart';
import '../models/most_recent_score_model.dart';
import '../models/student_profile_model.dart';
import '../models/student_score_model.dart';
import '../models/tip_testimonial_model.dart';
import '../services/api_service.dart';
import '../models/conference_event_model.dart';

class DashboardController extends GetxController {
  final engineProfessionalList = <EngineProfessional>[].obs;
  final isLoadingEngineProfessional = false.obs;
  final conferencesEventsList = <ConferenceEvent>[].obs;
  final isLoadingConferencesEvents = false.obs;
  final tipsTestimonialsList = <TipTestimonial>[].obs;
  final isLoadingTipsTestimonials = false.obs;
  final mostRecentScores = <MostRecentScoreModel>[].obs;
  final isLoadingMostRecentScores = false.obs;
  final studentScores = <StudentScoreModel>[].obs;
  final isLoadingStudentScores = false.obs;
  var isLoading = false.obs;
  var profile = Rxn<StudentProfile>();


  @override
  void onInit() {
    super.onInit();
    fetchEngineProfessional();
    fetchConferencesEvents();
    fetchTipsTestimonials();
    fetchMostRecentScores();
    fetchStudentScores();
    fetchProfile();
  }

  /// Refresh dashboard data (called by pull-to-refresh)
  Future<void> refreshDashboardData() async {
    try {
      // Refresh all dashboard data
      fetchEngineProfessional();
      fetchConferencesEvents();
      fetchTipsTestimonials();
      fetchMostRecentScores();
      fetchStudentScores();
      fetchProfile();
      // Optional: Add a small delay for better UX
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      print('Error refreshing dashboard data: $e');
      rethrow; // Rethrow to handle in UI
    }
  }

  Future<void> fetchEngineProfessional() async {
    isLoadingEngineProfessional.value = true;

    final response = await ApiService.getEngineProfessional();

    if (response.success && response.data != null) {
      engineProfessionalList.assignAll(response.data!);
    }

    isLoadingEngineProfessional.value = false;
  }

  Future<void> fetchConferencesEvents() async {
    isLoadingConferencesEvents.value = true;

    final response = await ApiService.getConferencesEvents();

    if (response.success && response.data != null) {
      conferencesEventsList.assignAll(response.data!);
    }

    isLoadingConferencesEvents.value = false;
  }

  Future<void> fetchTipsTestimonials() async {
    isLoadingTipsTestimonials.value = true;

    final response = await ApiService.getTipsTestimonials();

    if (response.success && response.data != null) {
      tipsTestimonialsList.assignAll(response.data!);
    }

    isLoadingTipsTestimonials.value = false;
  }

  Future<void> fetchMostRecentScores() async {
    isLoadingMostRecentScores.value = true;

    final response = await ApiService.getMostRecentScores();
    print("////--------------------////");
    print(response);
    print("////--------------------////");
    if (response.success && response.data != null) {
      mostRecentScores.assignAll(response.data!);
    }

    isLoadingMostRecentScores.value = false;
  }

  Future<void> fetchStudentScores() async {
    isLoadingStudentScores.value = true;

    final response = await ApiService.getStudentScores(
      termExamId: SessionManager.termExamId ?? "",
    );

    if (response.success && response.data != null) {
      studentScores.assignAll(
        response.data!
            .where((e) => e.score >= 0)
            .toList(),
      );
    }

    isLoadingStudentScores.value = false;
  }

  Future<void> fetchProfile() async {
    try {
      isLoading.value = true;
      final response = await ApiService.getStudentProfile();

      if (response.success) {
        profile.value = response.data;
      }
    } finally {
      isLoading.value = false;
    }
  }

}

class SessionManager {
  static String? termExamId;
}


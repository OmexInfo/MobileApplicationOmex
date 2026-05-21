import 'package:aera/controllers/dashboard_controller.dart';
import 'package:aera/presentation/chapter/chapter_screen.dart';
import 'package:aera/presentation/dashboard/widget/section_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:neubrutalism_ui/neubrutalism_ui.dart';
import '../../core/theme/theme_controller.dart';
import '../../services/LogoutService.dart';
import '../Dashboard/widget/conferences_&_events_widget.dart';
import '../Dashboard/widget/engine_professional_widget.dart';
import '../Dashboard/widget/exam_score_chart.dart';
import '../Dashboard/widget/most_recent_score.dart';
import '../Dashboard/widget/tips_&_testimonials_widget.dart';
import '../Dashboard/widget/upcoming_exams.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  late final ThemeController themeController;
  late final DashboardController dashboardController;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with Get.put or Get.find
    themeController = Get.put(ThemeController());
    dashboardController = Get.put(DashboardController());

    // Check session validity on dashboard load
    _checkSession();
  }

  Future<void> _checkSession() async {
    await LogoutService.checkAndLogoutIfExpired();
  }

  /// Handle pull-to-refresh action
  Future<void> _onRefresh() async {
    try {
      // Check session validity
      await _checkSession();

      // Refresh dashboard data
      await dashboardController.refreshDashboardData();

      // Optional: Show success message
      // Get.snackbar(
      //   'Refreshed',
      //   'Dashboard data updated successfully',
      //   snackPosition: SnackPosition.BOTTOM,
      //   duration: const Duration(seconds: 2),
      // );
    } catch (e) {
      // Handle errors gracefully
      Get.snackbar(
        'Error',
        'Failed to refresh dashboard',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Obx(
        () => Scaffold(
          backgroundColor: themeController.backgroundColor,
          appBar: _buildAppBar(),
          drawer: const _NeuDrawer(),
          body: _buildBody(),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(65.0),
      child: AppBar(
        backgroundColor: themeController.appBarBgColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Dashboard",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: SizedBox(
              height: 40,
              width: 100,
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.contain,
                color: Colors.white,
                errorBuilder: (c, o, s) =>
                    const Icon(Icons.school, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _onRefresh,
        color: themeController.appBarBgColor,
        backgroundColor: Colors.white,
        // Optional: Customize the refresh indicator appearance
        displacement: 40.0,
        strokeWidth: 3.0,
        child: SingleChildScrollView(
          physics:
              const AlwaysScrollableScrollPhysics(), // Important for pull-to-refresh
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSection('Exam Score Overview', ExamScoreChart()),
              _buildSection('Upcoming exam', UpcomingExams()),
              _buildMostRecentScoreSection(),
              _buildSection('Engine Professional', EngineProfessionalWidget()),
              _buildSection('Conferences & Events', ConferencesEventsWidget()),
              _buildSection('Tips & Testimonials', TipsTestimonialsWidget()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title),
        const SizedBox(height: 8),
        child,
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildMostRecentScoreSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SectionHeader(title: 'Most recent score'),
            TextButton(
              onPressed: () => Get.to(() => ChapterScreen()),
              child: const Text(
                "View All",
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        ),
        MostRecentScore(),
        const SizedBox(height: 10),
      ],
    );
  }
}

// ==================== DRAWER COMPONENT ====================

class _NeuDrawer extends StatelessWidget {
  const _NeuDrawer();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (themeController) => Obx(
        () => Drawer(
          backgroundColor: themeController.backgroundColor,
          child: Column(
            children: [
              _DrawerHeader(),
              Expanded(child: _DrawerMenuItems()),
              _LogoutButton(),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== DRAWER HEADER ====================

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final profileController = Get.find<DashboardController>();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
      decoration: BoxDecoration(color: themeController.appBarColor),
      child: Column(
        children: [
          _buildProfileAvatar(themeController, profileController),
          const SizedBox(height: 20),
          _buildProfileName(profileController),
          const SizedBox(height: 12),
          _buildExpirationBadge(profileController),
        ],
      ),
    );
  }

  Widget _buildProfileAvatar(
    ThemeController themeController,
    DashboardController profileController,
  ) {
    return NeuContainer(
      color: Colors.white,
      height: 90,
      width: 90,
      borderRadius: BorderRadius.circular(45),
      borderWidth: 3,
      borderColor: themeController.appBarColor,
      shadowColor: themeController.appBarColor,
      offset: const Offset(3, 3),
      child: Center(
        child: Obx(() {
          final profile = profileController.profile.value;
          final letter = profile?.firstName.isNotEmpty == true
              ? profile!.firstName[0].toUpperCase()
              : '';

          return Text(
            letter,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: themeController.appBarColor,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildProfileName(DashboardController profileController) {
    return Obx(() {
      final profile = profileController.profile.value;
      return Text(
        profile?.fullName ?? 'Loading...',
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        textAlign: TextAlign.center,
      );
    });
  }

  Widget _buildExpirationBadge(DashboardController profileController) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified_user, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Obx(() {
            final profile = profileController.profile.value;
            return Text(
              profile != null
                  ? 'Expires: ${profile.expiration}'
                  : 'Expires: --',
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ==================== DRAWER MENU ====================

class _DrawerMenuItems extends StatelessWidget {
  const _DrawerMenuItems();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      children: [
        _NeuDrawerItem(
          icon: Icons.dashboard_rounded,
          title: 'Dashboard',
          color: const Color(0xFF64B5F6),
          onTap: () => Get.back(),
        ),
        const SizedBox(height: 8),
        _NeuDrawerItem(
          icon: Icons.school_rounded,
          title: 'Chapter',
          color: const Color(0xFF81C784),
          onTap: () {
            Get.back();
            Get.to(() => ChapterScreen());
          },
        ),
      ],
    );
  }
}

// ==================== DRAWER ITEM ====================

class _NeuDrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _NeuDrawerItem({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(
      () => GestureDetector(
        onTap: onTap,
        child: NeuContainer(
          color: themeController.backgroundColor,
          height: 70,
          borderRadius: BorderRadius.circular(14),
          borderWidth: 2,
          borderColor: themeController.borderColor,
          shadowColor: themeController.borderColor,
          offset: const Offset(3, 3),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                NeuContainer(
                  color: themeController.backgroundColor,
                  height: 48,
                  width: 48,
                  borderRadius: BorderRadius.circular(12),
                  borderWidth: 2,
                  borderColor: color,
                  offset: const Offset(2, 2),
                  shadowColor: color,
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: themeController.textColorDark,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 24,
                  color: themeController.textColorDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== LOGOUT BUTTON ====================

class _LogoutButton extends StatelessWidget {
  const _LogoutButton();

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: NeuTextButton(
        borderRadius: BorderRadius.circular(14),
        buttonColor: Colors.red,
        borderColor: themeController.borderColor,
        shadowColor: themeController.borderColor,
        borderWidth: 3,
        buttonHeight: 56,
        buttonWidth: double.infinity,
        enableAnimation: true,
        onPressed: () => LogoutDialog.show(context),
        text: Text(
          "Logout",
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

// ==================== LOGOUT DIALOG ====================

class LogoutDialog {
  static void show(BuildContext context) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: NeuContainer(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          borderWidth: 3,
          offset: const Offset(6, 6),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildIcon(),
                const SizedBox(height: 24),
                _buildTitle(),
                const SizedBox(height: 12),
                _buildMessage(),
                const SizedBox(height: 28),
                _buildActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _buildIcon() {
    return NeuContainer(
      color: const Color(0xFFFFEBEE),
      height: 80,
      width: 80,
      borderRadius: BorderRadius.circular(40),
      borderWidth: 1,
      borderColor: const Color(0xFFE53935),
      offset: const Offset(4, 4),
      child: const Icon(
        Icons.logout_rounded,
        size: 40,
        color: Color(0xFFE53935),
      ),
    );
  }

  static Widget _buildTitle() {
    return Text(
      'Logout',
      style: const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  static Widget _buildMessage() {
    return Text(
      'Are you sure you want to logout from your account?',
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 15,
        color: Colors.black54,
        height: 1.4,
      ),
    );
  }

  static Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: NeuTextButton(
            borderRadius: BorderRadius.circular(12),
            buttonColor: const Color(0xFFE0E0E0),
            buttonHeight: 52,
            enableAnimation: true,
            onPressed: () => Get.back(),
            text: Text(
              'Cancel',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: NeuTextButton(
            borderRadius: BorderRadius.circular(12),
            buttonColor: const Color(0xFFE53935),
            buttonHeight: 52,
            enableAnimation: true,
            onPressed: () async {
              Get.back();
              await LogoutService.performLogout();
            },
            text: Text(
              'Logout',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

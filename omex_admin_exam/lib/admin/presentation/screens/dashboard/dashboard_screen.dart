import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/admin/routes/admin_route.dart';

import '../../../../common/device_type_utils.dart';
import '../../../../common/modern_dashboard_card.dart';
import '../../../../core/constants/color.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../controller/data_mode_controller.dart';
import '../Login/controller/login_controller.dart';
import '../../widgets/custom_drawer.dart';
import '../Login/login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );

  double get screenWidth => MediaQuery.of(context).size.width;
  bool get isDesktop => screenWidth >= 1200;
  bool get isTablet => screenWidth >= 600 && screenWidth < 1200;
  bool get isMobile => screenWidth < 600;

  EdgeInsets get padding => EdgeInsets.symmetric(
    horizontal:
        isDesktop
            ? 32
            : isTablet
            ? 24
            : 16,
    vertical:
        isDesktop
            ? 32
            : isTablet
            ? 20
            : 16,
  );
  double fontSize(double base) =>
      base *
      (isDesktop
          ? 1.4
          : isTablet
          ? 1.1
          : 1.0);
  double spacing(double base) =>
      base *
      (isDesktop
          ? 1.5
          : isTablet
          ? 1.2
          : 1.0);

  int get crossAxisCount {
    if (screenWidth >= 1400) return 4;
    if (screenWidth >= 1200) return 3;
    if (screenWidth >= 700) return 2;
    return 2;
  }

  double get aspectRatio {
    if (screenWidth >= 1200) return 1.3;
    if (screenWidth >= 900) return 1.2;
    if (screenWidth >= 600) return 1.1;
    return 1.0;
  }

  DeviceType get deviceType {
    if (screenWidth >= 1200) return DeviceType.desktop;
    if (screenWidth >= 900) return DeviceType.largeTablet;
    if (screenWidth >= 600) return DeviceType.tablet;
    return DeviceType.mobile;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        drawer: (isMobile || isTablet) ? CustomDrawer() : null,
        appBar: buildAppBar(),
        body: Row(
          children: [
            if (isDesktop) ...[
              Container(width: 280, color: Colors.white, child: CustomDrawer()),
              Container(width: 1, color: Colors.grey[300]),
            ],
            Expanded(child: mainContent()),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget buildAppBar() {
    return AppBar(
      backgroundColor: appBarColor,
      foregroundColor: appBarTextColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading:
          (isMobile || isTablet)
              ? Builder(
                builder:
                    (context) => IconButton(
                      icon: Icon(Icons.menu, color: Colors.white),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
              )
              : null,
      title: Row(
        children: [
          if (isDesktop) ...[
            Icon(
              Icons.dashboard_rounded,
              color: Colors.white,
              size: fontSize(24),
            ),
            SizedBox(width: spacing(16)),
          ],
          Expanded(
            child: Text(
              "dashboard",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: fontSize(20),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            children: [
              Obx(
                () => Text(
                  dataModeAdminPanelController.isAdminMode
                      ? "Development"
                      : "Live",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Obx(
                () => GestureDetector(
                  onTap: () {
                    dataModeAdminPanelController.toggleAdminMode();
                    dataModeAdminPanelController.toggleUserMode();
                  },
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 250),
                    width: 50,
                    height: 26,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    child: Stack(
                      children: [
                        AnimatedPositioned(
                          duration: Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          top: 2,
                          left:
                              dataModeAdminPanelController.isAdminMode ? 26 : 2,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            child: Icon(
                              dataModeAdminPanelController.isAdminMode
                                  ? Icons.developer_mode
                                  : Icons.public,
                              size: 12,
                              color: appBarColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget mainContent() {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          welcomeCard(),
          SizedBox(height: spacing(16)),
          Text(
            "Management Tools",
            style: TextStyle(
              fontSize: fontSize(18),
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: spacing(16)),
          managementGrid(),
          SizedBox(height: spacing(24)),
          wideCards(),
          SizedBox(height: spacing(32)),
        ],
      ),
    );
  }

  Widget welcomeCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(spacing(32)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [appBarColor, appBarColor.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: appBarColor.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.dashboard_rounded,
                color: Colors.white,
                size: fontSize(24),
              ),
              SizedBox(width: spacing(16)),
              Expanded(
                child: Text(
                  "Welcome to Admin Panel",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: fontSize(18),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: spacing(8)),
          Text(
            "Manage languages, levels, questions and track exam progress",
            style: TextStyle(color: Colors.white70, fontSize: fontSize(14)),
          ),
        ],
      ),
    );
  }

  Widget managementGrid() {
    final cards = [
      {
        'icon': Icons.code,
        'title': addLanguageText,
        'subtitle': "Manage programming languages",
        'color': Colors.blue,
        'onTap': () => Get.toNamed(AdminAppRoutes.addLanguageScreen),
      },
      {
        'icon': Icons.bar_chart_rounded,
        'title': addLevelText,
        'subtitle': "Configure difficulty levels",
        'color': Colors.purple,
        'onTap': () => Get.toNamed(AdminAppRoutes.addLevelScreen),
      },
      {
        'icon': Icons.quiz_rounded,
        'title': addQuestionText,
        'subtitle': "Create new questions",
        'color': Colors.teal,
        'onTap': () => Get.toNamed(AdminAppRoutes.addQuestionScreen),
      },
      {
        'icon': Icons.view_list_rounded,
        'title': allQuestionsText,
        'subtitle': "Review all questions",
        'color': Colors.indigo,
        'onTap': () => Get.toNamed(AdminAppRoutes.viewQuestionsScreen),
      },
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardSpacing = spacing(16);
        final availableWidth =
            constraints.maxWidth - (cardSpacing * (crossAxisCount - 1));
        final cardWidth = availableWidth / crossAxisCount;
        final cardAspectRatio =
            cardWidth < 180
                ? 0.9
                : cardWidth < 220
                ? 1.1
                : aspectRatio;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: cardSpacing,
            mainAxisSpacing: cardSpacing,
            childAspectRatio: cardAspectRatio,
          ),
          itemCount: 4,
          itemBuilder: (context, index) {
            final card = cards[index];
            return ModernDashboardCard(
              icon: card['icon'] as IconData,
              title: card['title'] as String,
              subtitle: card['subtitle'] as String,
              color: card['color'] as Color,
              onTap: card['onTap'] as VoidCallback,
              deviceType: deviceType,
              maxWidth: cardWidth,
            );
          },
        );
      },
    );
  }

  Widget wideCards() {
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection(dataModeAdminPanelController.mainUserRootName)
              .doc('interviewer')
              .collection('registration')
              .where('verification_status', isNotEqualTo: 'approved')
              .snapshots(),
      builder: (context, snapshot) {
        return Column(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 80, maxHeight: 120),
              child: ModernDashboardCard(
                icon: Icons.list_alt,
                title: viewRequestText,
                subtitle: "Review pending exam requests",

                color: Colors.orange,
                isWide: true,
                onTap: () => Get.toNamed(AdminAppRoutes.requestScreen),
                deviceType: deviceType,
              ),
            ),
            SizedBox(height: spacing(16)),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 80, maxHeight: 120),
              child: ModernDashboardCard(
                icon: Icons.history,
                title: pastCompleteText,
                subtitle: "View completed candidate exam history",
                color: Colors.green,
                isWide: true,
                onTap: () => Get.toNamed(AdminAppRoutes.pastCandidateScreen),
                deviceType: deviceType,
              ),
            ),
            SizedBox(height: spacing(16)),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 80, maxHeight: 120),
              child: ModernDashboardCard(
                icon: Icons.edit,
                title: interviewQuestionSizeText,
                subtitle: "Edit question size for an interview question",
                color: Colors.pink,
                isWide: true,
                onTap: () => Get.toNamed(AdminAppRoutes.editQuestionSizeScreen),
                deviceType: deviceType,
              ),
            ),
            SizedBox(height: spacing(16)),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 80, maxHeight: 120),
              child: ModernDashboardCard(
                icon: Icons.timer,
                title: interviewTimerSizeText,
                subtitle:
                    "Update the Assigned Time Limit for the Candidate Exam",
                color: Colors.blue,
                isWide: true,
                onTap:
                    () =>
                        Get.toNamed(AdminAppRoutes.editInterviewTimerSizeScreen),
                deviceType: deviceType,
              ),
            ),
          ],
        );
      },
    );
  }

  void showLogoutDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            title: Row(
              children: [
                Icon(Icons.logout, color: Colors.red.shade600),
                SizedBox(width: 12),
                Text('Confirm Logout'),
              ],
            ),
            content: Text('Are you sure you want to log out?'),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  LoginController.clearLogin();
                  Get.offAll(() => LoginScreen());
                  Get.offNamed(AdminAppRoutes.loginScreen);
                  SnackbarUtil.show(
                    title: 'Success',
                    message: 'Logged out successfully',
                    backgroundColor: Colors.green,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade600,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text('Logout'),
              ),
            ],
          ),
    );
  }
}

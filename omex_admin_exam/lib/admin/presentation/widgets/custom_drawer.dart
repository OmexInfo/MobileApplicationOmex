import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/admin/routes/admin_route.dart';

import '../../../core/constants/color.dart';
import '../../../core/constants/strings.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../screens/Login/controller/login_controller.dart';
import '../screens/Login/login_screen.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      backgroundColor: Colors.white,
      child: Column(
        children: [
          Container(
            color: primaryColor.withValues(alpha: 0.1),
            height: 150,
            width: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  height: 90,
                  appImageIcon,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.admin_panel_settings,
                      size: 40,
                      color: primaryColor,
                    );
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(vertical: 8),
              children: [
                drawerItem(
                  icon: Icons.code_rounded,
                  title: addLanguageText,
                  onTap: () => Get.toNamed(AdminAppRoutes.addLanguageScreen),
                ),
                drawerItem(
                  icon: Icons.bar_chart_rounded,
                  title: addLevelText,
                  onTap: () => Get.toNamed(AdminAppRoutes.addLevelScreen),
                ),
                drawerItem(
                  icon: Icons.quiz_rounded,
                  title: addQuestionText,
                  onTap: () => Get.toNamed(AdminAppRoutes.addQuestionScreen),
                ),
                drawerItem(
                  icon: Icons.view_list_rounded,
                  title: allQuestionsText,
                  onTap: () => Get.toNamed(AdminAppRoutes.viewQuestionsScreen),
                ),
                drawerItem(
                  icon: Icons.list_alt,
                  title: viewRequestText,
                  onTap: () => Get.toNamed(AdminAppRoutes.requestScreen),
                ),
                drawerItem(
                  icon: Icons.history_rounded,
                  title: pastCompleteText,
                  onTap: () => Get.toNamed(AdminAppRoutes.pastCandidateScreen),
                ),
                drawerItem(
                  icon: Icons.edit_rounded,
                  title: interviewQuestionSizeText,
                  onTap:
                      () => Get.toNamed(AdminAppRoutes.editQuestionSizeScreen),
                ),
                drawerItem(
                  icon: Icons.timer,
                  title: interviewTimerSizeText,
                  onTap:
                      () => Get.toNamed(AdminAppRoutes.editInterviewTimerSizeScreen),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Divider(color: Colors.grey.shade300),
                ),
                drawerItem(
                  icon: Icons.logout_rounded,
                  title: logOutText,
                  iconColor: Colors.red.shade600,
                  textColor: Colors.red.shade600,
                  onTap: () {
                    _showLogoutDialog(context);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (iconColor ?? primaryColor).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor ?? primaryColor, size: 22),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textColor ?? Colors.grey.shade800,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey.shade800,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: onTap,
        hoverColor: primaryColor.withValues(alpha: 0.05),
        splashColor: primaryColor.withValues(alpha: 0.1),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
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
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text('Logout'),
            ),
          ],
        );
      },
    );
  }
}

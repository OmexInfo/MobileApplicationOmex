import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aera/controllers/dashboard_controller.dart';
import 'package:aera/core/theme/theme_controller.dart';
import 'package:aera/presentation/login/login_screen.dart';

/// Service class to handle all logout-related operations
/// Ensures complete data cleanup and proper state management
class LogoutService {
  /// Performs complete logout operation
  ///
  /// This method:
  /// - Clears all SharedPreferences data
  /// - Resets all GetX controllers
  /// - Clears cached user data
  /// - Navigates to login screen
  /// - Shows loading indicator during process
  ///
  /// Returns true if logout was successful, false otherwise
  static Future<bool> performLogout() async {
    try {
      // Show loading indicator
      _showLoadingDialog();

      // Step 1: Clear all SharedPreferences
      await _clearSharedPreferences();

      // Step 2: Clear all controller data
      await _clearControllerData();

      // Step 3: Reset GetX state
      _resetGetXState();

      // Step 4: Clear any cached data (add your cache clearing here)
      await _clearCachedData();

      // Close loading dialog
      _closeLoadingDialog();

      // Step 5: Navigate to login screen
      _navigateToLogin();

      return true;
    } catch (e) {
      // Close loading dialog if error occurs
      _closeLoadingDialog();

      // Show error message
      _showErrorSnackbar(e.toString());

      debugPrint('Logout error: $e');
      return false;
    }
  }

  /// Clears all data from SharedPreferences
  static Future<void> _clearSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    // Option 1: Clear all data
    await prefs.clear();

    // Option 2: Remove specific keys (if you want to keep some data)
    // await prefs.remove('auth_token');
    // await prefs.remove('user_id');
    // await prefs.remove('user_email');
    // await prefs.remove('user_name');
    // await prefs.remove('expiration_date');
    // await prefs.remove('is_logged_in');
  }

  /// Clears data from all GetX controllers
  static Future<void> _clearControllerData() async {
    // Clear DashboardController
    if (Get.isRegistered<DashboardController>()) {
      final dashboardController = Get.find<DashboardController>();
      dashboardController.profile.value = null;
      // Clear any other observables in the controller
      // dashboardController.someOtherData.value = null;
    }

    // Clear ThemeController if needed (usually not required as theme persists)
    // if (Get.isRegistered<ThemeController>()) {
    //   final themeController = Get.find<ThemeController>();
    //   // Reset theme if needed
    // }

    // Add other controllers here as needed
    // if (Get.isRegistered<AnotherController>()) {
    //   final controller = Get.find<AnotherController>();
    //   controller.clearData();
    // }
  }

  /// Resets all GetX state and deletes controllers
  static void _resetGetXState() {
    // Delete specific controllers
    if (Get.isRegistered<DashboardController>()) {
      Get.delete<DashboardController>(force: true);
    }

    // You can keep ThemeController if you want theme to persist
    // Or delete it to reset theme
    // if (Get.isRegistered<ThemeController>()) {
    //   Get.delete<ThemeController>(force: true);
    // }

    // Option: Complete reset (use with caution)
    // Get.reset();
  }

  /// Clears any cached data (files, images, etc.)
  static Future<void> _clearCachedData() async {
    // Add your cache clearing logic here
    // Examples:

    // Clear image cache
    // PaintingBinding.instance.imageCache.clear();
    // PaintingBinding.instance.imageCache.clearLiveImages();

    // Clear file cache
    // final cacheDir = await getTemporaryDirectory();
    // if (cacheDir.existsSync()) {
    //   cacheDir.deleteSync(recursive: true);
    // }

    // Clear database cache if using local database
    // await DatabaseHelper.instance.clearAllTables();
  }

  /// Shows loading dialog during logout process
  static void _showLoadingDialog() {
    Get.dialog(
      WillPopScope(
        onWillPop: () async => false, // Prevent dismissing by back button
        child: const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Logging out...',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  /// Closes the loading dialog
  static void _closeLoadingDialog() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
  }

  /// Shows error snackbar
  static void _showErrorSnackbar(String error) {
    Get.snackbar(
      'Logout Error',
      'Failed to logout. Please try again.',
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade900,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.error_outline, color: Colors.red),
    );
  }

  /// Navigates to login screen and removes all previous routes
  static void _navigateToLogin() {
    Get.offAll(
          () => LoginScreen(),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 300),
    );
  }

  /// Quick logout without loading dialog (for emergency logout)
  static Future<void> quickLogout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      Get.reset();
      Get.offAll(() => LoginScreen());
    } catch (e) {
      debugPrint('Quick logout error: $e');
    }
  }

  /// Checks if user is logged in
  static Future<bool> isUserLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('is_logged_in') ?? false;
    } catch (e) {
      debugPrint('Error checking login status: $e');
      return false;
    }
  }

  /// Validates session (check if token is expired, etc.)
  static Future<bool> isSessionValid() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final expirationString = prefs.getString('expiration_date');

      if (expirationString == null) return false;

      final expirationDate = DateTime.tryParse(expirationString);
      if (expirationDate == null) return false;

      return DateTime.now().isBefore(expirationDate);
    } catch (e) {
      debugPrint('Error validating session: $e');
      return false;
    }
  }

  /// Auto logout if session is expired
  static Future<void> checkAndLogoutIfExpired() async {
    final isLoggedIn = await isUserLoggedIn();
    final isValid = await isSessionValid();

    if (isLoggedIn && !isValid) {
      Get.snackbar(
        'Session Expired',
        'Your session has expired. Please login again.',
        backgroundColor: Colors.orange.shade100,
        colorText: Colors.orange.shade900,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
      await performLogout();
    }
  }
}

/// Extension on SharedPreferences for typed data clearing
extension LogoutExtension on SharedPreferences {
  /// Remove all user-related keys
  Future<void> clearUserData() async {
    final userKeys = [
      'auth_token',
      'refresh_token',
      'user_id',
      'user_email',
      'user_name',
      'user_first_name',
      'user_last_name',
      'user_phone',
      'user_profile_image',
      'expiration_date',
      'is_logged_in',
      'last_login',
      'user_role',
      'user_permissions',
    ];

    for (final key in userKeys) {
      await remove(key);
    }
  }

  /// Keep specific keys while clearing everything else
  Future<void> clearExcept(List<String> keysToKeep) async {
    final allKeys = getKeys();
    final keysToRemove = allKeys.where((key) => !keysToKeep.contains(key));

    for (final key in keysToRemove) {
      await remove(key);
    }
  }
}
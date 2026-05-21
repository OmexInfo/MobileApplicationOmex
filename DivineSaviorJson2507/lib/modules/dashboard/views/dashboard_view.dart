  import 'package:divine_savior_2507/modules/dashboard/controllers/dashboard_controller.dart';
  import 'package:divine_savior_2507/modules/doctor/views/add_doctor_view.dart';
  import 'package:divine_savior_2507/modules/home/views/home_view.dart';
  import 'package:divine_savior_2507/modules/notification/views/notification_view1.dart';
  import 'package:divine_savior_2507/modules/product/controllers/home_view_controller.dart';
  import 'package:divine_savior_2507/utils/color_config.dart';
  import 'package:divine_savior_2507/utils/preference_utils.dart';
  import 'package:divine_savior_2507/utils/utility.dart';
  import 'package:flutter/material.dart';
  import 'package:font_awesome_flutter/font_awesome_flutter.dart';
  import 'package:get/get.dart';
  import 'package:google_fonts/google_fonts.dart';

  import '../../product/views/product_view.dart';
  import '../../profile/views/profile_view.dart';

  class DashboardView extends GetView<DashboardController> {
    const DashboardView({super.key});

    @override
    Widget build(BuildContext context) {
      final homeController = Get.find<HomeViewController>();
      bool _hasShownSyncDialog = false;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_hasShownSyncDialog) {
          _hasShownSyncDialog = true;
          showJsonDialog(context, homeController);
          homeController.fetchAllDataAndSaveToSeparateJsonFiles();
        }
      });

      DateTime? lastBackPressed;
      final List<Widget> pages = [
        HomeView(),
        ProductView(),
        AddDoctorView(),
        NotificationView1(),
        ProfileView(),
      ];

      return WillPopScope(
        onWillPop: () async {
          DateTime now = DateTime.now();
          if (lastBackPressed == null ||
              now.difference(lastBackPressed!) > const Duration(seconds: 2)) {
            lastBackPressed = now;
            Get.snackbar(
              'Exit App',
              'Press back again to exit',
              snackPosition: SnackPosition.BOTTOM,
              duration: const Duration(seconds: 2),
              backgroundColor: ColorConfig.lightPrimaryColor,
            );
            return false;
          }
          return true;
        },
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Obx(
              () => Text(
                controller.titles[controller.selectedIndex.value],
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
            centerTitle: false,
            elevation: 0,
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
            actions: [
              TextButton.icon(
                onPressed: () => showJsonDialog(context, homeController),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const FaIcon(FontAwesomeIcons.rotate, color: Colors.white, size: 20),
                label: Text(
                  'Sync',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
              IconButton(
                onPressed: () {
                  showLogoutBottomDialog(context);
                },
                icon: FaIcon(FontAwesomeIcons.arrowRightFromBracket, size: 20),
              ),
            ],
          ),
          body: Container(
            color: Colors.grey[50],
            child: Obx(() => pages[controller.selectedIndex.value]),
          ),
          bottomNavigationBar: Obx(
            () => Container(
              height: 70,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey[200]!, width: 1)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.white,
                elevation: 0,
                currentIndex: controller.selectedIndex.value,
                onTap: controller.changeTabIndex,
                selectedItemColor: Theme.of(context).primaryColor,
                unselectedItemColor: Colors.grey[500],
                selectedFontSize: 12,
                unselectedFontSize: 11,
                selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, height: 1.2),
                unselectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500, height: 1.2),
                items: [
                  BottomNavigationBarItem(
                    icon: SizedBox(
                      height: 30,
                      child: Center(
                        child: FaIcon(
                          FontAwesomeIcons.house,
                          size: 20,
                          color: controller.selectedIndex.value == 0
                              ? Theme.of(context).primaryColor
                              : Colors.grey[500],
                        ),
                      ),
                    ),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: SizedBox(
                      height: 30,
                      child: Center(
                        child: FaIcon(
                          FontAwesomeIcons.bagShopping,
                          size: 20,
                          color: controller.selectedIndex.value == 1
                              ? Theme.of(context).primaryColor
                              : Colors.grey[500],
                        ),
                      ),
                    ),
                    label: PreferenceUtils.getProductCategoryTitleLabel(),
                  ),
                  BottomNavigationBarItem(
                    icon: SizedBox(
                      height: 30,
                      child: Center(
                        child: FaIcon(
                          FontAwesomeIcons.userPlus,
                          size: 20,
                          color: controller.selectedIndex.value == 2
                              ? Theme.of(context).primaryColor
                              : Colors.grey[500],
                        ),
                      ),
                    ),
                    label: 'Add',
                  ),
                  BottomNavigationBarItem(
                    icon: SizedBox(
                      height: 30,
                      child: Center(
                        child: FaIcon(
                          FontAwesomeIcons.solidBell,
                          size: 20,
                          color: controller.selectedIndex.value == 3
                              ? Theme.of(context).primaryColor
                              : Colors.grey[500],
                        ),
                      ),
                    ),
                    label: 'Notifications',
                  ),
                  BottomNavigationBarItem(
                    icon: SizedBox(
                      height: 30,
                      child: Center(
                        child: FaIcon(
                          FontAwesomeIcons.userDoctor,
                          size: 20,
                          color: controller.selectedIndex.value == 4
                              ? Theme.of(context).primaryColor
                              : Colors.grey[500],
                        ),
                      ),
                    ),
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    void showJsonDialog(BuildContext context, HomeViewController homeController) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (context) {
          final screenHeight = MediaQuery.of(context).size.height;
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 400, maxHeight: screenHeight * 0.85),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withCustomOpacity(0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: Colors.black.withCustomOpacity(0.05),
                      blurRadius: 40,
                      offset: const Offset(0, 16),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: jsonUI(homeController, context),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    Widget jsonUI(HomeViewController homeController, BuildContext context) {
      ever(homeController.isFetchingAllData, (isFetching) {
        if (isFetching == false) {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        }
      });

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sync Data',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey.withCustomOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const FaIcon(FontAwesomeIcons.xmark, size: 20, color: Colors.black),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Obx(
            () => homeController.isJsonMode.value
                ? Container()
                : Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: ColorConfig.accentColor,
                    ),
                    child: TextButton(
                      onPressed: homeController.isFetchingAllData.value
                          ? null
                          : homeController.fetchAllDataAndSaveToSeparateJsonFiles,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: homeController.isFetchingAllData.value
                          ? progressIndicator(homeController)
                          : syncButtonContent(),
                    ),
                  ),
          ),
        ],
      );
    }

    Widget progressIndicator(HomeViewController homeController) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: Colors.white.withCustomOpacity(0.3),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: homeController.currentProgress.value,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  backgroundColor: Colors.transparent,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  homeController.currentApiName.value.isNotEmpty
                      ? homeController.currentApiName.value
                      : 'Syncing data...',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${(homeController.currentProgress.value * 100).toInt()}% Complete',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white.withCustomOpacity(0.9),
            ),
          ),
        ],
      );
    }

    Widget syncButtonContent() {
      return Text(
        "Start Sync",
        style: GoogleFonts.poppins(fontSize: 16, color: Colors.white, letterSpacing: 1),
      );
    }

    void showLogoutBottomDialog(BuildContext context) {
      showModalBottomSheet(
        isScrollControlled: true,
        context: context,
        backgroundColor: Colors.transparent,
        builder: (BuildContext context) {
          return Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withCustomOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ShaderMask(
                      shaderCallback: (Rect bounds) {
                        return LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.black, Colors.black, Colors.transparent],
                          stops: [0.0, 0.7, 1.0],
                        ).createShader(bounds);
                      },
                      blendMode: BlendMode.dstIn,
                      child: Image.asset("assets/images/logout_image.png", height: 200),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Are you sure to sign out from this app?",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "You'll be redirect to Sign in Page, but still can comeback again.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'No',
                                style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.red,
                            ),
                            child: TextButton(
                              onPressed: () async {
                                controller
                                    .logoutAPICall(PreferenceUtils.getDeviceId())
                                    .then((value) {});
                              },
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Yes  ',
                                style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }
  }

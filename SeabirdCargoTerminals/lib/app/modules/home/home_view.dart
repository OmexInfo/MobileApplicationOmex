import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:seabird_cargo_terminals/app/widgets/custom_snackbar.dart';
import 'package:seabird_cargo_terminals/utils/preference_utils.dart';
import '../../config/color_config.dart';
import 'home_controller.dart';

class HomeView extends StatelessWidget {
  final HomeController controller = Get.put(HomeController());
  final PageController _pageController = PageController();
  int _lastBackPressTime = 0;

  HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        int currentTime = DateTime.now().millisecondsSinceEpoch;
        if (currentTime - _lastBackPressTime < 2000) {
          return true;
        } else {
          _lastBackPressTime = currentTime;
          CustomSnackBarHelper.showGetXCustomSnackBar(message: "Press back again to exit");
          return false;
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Obx(() => Text(
                  controller.appBarTitles.isNotEmpty && controller.selectedIndex.value < controller.appBarTitles.length
                      ? controller.appBarTitles[controller.selectedIndex.value]
                      : '',
                  style: TextStyle(fontSize: 17))),
              SizedBox(width: 120, height: 35, child: Image.asset('assets/images/app_logo.webp')),
            ],
          ),
        ),
        backgroundColor: ColorConfig.white,
        body: Obx(() {
          if (controller.navItems.length == 1) {
            return controller.pages.first;
          } else {
            return PageView(
              controller: _pageController,
              onPageChanged: (index) {
                controller.fetchPageAccess().then((isSuccess) {
                  controller.selectedIndex.value = index;
                });
              },
              children: controller.pages,
            );
          }
        }),
        bottomNavigationBar: Obx(
          () {
            if (controller.navItems.isEmpty) {
              return SizedBox(
                height: 0,
              );
            }
            if (controller.navItems.length == 1) {
              return BottomAppBar(
                color: ColorConfig.lightPrimaryColor,
                child: GestureDetector(
                 onTap: (){

                 },
                  child: GestureDetector(
                   onTap: (){
                     print("click");
                     _navigateToPage2(0);

                   },
                    child: Container(
                      color: ColorConfig.lightPrimaryColor,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            constraints: BoxConstraints(maxWidth: 60,minHeight: 60),
                              color: ColorConfig.white,
                              icon: controller.iconList.first,
                              onPressed: () {
                              }),
                          Text(controller.appBarTitles.first, style: TextStyle(color: ColorConfig.white)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }
            return BottomNavigationBar(
              currentIndex: controller.selectedIndex.value,
              onTap: (index) {
                controller.selectedIndex.value = index;
                _pageController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                );
              },
              selectedItemColor: ColorConfig.white,
              unselectedItemColor: ColorConfig.lightBackGround,
              backgroundColor: ColorConfig.lightPrimaryColor,
              iconSize: 32,
              selectedFontSize: 14,
              unselectedFontSize: 12,
              selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold),
              showSelectedLabels: true,
              items: controller.navItems,
            );
          },
        ),
        drawer: Drawer(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.only(topRight: Radius.circular(75))),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              SizedBox(
                height: 225,
                child: DrawerHeader(
                  decoration: BoxDecoration(color: ColorConfig.lightPrimaryColor),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: ColorConfig.white,
                          child: Image.asset(
                            'assets/images/ic_user.webp',
                            color: ColorConfig.lightPrimaryColor,
                          ),
                        ),
                      ),
                      Text(
                        PreferenceUtils.getLoginUserName(),
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(PreferenceUtils.getLoginFullName(), maxLines: 1, style: TextStyle(color: Colors.white, fontSize: 13)),
                    ],
                  ),
                ),
              ),
              Obx(() => ListView.builder(
                    shrinkWrap: true,
                    itemCount: controller.appBarTitles.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: controller.iconList[index],
                        title: Text(controller.appBarTitles[index]),
                        onTap: () => _navigateToPage2(index),
                      );
                    },
                  )),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text("Logout"),
                onTap: () {
                  controller.handleLogout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToPage2(int index) {
    if (index == controller.selectedIndex.value) {
      controller.fetchPageAccess().then((onValue) {
        if (onValue) {
          FocusScope.of(Get.context!).unfocus();
          if (_pageController.hasClients) {
            _pageController.jumpToPage(index);
          }
          Get.back();
        }
      });
    } else {
      controller.selectedIndex.value = index;
      FocusScope.of(Get.context!).unfocus();
      if (_pageController.hasClients) {
        _pageController.jumpToPage(index);
      }
      Get.back();
    }
  }
}

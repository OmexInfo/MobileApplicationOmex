import 'dart:io';

import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/component/theme_controller.dart';
import 'package:fleet_management/screen/change_password/change_password_view.dart';
import 'package:fleet_management/screen/home/home_controller.dart';
import 'package:fleet_management/screen/notification/notification_view.dart';
import 'package:fleet_management/screen/profile/profile_view_new.dart';
import 'package:fleet_management/services/notification_services.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_logout_dialog.dart';
import 'package:fleet_management/widget/custom_pie_chart.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pie_chart/pie_chart.dart';
import 'package:provider/provider.dart';

import '../../utils/app_utils.dart';
import '../consumption/consumption_list_view.dart';
import '../mobilization/mobilization_list_view.dart';
import '../vehicle_activity/vehicle_activity_list_view.dart';
import '../vehicle_details/vehicle_details_view.dart';
import '../vehicle_query/vehicle_query_view.dart';
import '../vehicle_ticket/vehicle_ticket_list_view.dart';

class HomeViewScreen extends StatefulWidget {
  const HomeViewScreen({super.key});

  @override
  State<HomeViewScreen> createState() => _HomeViewScreenState();
}

class _HomeViewScreenState extends State<HomeViewScreen> {
  final HomeController _controller = Get.put(HomeController());

  final NotificationServices _notificationServices = NotificationServices();

  int _selectedIndex = 0;

  AppUpdateInfo? _updateInfo;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<bool> _onWillPop() {
    DateTime now = DateTime.now();
    if (_controller.currentBackPressTime == null || now.difference(_controller.currentBackPressTime!) > const Duration(seconds: 2)) {
      _controller.currentBackPressTime = now;
      /*Get.snackbar('Exit', 'Press back again to exit app.',
          backgroundColor: Colors.red,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16.0));*/

      CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Press back again to exit app.');
      return Future.value(false);
    }
    return Future.value(true);
  }

  @override
  void initState() {
    checkForUpdate();
    PreferenceUtils.setIsLogin(true);
    setState(() {
      _controller.drawerSelectedIndex = 0; // Update the selected index for Home
    });

    _loadData();
    super.initState();
    _appInfo();
    //HomeController().onInit();
    _notificationServices.requestNotificationPermission();
    _notificationServices.firebaseInit(context);
    _notificationServices.setUpInterMsg(context);
    //notificationServices.isTokenRefresh();
    _notificationServices.getDeviceToken().then((value) => {
          // ignore: avoid_print
          print('Device Token $value')
        });
  }

  void _loadData() async {
    _controller.isDashContentLoading = true;

    try {
      await Future.wait([
        _controller.fetchMenuData(),
        _controller.fetchSiteNameAPICall(),
        _controller.fetchDashboardData(PreferenceUtils.getLoginSiteId()),
      ]);

      if (kDebugMode) {
        print("Dash controller All API calls completed");
      }
    } catch (error) {
      //if (kDebugMode) {
      //print("Error occurred: $error");

      await Future.wait([
        _controller.fetchMenuData(),
        _controller.fetchSiteNameAPICall(),
        _controller.fetchDashboardData(PreferenceUtils.getLoginSiteId()),
      ]);

      //}
    } finally {
      if (mounted) {
        // Check if the widget is still mounted before updating the state
        setState(() {
          _controller.isDashContentLoading = false;
        });
      }
    }
  }

  void _appInfo() {
    PackageInfo.fromPlatform().then((PackageInfo packageInfo) {
      //String appName = packageInfo.appName;
      //String packageName = packageInfo.packageName;
      _controller.version = packageInfo.version;
      _controller.buildNumber = packageInfo.buildNumber;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Dashboard',
        actions: [
          //const CustomLoader(),
          IconButton(
            onPressed: () {
              _showMultipleAccountBottomDialog(context);
            },
            icon: const Icon(Icons.multiple_stop),
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              Get.to(() => const NotificationViewScreen());
            },
          ),
        ],
      ),
      body: WillPopScope(
        onWillPop: _onWillPop,
        child: _buildUIContent(),
      ),
      drawer: _drawerFun(),
      bottomNavigationBar: Visibility(
        visible: true,
        child: BottomNavigationBar(
            items: const <BottomNavigationBarItem>[
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Dashboard', backgroundColor: ColorConfig.lightPrimaryColor),
              BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search', backgroundColor: ColorConfig.lightPrimaryColor),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
                backgroundColor: ColorConfig.lightPrimaryColor,
              ),
            ],
            type: BottomNavigationBarType.shifting,
            currentIndex: _selectedIndex,
            //selectedItemColor: Colors.white,
            //unselectedItemColor: Colors.black,
            onTap: _onItemTapped,
            elevation: 5),
      ),
    );
  }

  Widget _drawerFun() {
    return Drawer(
      child: Column(
        children: [
          //TODO : Account Header
          Visibility(
            visible: true,
            child: SizedBox(
              height: 235,
              child: UserAccountsDrawerHeader(
                  decoration: const BoxDecoration(
                    color: ColorConfig.lightPrimaryColor, // Set the background color to amber
                  ),
                  accountName: Text(
                    PreferenceUtils.getLoginFullName().isNotEmpty ? PreferenceUtils.getLoginFullName() : 'Null',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  accountEmail: Text(
                    PreferenceUtils.getLoginSiteName().isNotEmpty
                        ? 'Site Name : ${PreferenceUtils.getLoginSiteName().toUpperCase()}\nFinancial Year : ${PreferenceUtils.getLoginFinancialYear()}'
                        : 'Null',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),

                  /*currentAccountPicture: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      //Get.to(const ProfileViewScreen());
                      Get.to(const ProfileViewNewScreen());
                    },
                    child: const CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person,
                        color: Colors.black,
                      ),
                    ),
                  ),*/

                  currentAccountPicture: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      //Navigator.pop(context);
                      //Get.to(const ProfileViewScreen());
                      Get.to(() => const ProfileViewNewScreen());
                    },
                    child: CircleAvatar(
                      backgroundColor: Colors.black,
                      child: Text(
                        PreferenceUtils.getLoginFullName().isNotEmpty ? PreferenceUtils.getLoginFullName().characters.first.toUpperCase() : 'Null',
                        style: const TextStyle(fontSize: 40.0, fontWeight: FontWeight.bold),
                      ),
                    ),
                  )),
            ),
          ),

          //TODO : Custom Account Header
          Visibility(
            visible: false,
            child: Container(
              padding: EdgeInsets.zero,
              height: 250, // Adjust the height as needed
              decoration: BoxDecoration(color: Theme.of(context).primaryColor),
              child: const DrawerHeader(
                margin: EdgeInsets.zero,
                padding: EdgeInsets.zero,
                decoration: BoxDecoration(
                  color: Colors.transparent, // Make the DrawerHeader transparent
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: NetworkImage('https://images.pexels.com/photos/60597/dahlia-red-blossom-bloom-60597.jpeg'),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'John Doe',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                        ),
                      ),
                      Text(
                        'john.doe@example.com',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Visibility(
            visible: true,
            child: Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Visibility(
                    visible: false,
                    child: ListTile(
                      leading: const Icon(Icons.home),
                      title: const Text("Home"),
                      onTap: () {
                        setState(() {
                          _controller.drawerSelectedIndex = 0; // Update the selected index for Home
                        });

                        Navigator.pop(context);
                      },
                      selected: _controller.drawerSelectedIndex == 0,
                      // Check if Home is selected
                      selectedTileColor: Colors.black, // Set selected tile color to light grey
                    ),
                  ),
                  Obx(() {
                    return _controller.isLoading.value && _controller.menuList.isEmpty
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : _controller.menuList.isEmpty
                            ? const SizedBox()
                            : ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _controller.menuList.length,
                                itemBuilder: (context, index) {
                                  late SvgPicture svgData;
                                  late Color iconColor; // Declare iconColor as late
                                  Color textColor;

                                  // Set icon and text color based on selection
                                  if (_controller.drawerSelectedIndex == (index + 1) || (index == 0 && _controller.drawerSelectedIndex == 0)) {
                                    iconColor = Colors.white;
                                    textColor = Colors.white;
                                  } else {
                                    iconColor = Colors.black;
                                    textColor = Colors.black;
                                  }

                                  if (_controller.menuList[index]['Controller'] == 'dashboard') {
                                    svgData = SvgPicture.asset(
                                      'assets/icon/ic_home.svg',
                                      //color: iconColor,
                                      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                                      fit: BoxFit.contain,
                                    );
                                  } else if (_controller.menuList[index]['Controller'] == 'MachineTicket') {
                                    svgData = SvgPicture.asset(
                                      'assets/icon/ic_vehicle_ticket.svg',
                                      //color: iconColor,
                                      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                                      fit: BoxFit.contain,
                                    );
                                  } else if (_controller.menuList[index]['Controller'] == 'MachineActivity') {
                                    svgData = SvgPicture.asset(
                                      'assets/icon/ic_vehicle_activity.svg',
                                      //color: iconColor,
                                      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                                      fit: BoxFit.contain,
                                    );
                                  } else if (_controller.menuList[index]['Controller'] == 'MachineQuery') {
                                    svgData = SvgPicture.asset(
                                      'assets/icon/ic_vehicle_query.svg',
                                      //color: iconColor,
                                      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                                      fit: BoxFit.contain,
                                    );
                                  } else if (_controller.menuList[index]['Controller'] == 'FuelFeedIn') {
                                    svgData = SvgPicture.asset(
                                      'assets/icon/ic_fuel_feed_in.svg',
                                      //color: iconColor,
                                      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                                      fit: BoxFit.contain,
                                    );
                                  } else if (_controller.menuList[index]['Controller'] == 'Mobilization') {
                                    svgData = SvgPicture.asset(
                                      'assets/icon/ic_mobilization.svg',
                                      //color: iconColor,
                                      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                                      fit: BoxFit.contain,
                                    );
                                  } else {
                                    svgData = SvgPicture.asset(
                                      'assets/icon/ic_home.svg',
                                      //color: iconColor,
                                      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                                      fit: BoxFit.contain,
                                    );
                                  }

                                  return Visibility(
                                    visible: _controller.menuList[index]['FlagView'].toString().toLowerCase() == 'true',
                                    child: ListTile(
                                      //leading: Icon(
                                      //  iconData,
                                      //  color: iconColor,
                                      //  size: 22,
                                      //),

                                      leading: svgData,
                                      title: Text(
                                        _controller.menuList[index]['MenuLogoText'],
                                        style: TextStyle(color: textColor, fontWeight: FontWeight.w400, fontSize: 16),
                                      ),
                                      onTap: () {
                                        setState(() {
                                          _controller.drawerSelectedIndex = index + 1; // Update the selected index
                                        });

                                        // Navigation logic based on controller
                                        if (_controller.menuList[index]['Controller'] == 'dashboard') {
                                          Navigator.pop(context);
                                          Get.offAll(const HomeViewScreen(), arguments: {
                                            'Controller': _controller.menuList[index]['Controller'],
                                            'DropdownShow': 'true',
                                            'SearchShow': 'true',
                                            'FlagViewAccess': _controller.menuList[index]['FlagView'].toString().toLowerCase(),
                                            'FlagAddAccess': _controller.menuList[index]['FlagAdd'].toString().toLowerCase(),
                                            'FlagEditAccess': _controller.menuList[index]['FlagEdit'].toString().toLowerCase(),
                                            'FlagDeleteAccess': _controller.menuList[index]['FlagDelete'].toString().toLowerCase(),
                                            'FlagApproveAccess': _controller.menuList[index]['FlagApprove'].toString().toLowerCase(),
                                            'FlagUnApproveAccess': _controller.menuList[index]['FlagUnApprove'].toString().toLowerCase(),
                                          });
                                          /*Get.to(const HomeViewScreen(),
      arguments: {
        'Controller': _controller
                .menuList[index]
            ['Controller'],
        'DropdownShow': 'true',
        'SearchShow': 'true',
        'FlagViewAccess': _controller
            .menuList[index]
                ['FlagView']
            .toString()
            .toLowerCase(),
        'FlagAddAccess': _controller
            .menuList[index]
                ['FlagAdd']
            .toString()
            .toLowerCase(),
        'FlagEditAccess': _controller
            .menuList[index]
                ['FlagEdit']
            .toString()
            .toLowerCase(),
        'FlagDeleteAccess':
            _controller
                .menuList[index]
                    ['FlagDelete']
                .toString()
                .toLowerCase(),
        'FlagApproveAccess':
            _controller
                .menuList[index]
                    ['FlagApprove']
                .toString()
                .toLowerCase(),
        'FlagUnApproveAccess':
            _controller
                .menuList[index]
                    ['FlagUnApprove']
                .toString()
                .toLowerCase(),
      });*/
                                        } else if (_controller.menuList[index]['Controller'] == 'MachineTicket') {
                                          Navigator.pop(context);
                                          Get.to(() => const VehicleTicketListViewScreen(), arguments: {
                                            'Controller': _controller.menuList[index]['Controller'],
                                            'DropdownShow': 'true',
                                            'SearchShow': 'true',
                                            'FlagViewAccess': _controller.menuList[index]['FlagView'].toString().toLowerCase(),
                                            'FlagAddAccess': _controller.menuList[index]['FlagAdd'].toString().toLowerCase(),
                                            'FlagEditAccess': _controller.menuList[index]['FlagEdit'].toString().toLowerCase(),
                                            'FlagDeleteAccess': _controller.menuList[index]['FlagDelete'].toString().toLowerCase(),
                                            'FlagApproveAccess': _controller.menuList[index]['FlagApprove'].toString().toLowerCase(),
                                            'FlagUnApproveAccess': _controller.menuList[index]['FlagUnApprove'].toString().toLowerCase(),
                                          });
                                        } else if (_controller.menuList[index]['Controller'] == 'MachineActivity') {
                                          Navigator.pop(context);
                                          Get.to(() => const VehicleActivityListViewScreen(), arguments: {
                                            'Controller': _controller.menuList[index]['Controller'],
                                            'DropdownShow': 'true',
                                            'SearchShow': 'true',
                                            'FlagViewAccess': _controller.menuList[index]['FlagView'].toString().toLowerCase(),
                                            'FlagAddAccess': _controller.menuList[index]['FlagAdd'].toString().toLowerCase(),
                                            'FlagEditAccess': _controller.menuList[index]['FlagEdit'].toString().toLowerCase(),
                                            'FlagDeleteAccess': _controller.menuList[index]['FlagDelete'].toString().toLowerCase(),
                                            'FlagApproveAccess': _controller.menuList[index]['FlagApprove'].toString().toLowerCase(),
                                            'FlagUnApproveAccess': _controller.menuList[index]['FlagUnApprove'].toString().toLowerCase(),
                                          });
                                        } else if (_controller.menuList[index]['Controller'] == 'MachineQuery') {
                                          Navigator.pop(context);
                                          Get.to(() => const VehicleQueryViewScreen(), arguments: {
                                            'MstrMachineID': '',
                                            'MstrMachine': '',
                                            'Controller': _controller.menuList[index]['Controller'],
                                            'DropdownShow': 'true',
                                            'SearchShow': 'true',
                                            'FlagViewAccess': _controller.menuList[index]['FlagView'].toString().toLowerCase(),
                                            'FlagAddAccess': _controller.menuList[index]['FlagAdd'].toString().toLowerCase(),
                                            'FlagEditAccess': _controller.menuList[index]['FlagEdit'].toString().toLowerCase(),
                                            'FlagDeleteAccess': _controller.menuList[index]['FlagDelete'].toString().toLowerCase(),
                                            'FlagApproveAccess': _controller.menuList[index]['FlagApprove'].toString().toLowerCase(),
                                            'FlagUnApproveAccess': _controller.menuList[index]['FlagUnApprove'].toString().toLowerCase(),
                                          });
                                        } else if (_controller.menuList[index]['Controller'] == 'FuelFeedIn') {
                                          Navigator.pop(context);
                                          Get.to(() => const ConsumptionListViewScreen(), arguments: {
                                            'Controller': _controller.menuList[index]['Controller'],
                                            'DropdownShow': 'true',
                                            'SearchShow': 'true',
                                            'FlagViewAccess': _controller.menuList[index]['FlagView'].toString().toLowerCase(),
                                            'FlagAddAccess': _controller.menuList[index]['FlagAdd'].toString().toLowerCase(),
                                            'FlagEditAccess': _controller.menuList[index]['FlagEdit'].toString().toLowerCase(),
                                            'FlagDeleteAccess': _controller.menuList[index]['FlagDelete'].toString().toLowerCase(),
                                            'FlagApproveAccess': _controller.menuList[index]['FlagApprove'].toString().toLowerCase(),
                                            'FlagUnApproveAccess': _controller.menuList[index]['FlagUnApprove'].toString().toLowerCase(),
                                          });
                                        } else if (_controller.menuList[index]['Controller'] == 'Mobilization') {
                                          Navigator.pop(context);
                                          Get.to(() => const MobilizationListViewScreen(), arguments: {
                                            'Controller': _controller.menuList[index]['Controller'],
                                            'DropdownShow': 'true',
                                            'SearchShow': 'true',
                                            'FlagViewAccess': _controller.menuList[index]['FlagView'].toString().toLowerCase(),
                                            'FlagAddAccess': _controller.menuList[index]['FlagAdd'].toString().toLowerCase(),
                                            'FlagEditAccess': _controller.menuList[index]['FlagEdit'].toString().toLowerCase(),
                                            'FlagDeleteAccess': _controller.menuList[index]['FlagDelete'].toString().toLowerCase(),
                                            'FlagApproveAccess': _controller.menuList[index]['FlagApprove'].toString().toLowerCase(),
                                            'FlagUnApproveAccess': _controller.menuList[index]['FlagUnApprove'].toString().toLowerCase(),
                                          });
                                        } else {}
                                      },
                                      selected: _controller.drawerSelectedIndex == (index + 1) || (index == 0 && _controller.drawerSelectedIndex == 0),
                                      selectedTileColor: getColorWithOpacity(Colors.black, 0.75),
                                    ),
                                  );
                                },
                              );
                  }),
                  Visibility(
                    visible: false,
                    child: ListTile(
                      leading: Icon(Icons.lock, color: _controller.drawerSelectedIndex == -1 ? Colors.white : Colors.black),
                      title: Text(
                        "Change Password",
                        style: TextStyle(
                          color: _controller.drawerSelectedIndex == -1 ? Colors.white : Colors.black,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _controller.drawerSelectedIndex = -1;
                        });
                        Navigator.pop(context);
                        Get.to(() => const ChangePasswordViewScreen());
                      },
                      selected: _controller.drawerSelectedIndex == -1,
                      selectedTileColor: Colors.black,
                    ),
                  ),
                  ListTile(
                    leading: SvgPicture.asset(
                      'assets/icon/ic_change_password.svg',
                      //color: _controller.drawerSelectedIndex == -1
                      //    ? Colors.white
                      //    : Colors.black,
                      colorFilter: ColorFilter.mode(_controller.drawerSelectedIndex == -1 ? Colors.white : Colors.black, BlendMode.srcIn),
                    ),
                    title: Text(
                      "Change Password",
                      style: TextStyle(
                        color: _controller.drawerSelectedIndex == -1 ? Colors.white : Colors.black,
                      ),
                    ),
                    onTap: () {
                      setState(() {
                        _controller.drawerSelectedIndex = -1;
                      });
                      Navigator.pop(context);
                      Get.to(() => const ChangePasswordViewScreen());
                    },
                    selected: _controller.drawerSelectedIndex == -1,
                    selectedTileColor: Colors.black,
                  ),
                  Visibility(
                    visible: false,
                    child: ListTile(
                      leading: const Icon(Icons.person),
                      title: const Text("Profile"),
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  Visibility(
                    visible: false,
                    child: ListTile(
                      leading: Icon(Icons.logout, color: _controller.drawerSelectedIndex == -2 ? Colors.white : Colors.black),
                      title: Text(
                        "Logout",
                        style: TextStyle(
                          color: _controller.drawerSelectedIndex == -2 ? Colors.white : Colors.black,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _controller.drawerSelectedIndex = -2;
                        });
                        Navigator.pop(context);
                        LogoutDialog.show(
                          context,
                          onLogoutPressed: () {
                            _controller.logoutAPICall(PreferenceUtils.getDeviceId());
                          },
                        );
                      },
                      selected: _controller.drawerSelectedIndex == -2,
                      selectedTileColor: Colors.black,
                    ),
                  ),
                  ListTile(
                    leading: SvgPicture.asset('assets/icon/ic_logout.svg',
                        //color: _controller.drawerSelectedIndex == -2
                        //    ? Colors.white
                        //    : Colors.black,
                        colorFilter: ColorFilter.mode(_controller.drawerSelectedIndex == -2 ? Colors.white : Colors.black, BlendMode.srcIn)),
                    title: Text(
                      "Logout",
                      style: TextStyle(
                        color: _controller.drawerSelectedIndex == -2 ? Colors.white : Colors.black,
                      ),
                    ),
                    onTap: () {
                      setState(() {
                        _controller.drawerSelectedIndex = -2;
                      });
                      Navigator.pop(context);
                      LogoutDialog.show(
                        context,
                        onLogoutPressed: () {
                          _controller.logoutAPICall(PreferenceUtils.getDeviceId());
                        },
                      );
                    },
                    selected: _controller.drawerSelectedIndex == -2,
                    selectedTileColor: Colors.black,
                  ),
                  Visibility(
                    visible: false,
                    child: ListTile(
                      title: Provider.of<ThemeController>(context).isDarkTheme
                          ? const Text(
                              'Dark Mode',
                            ) // Dark theme icon
                          : const Text(
                              'Light Mode',
                            ),
                      leading: Icon(
                        Provider.of<ThemeController>(context).isDarkTheme
                            ? Icons.brightness_2 // Dark theme icon
                            : Icons.brightness_6, // Light theme icon
                        color: Provider.of<ThemeController>(context).isDarkTheme ? Colors.white : Colors.black,
                      ),
                      trailing: Switch(
                        value: Provider.of<ThemeController>(context).isDarkTheme,
                        onChanged: (value) {
                          Provider.of<ThemeController>(context, listen: false).toggleTheme();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          //TODO : Static Menu
          Visibility(
            visible: false,
            child: Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  ListTile(
                    leading: const Icon(Icons.home),
                    title: const Text("Home"),
                    onTap: () {
                      //Navigator.pop(context);
                      Navigator.pop(context);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.airplane_ticket),
                    title: const Text("Vehicle Ticket"),
                    onTap: () {
                      //Navigator.pop(context);
                      Navigator.pop(context);
                      Get.to(() => const VehicleTicketListViewScreen());
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.local_activity),
                    title: const Text("Vehicle Activity"),
                    onTap: () {
                      //Navigator.pop(context);
                      Navigator.pop(context);
                      Get.to(() => const VehicleActivityListViewScreen());
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.query_stats),
                    title: const Text("Vehicle Query"),
                    onTap: () {
                      //Navigator.pop(context);
                      Navigator.pop(context);
                      Get.to(() => const VehicleQueryViewScreen());
                    },
                  ),
                  Visibility(
                    visible: false,
                    child: ListTile(
                      leading: const Icon(Icons.design_services),
                      title: const Text("Service Checklist"),
                      onTap: () {
                        //Navigator.pop(context);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.oil_barrel),
                    title: const Text("Consumption"),
                    onTap: () {
                      //Navigator.pop(context);
                      Navigator.pop(context);
                      Get.to(() => const ConsumptionListViewScreen());
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.location_history),
                    title: const Text("Mobilization"),
                    onTap: () {
                      //Navigator.pop(context);
                      Navigator.pop(context);
                      Get.to(() => const MobilizationListViewScreen());
                    },
                  ),
                  Visibility(
                    visible: false,
                    child: ListTile(
                      leading: const Icon(Icons.present_to_all),
                      title: const Text("Attendance"),
                      onTap: () {
                        //Navigator.pop(context);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.lock),
                    title: const Text("Change Password"),
                    onTap: () {
                      //Navigator.pop(context);
                      Navigator.pop(context);
                      Get.to(() => const ChangePasswordViewScreen());
                    },
                  ),
                  Visibility(
                    visible: false,
                    child: ListTile(
                      leading: const Icon(Icons.person),
                      title: const Text("Profile"),
                      onTap: () {
                        //Navigator.pop(context);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text("Logout"),
                    onTap: () {
                      //Navigator.pop(context);
                      Navigator.pop(context);
                      LogoutDialog.show(
                        context,
                        onLogoutPressed: () {
                          _controller.logoutAPICall(PreferenceUtils.getDeviceId());
                        },
                      );
                    },
                  ),
                  Visibility(
                    visible: false,
                    child: ListTile(
                      title: Provider.of<ThemeController>(context).isDarkTheme
                          ? const Text(
                              'Dark Mode',
                            ) // Dark theme icon
                          : const Text(
                              'Light Mode',
                            ),
                      leading: Icon(
                        Provider.of<ThemeController>(context).isDarkTheme
                            ? Icons.brightness_2 // Dark theme icon
                            : Icons.brightness_6, // Light theme icon
                        color: Provider.of<ThemeController>(context).isDarkTheme ? Colors.white : Colors.black,
                      ),
                      trailing: Switch(
                        value: Provider.of<ThemeController>(context).isDarkTheme,
                        onChanged: (value) {
                          Provider.of<ThemeController>(context, listen: false).toggleTheme();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Container(
            height: 50.0,
            color: ColorConfig.lightPrimaryColor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Padding(
                    padding: Platform.isAndroid ? const EdgeInsets.only(left: 10.0) : const EdgeInsets.only(left: 25.0),
                    child: Text(
                      'Version:${_controller.version}',
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                        fontSize: 12.0,
                      ),
                    ),
                  ),
                ),
                const Row(
                  children: [
                    Text(
                      'Powered By ',
                      style: TextStyle(color: Colors.black, fontSize: 12.0, fontWeight: FontWeight.w400),
                    ),
                    Text(
                      ' : ',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 12.0,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Text(
                      'Omex Infotech',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                        fontSize: 14.0,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(width: 10.0),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUIContent() {
    return _controller.isDashContentLoading
        //? CustomLoader()
        ? Center(
            // Show loading indicator at the center of the screen
            child: Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              child: const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(ColorConfig.lightPrimaryColor),
                strokeWidth: 3,
              ),
            ),
          )
        : SafeArea(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Obx(() => SizedBox(
                          height: MediaQuery.of(context).size.height,
                          child: _controller.isLoading.value && _controller.numberOfVehicleList.isEmpty
                              ? const Center(
                                  child: CircularProgressIndicator(),
                                )
                              : _controller.numberOfVehicleList.isEmpty
                                  ? Center(
                                      child: Text(_controller.statusCode == 0
                                          ? Constants.timeOutMsg
                                          : _controller.statusCode == 204
                                              ? Constants.noDataMsg
                                              : Constants.somethingWrongMsg),
                                    )
                                  : _buildUIMachineCustom(),
                        )),
                    Obx(() => SizedBox(
                          height: MediaQuery.of(context).size.height,
                          child: _controller.isLoading.value && _controller.numberOfTicketList.isEmpty
                              ? const Center(
                                  child: CircularProgressIndicator(),
                                )
                              : _controller.numberOfTicketList.isEmpty
                                  ? Center(
                                      child: Text(_controller.statusCode == 0
                                          ? Constants.timeOutMsg
                                          : _controller.statusCode == 204
                                              ? Constants.noDataMsg
                                              : Constants.somethingWrongMsg),
                                    )
                                  : _buildUITicketCustom(),
                        )),
                    Obx(() => Visibility(
                          visible: true,
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height,
                            child: _controller.isLoading.value && _controller.numberOfConsumptionList.isEmpty
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : _controller.numberOfConsumptionList.isEmpty
                                    ? Center(
                                        child: Text(_controller.statusCode == 0
                                            ? Constants.timeOutMsg
                                            : _controller.statusCode == 204
                                                ? Constants.noDataMsg
                                                : Constants.somethingWrongMsg),
                                      )
                                    : _buildUIFlueConsumption(),
                          ),
                        )),
                  ],
                ),
              ),
            ),
          );
  }

  Widget _buildUIMachineCustom() {
    return Column(
      children: [
        const Divider(
          color: ColorConfig.lightPrimaryColor,
          height: 2,
        ),
        const SizedBox(
          height: 10,
        ),
        Center(
          child: Text(
            'Number Of Total Vehicle - ${_controller.totalVehicleCount.value}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        const Divider(
          color: ColorConfig.lightPrimaryColor,
          height: 2,
        ),
        Visibility(
          visible: false,
          child: PieChart(
            animationDuration: const Duration(milliseconds: 800),
            dataMap: {
              'Active Vehicle': int.parse("45").toDouble(),
              'Idle Vehicle': int.parse("20").toDouble(),
              'In Maintenance Vehicle': int.parse("10").toDouble(),
              'Breakdown Vehicle': int.parse("15").toDouble(),
              'Mobilization Vehicle': int.parse("10").toDouble(),
            },
            chartType: ChartType.disc,
            chartRadius: 120,
            colorList: const [
              Colors.blue,
              Colors.green,
              Colors.orange,
              Colors.red,
              Colors.amber,
            ],
            initialAngleInDegree: 0,
            chartLegendSpacing: 10,
            ringStrokeWidth: 24,
            legendOptions: const LegendOptions(
              showLegendsInRow: false,
              legendPosition: LegendPosition.right,
              showLegends: true,
              legendShape: BoxShape.circle,
              legendTextStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            chartValuesOptions: const ChartValuesOptions(
              showChartValueBackground: false,
              showChartValues: true,
              showChartValuesInPercentage: false,
              showChartValuesOutside: false,
              decimalPlaces: 0,
              chartValueStyle: TextStyle(
                fontSize: 15,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        CustomPieChart(
          dataMap: _controller.dataMapForVehicle,
          machineStatusList: _controller.numberOfVehicleList,
        ),
        Expanded(child: _buildListMachineUI()),

        //Obx(() => Expanded(child: _buildListViewItems())),
      ],
    );
  }

  Widget _buildListMachineUI() {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      //scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        //mainAxisExtent: 200,
        crossAxisSpacing: 0,
        mainAxisSpacing: 0,
      ),
      itemCount: _controller.numberOfVehicleList.length,
      itemBuilder: (BuildContext context, int index) {
        return InkWell(
          onTap: () {
            if (_controller.numberOfVehicleList[index]['CNTMachineStatus'].toString() == '0') {
              CustomSnackBarHelper.showGetXCustomSnackBar(message: 'No data found...');
            } else {
              printInfo("home_view", "call 1");
              Get.to(() => const VehicleDetailsViewScreen(), arguments: {
                'Machine_StatusDesc': _controller.numberOfVehicleList[index]['Machine_StatusDesc'],
                'Machine_StatusID': _controller.numberOfVehicleList[index]['Machine_StatusID'],
                'DashboardType': 'MachineStatus',
              });
            }
          },
          child: SizedBox(
            //height: 130,
            //width: 130,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ShaderMask(
                      shaderCallback: (Rect bounds) {
                        return const LinearGradient(
                          colors: [
                            Colors.blue,
                            Colors.green,
                            Colors.orange,
                            Colors.red,
                            Colors.amber,
                          ],
                        ).createShader(bounds);
                      },
                      child: const Icon(
                        Icons.check_circle,
                        size: 55,
                        color: Colors.white, // This color is used to blend with the gradient
                      ),
                    ),
                    Text(
                      _controller.numberOfVehicleList[index]['CNTMachineStatus'].toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _controller.numberOfVehicleList[index]['Machine_StatusDesc'],
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildUITicketCustom() {
    return Column(
      children: [
        const Divider(
          color: ColorConfig.lightPrimaryColor,
          height: 2,
        ),
        const SizedBox(
          height: 10,
        ),
        Center(
            child: Text(
          'Number Of Total Ticket - ${_controller.totalTicketCount.value}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        )),
        const SizedBox(
          height: 10,
        ),
        const Divider(
          color: ColorConfig.lightPrimaryColor,
          height: 2,
        ),
        Visibility(
          visible: false,
          child: PieChart(
            animationDuration: const Duration(milliseconds: 800),
            dataMap: {
              'Open': int.parse("10").toDouble(),
              'In Progress': int.parse("40").toDouble(),
              'Resolved': int.parse("50").toDouble(),
            },
            chartType: ChartType.disc,
            chartRadius: 120,
            //centerWidget: Text(_homeController.pendingTotalCount.string),
            colorList: const [
              Colors.yellow,
              Colors.red,
              Colors.green,
            ],
            initialAngleInDegree: 0,
            chartLegendSpacing: 10,
            ringStrokeWidth: 24,
            //centerText: "TL : ${_homeController.pendingTotalCount.string}",
            //centerText: _homeController.pendingTotalCount.string,
            //chartLegendStyle: TextStyle(fontSize: 12),
            legendOptions: const LegendOptions(
              showLegendsInRow: false,
              legendPosition: LegendPosition.right,
              showLegends: true,
              legendShape: BoxShape.circle,
              legendTextStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            chartValuesOptions: const ChartValuesOptions(
              showChartValueBackground: false,
              showChartValues: true,
              showChartValuesInPercentage: false,
              showChartValuesOutside: false,
              //decimalPlaces: 1,
              //chartValueStyle: TextStyle(fontSize: 15,color: Colors.black,fontWeight: FontWeight.bold), // Adjust the font size as needed
            ),
          ),
        ),
        CustomPieChart(
          dataMap: _controller.dataMapForTicket,
          machineStatusList: _controller.numberOfTicketList,
        ),
        Expanded(child: _buildListTicketUI()),
      ],
    );
  }

  Widget _buildListTicketUI() {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        //mainAxisExtent: 125,
        crossAxisSpacing: 0,
        mainAxisSpacing: 0,
      ),
      itemCount: _controller.numberOfTicketList.length,
      itemBuilder: (BuildContext context, int index) {
        return InkWell(
          onTap: () {
            if (_controller.numberOfTicketList[index]['CNTMachineTicket'].toString().toString() == '0') {
              CustomSnackBarHelper.showGetXCustomSnackBar(message: 'No data found...');
            } else {
              printInfo("home_view", "call 2");

              Get.to(() => const VehicleDetailsViewScreen(), arguments: {
                'Machine_StatusDesc': _controller.numberOfTicketList[index]['Machine_StatusDesc'],
                'Machine_StatusID': _controller.numberOfTicketList[index]['Machine_StatusID'],
                'DashboardType': 'MachineTicket',
              });
            }
          },
          child: SizedBox(
            //height: 130,
            //width: 130,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ShaderMask(
                      shaderCallback: (Rect bounds) {
                        return const LinearGradient(
                          colors: [
                            Colors.blue,
                            Colors.green,
                            Colors.orange,
                            Colors.red,
                            Colors.amber,
                          ],
                        ).createShader(bounds);
                      },
                      child: const Icon(
                        Icons.check_circle,
                        size: 55,
                        color: Colors.white, // This color is used to blend with the gradient
                      ),
                    ),
                    Text(
                      _controller.numberOfTicketList[index]['CNTMachineTicket'].toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _controller.numberOfTicketList[index]['Machine_StatusDesc'],
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildUIFlueConsumption() {
    return Column(
      children: [
        const Divider(
          color: ColorConfig.lightPrimaryColor,
          height: 2,
        ),
        const SizedBox(
          height: 10,
        ),
        Center(
            child: Text(
          'Number Of Total Flue Consumption - ${_controller.totalConsumptionCount.value}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        )),
        const SizedBox(
          height: 10,
        ),
        const Divider(
          color: ColorConfig.lightPrimaryColor,
          height: 2,
        ),
        Visibility(
          visible: false,
          child: PieChart(
            animationDuration: const Duration(milliseconds: 800),
            dataMap: {
              'Worse Then Limit': int.parse("30").toDouble(),
              'Batter Then Limit': int.parse("70").toDouble(),
            },
            chartType: ChartType.disc,
            chartRadius: 120,
            //centerWidget: Text(_homeController.pendingTotalCount.string),
            colorList: const [
              Colors.red,
              Colors.green,
            ],
            initialAngleInDegree: 0,
            chartLegendSpacing: 20,
            ringStrokeWidth: 24,
            //centerText: "TL : ${_homeController.pendingTotalCount.string}",
            //centerText: _homeController.pendingTotalCount.string,
            //chartLegendStyle: TextStyle(fontSize: 12),
            legendOptions: const LegendOptions(
              showLegendsInRow: false,
              legendPosition: LegendPosition.right,
              showLegends: true,
              legendShape: BoxShape.circle,
              legendTextStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            chartValuesOptions: const ChartValuesOptions(
              showChartValueBackground: false,
              showChartValues: true,
              showChartValuesInPercentage: false,
              showChartValuesOutside: false,
              //decimalPlaces: 1,
              //chartValueStyle: TextStyle(fontSize: 15,color: Colors.black,fontWeight: FontWeight.bold), // Adjust the font size as needed
            ),
          ),
        ),
        CustomPieChart(
          dataMap: _controller.dataMapForConsumption,
          machineStatusList: _controller.numberOfConsumptionList,
        ),
        Expanded(child: _buildListConsumptionUI())
      ],
    );
  }

  Widget _buildListConsumptionUI() {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      //scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        //mainAxisExtent: 200,
        crossAxisSpacing: 0,
        mainAxisSpacing: 0,
      ),
      itemCount: _controller.numberOfConsumptionList.length,
      itemBuilder: (BuildContext context, int index) {
        //return InkWell(
        //  onTap: () {
        //    if (_controller.numberOfConsumptionList[index]['CNTFuelConsumption']
        //        .toString() ==
        //        '0') {
        //      SnackbarHelper.showGetXCustomSnackBar(message: 'No data found...');
        //    } else {
        //      Get.to(const MachineDetailsViewScreen(), arguments: {
        //        'Machine_StatusDesc': _controller.numberOfMachineList[index]
        //        ['Machine_StatusDesc'],
        //        'Machine_StatusID': _controller.numberOfMachineList[index]
        //        ['Machine_StatusID'],
        //        'DashboardType': 'FuelConsumption',
        //      });
        //    }
        //  },
        //  child:

        return SizedBox(
          //height: 130,
          //width: 130,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ShaderMask(
                    shaderCallback: (Rect bounds) {
                      return const LinearGradient(
                        colors: [
                          Colors.blue,
                          Colors.green,
                          Colors.orange,
                          Colors.red,
                          Colors.amber,
                        ],
                      ).createShader(bounds);
                    },
                    child: const Icon(
                      Icons.check_circle,
                      size: 55,
                      color: Colors.white, // This color is used to blend with the gradient
                    ),
                  ),
                  Text(
                    _controller.numberOfConsumptionList[index]['CNTFuelConsumption'].toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    _controller.numberOfConsumptionList[index]['Machine_StatusDesc'],
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
        //);
      },
    );
  }

  void _showMultipleAccountBottomDialog(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (BuildContext context) {
        String prefSiteName = PreferenceUtils.getLoginSiteName().toLowerCase();
        return SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 0),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
              boxShadow: [
                BoxShadow(
                  color: getColorWithOpacity(Colors.grey, 0.5),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Multiple Site',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      itemCount: _controller.siteNameListFinal.length,
                      itemBuilder: (context, index) {
                        bool isSelectedUser = _controller.siteNameListFinal[index]['Text'].toString().toLowerCase() == prefSiteName;
                        return ListTile(
                          title: Text(_controller.siteNameListFinal[index]['Text']),
                          trailing: isSelectedUser
                              ? const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                ) // Show a checkmark for the selected user
                              : null,
                          onTap: () {
                            if (_controller.siteNameListFinal[index]['Text'].toString().toLowerCase() ==
                                PreferenceUtils.getLoginSiteName().toLowerCase()) {
                              Navigator.pop(context);
                            } else {
                              setState(() {
                                prefSiteName = _controller.siteNameListFinal[index]['Text'].toString().toLowerCase(); // Update the selected username
                              });
                              PreferenceUtils.setQueryMachineID('');

                              PreferenceUtils.setLoginSiteName(_controller.siteNameListFinal[index]['Text'].toString().toLowerCase());
                              PreferenceUtils.setLoginSiteId(_controller.siteNameListFinal[index]['value']);

                              //Navigator.pop(context);
                              Navigator.pop(context);
                              Get.offAll(() => const HomeViewScreen());
                            }

                            /*snackBarSuccessMsg(
                            context, 'Your data successfully update.');*/
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> checkForUpdate() async {
    InAppUpdate.checkForUpdate().then((info) {
      setState(() {
        _updateInfo = info;
      });

      _updateInfo?.updateAvailability == UpdateAvailability.updateAvailable
          ? () {
              InAppUpdate.performImmediateUpdate().catchError((e) {
                showSnack(e.toString());
                return AppUpdateResult.inAppUpdateFailed;
              });
            }
          : null;
    }).catchError((e) {
      showSnack(e.toString());
    });
  }

  void showSnack(String text) {
    if (_scaffoldKey.currentContext != null) {
      ScaffoldMessenger.of(_scaffoldKey.currentContext!).showSnackBar(SnackBar(content: Text(text)));
    }
  }
}

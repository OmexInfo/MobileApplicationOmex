import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/screen/home/home_controller.dart';
import 'package:fleet_management/screen/notification/notification_controller.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_msg_show.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../utils/app_utils.dart';

class NotificationViewScreen extends StatefulWidget {
  const NotificationViewScreen({super.key});

  @override
  State<NotificationViewScreen> createState() => _NotificationViewScreenState();
}

class _NotificationViewScreenState extends State<NotificationViewScreen> {
  final NotificationViewController _controller =
      Get.put(NotificationViewController());
  int? _expandedIndex;

  bool _isConnected = true; // Assume connected initially

  Future<void> _checkConnectivity() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    setState(() {
      _isConnected = (connectivityResult != ConnectivityResult.none);
    });
  }

  @override
  void initState() {
    super.initState();
    // Check initial connectivity
    _checkConnectivity();

    Connectivity().onConnectivityChanged.listen((result) {
      if (mounted) {
        setState(() {
          _isConnected = (result != ConnectivityResult.none);
          if (_isConnected) {
            _controller.fetchData();
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) async {
        if (_controller.snackBarShow) {
          Get.closeAllSnackbars();
          //Get.closeCurrentSnackbar();
        }

        HomeController controller = Get.put(HomeController());
        try {
          await Future.wait([
            controller.fetchUserProfile(),
            controller.fetchMenuData(),
            controller.fetchSiteNameAPICall(),
            controller.fetchDashboardData(PreferenceUtils.getLoginSiteId()),
            controller.fetchMachineData(""),
            controller.fetchNotificationData(),
          ]);

          if (kDebugMode) {
            print("Dash controller All API calls completed");
          }
        } catch (error) {
          //if (kDebugMode) {
          //print("Error occurred: $error");
          await Future.wait([
            controller.fetchUserProfile(),
            controller.fetchMenuData(),
            controller.fetchSiteNameAPICall(),
            controller.fetchDashboardData(PreferenceUtils.getLoginSiteId()),
            controller.fetchMachineData(""),
            controller.fetchNotificationData(),
          ]);
          //}
        }
      },
      child: Scaffold(
        appBar: const CustomAppBar(
          title: 'Notification',
        ),
        body: _isConnected
            ? Obx(() {
                if (_controller.isLoading.value &&
                    _controller.notificationList.isEmpty) {
                  return SafeArea(child: _buildNotificationShimmer());
                }

                if (_controller.notificationList.isEmpty) {
                  return Center(
                    child: Text(
                      _controller.statusCode == 0
                          ? Constants.timeOutMsg
                          : _controller.statusCode == 204
                              ? Constants.noDataMsg
                              : Constants.somethingWrongMsg,
                    ),
                  );
                }

                return SafeArea(
                  child: RefreshIndicator(
                    color: ColorConfig.lightPrimaryColor,
                    onRefresh: _controller.fetchData,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: _controller.notificationList.length,
                      itemBuilder: (context, index) {
                        final isRead = _controller.notificationList[index]
                                ['IsReadNotification'] ==
                            'True';
                        return _customUI(
                          _controller.notificationList[index]
                              ['NotificationTitle'],
                          _controller.notificationList[index]
                              ['NotificationMessage'],
                          _controller.notificationList[index]['CreateDate'],
                          isRead,
                          index,
                        );
                      },
                    ),
                  ),
                );
              })
            : CustomMsgShow(
                imagePath: 'assets/images/ic_no_internet.png',
                buttonText: 'Retry',
                msgText: Constants.networkTitleMsg,
                additionalText: Constants.networkMsg,
                onPressed: _controller.fetchData,
              ),
      ),
    );
  }

  Widget _buildNotificationShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: 12,
        itemBuilder: (context, index) {
          return Padding(
            padding:
                const EdgeInsets.only(left: 10, right: 10, top: 15, bottom: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 14,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 64,
                            height: 12,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 12,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 12,
                        width: 180,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(height: 1, color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _customUI(
      String title, String message, String date, bool readUnRead, int index) {
    final List<Color> circleColors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.yellow,
    ];

    return Dismissible(
      key: ValueKey(index),
      direction: DismissDirection.horizontal,
      dismissThresholds: const {
        DismissDirection.startToEnd: 0.25,
        DismissDirection.endToStart: 0.25,
      },
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.red.shade400,
              Colors.red.shade600,
            ],
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.delete_outline_rounded,
              color: Colors.white,
              size: 28,
            ),
            SizedBox(width: 8),
            Text(
              "Delete",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.red.shade600,
              Colors.red.shade400,
            ],
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              "Delete",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            SizedBox(width: 8),
            Icon(
              Icons.delete_outline_rounded,
              color: Colors.white,
              size: 28,
            ),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: const Text("Delete Notification"),
              content: const Text(
                "Are you sure you want to delete this notification?",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text(
                    "Cancel",
                    style: TextStyle(color: Colors.black),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text(
                    "Delete",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
      onDismissed: (direction) {
        _controller.deleteNotificationAPICall(
          _controller.notificationList[index]['App_NotificationHistoryID'],
        );

        Get.snackbar(
          "Deleted",
          "Notification removed successfully",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.black87,
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
          borderRadius: 12,
          duration: const Duration(seconds: 2),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(
          left: 10,
          right: 10,
          top: 8,
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: circleColors[index % circleColors.length],
                child: Text(
                  title.characters.first.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      var historyId = _controller.notificationList[index]
                          ['App_NotificationHistoryID'];

                      _controller.readNotificationAPICall(historyId);

                      var isRead = _controller.notificationList[index]
                          ["IsReadNotification"];

                      if (!parseBool(isRead)) {
                        _controller.notificationList[index]
                            ["IsReadNotification"] = "True";
                      }
                    });
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              softWrap: true,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: readUnRead
                                    ? FontWeight.w500
                                    : FontWeight.w700,
                                color: readUnRead
                                    ? Colors.grey.shade700
                                    : Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            date,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        message,
                        softWrap: true,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ignore: unused_element
  Widget _customUI1(
      String title, String message, String date, bool readUnRead, int index) {
    final List<Color> circleColors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.yellow,
    ];

    return Dismissible(
      key: UniqueKey(),
      direction: DismissDirection.horizontal,
      background: AnimatedContainer(
        duration: const Duration(milliseconds: 1000),
        color: ColorConfig.accentColor,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 20.0),
              child: Icon(
                Icons.delete,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      secondaryBackground: AnimatedContainer(
        duration: const Duration(milliseconds: 1000),
        color: ColorConfig.accentColor,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Padding(
              padding: EdgeInsets.only(right: 20.0),
              child: Icon(
                Icons.delete,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      onDismissed: (direction) {
        _controller.deleteNotificationAPICall(
            _controller.notificationList[index]['App_NotificationHistoryID']);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: getColorWithOpacity(Colors.grey, 0.5),
              spreadRadius: 0,
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: circleColors[index % circleColors.length],
              child: Text(title.characters.first), // Example: Display initials
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    if (_expandedIndex == index) {
                      _expandedIndex =
                          null; // Collapse the currently expanded item
                    } else {
                      _expandedIndex = index; // Expand the tapped item
                    }
                  });
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: readUnRead
                                ? const TextStyle(fontWeight: FontWeight.w900)
                                : const TextStyle(color: Colors.grey),
                          ),
                        ),
                        Text(
                          date,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Adjust spacing as needed
                    Text(
                      message,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    // Adjust spacing as needed
                  ],
                ),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  String _truncateText(String text) {
    const maxLength =
        50; // Change this to the desired max length before truncating.
    return text.length <= maxLength
        ? text
        : '${text.substring(0, maxLength)}...';
  }

  bool parseBool(String str) {
    return ['true', '1', 'yes'].contains(str.toLowerCase());
  }
}

import 'package:divine_savior_2507/utils/preference_utils.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';

import '../../../utils/color_config.dart';
import '../controllers/notification_controller.dart';

class NotificationView1 extends StatefulWidget {
  const NotificationView1({super.key});

  @override
  State<NotificationView1> createState() => _NotificationView1State();
}

class _NotificationView1State extends State<NotificationView1> {
  final NotificationController controller = Get.find();
  int? expandedIndex;
  int? swipedIndex;
  String? swipeDirection;

  @override
  void initState() {
    super.initState();
    controller.refreshNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          SizedBox(height: 10),
          Expanded(child: mainContent()),
        ],
      ),
    );
  }

  Widget mainContent() {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Loading notifications...',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }
      if (controller.notificationList.isNotEmpty) {
        return notificationList();
      }
      return emptyState();
    });
  }

  Widget notificationList() {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.refreshNotifications,
              color: ColorConfig.lightPrimaryColor,
              backgroundColor: Colors.white,
              strokeWidth: 2.5,
              displacement: 40,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: controller.notificationList.length,
                itemBuilder: (context, index) {
                  final notification = controller.notificationList[index];
                  return notificationItemWithSwipe(
                    notification.notificationTitle,
                    notification.notificationMessage,
                    notification.createDate,
                    index,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget notificationItemWithSwipe(String title, String message, String date, int index) {
    return GestureDetector(
      onTap: () {
        if (swipedIndex != null && swipedIndex != index) {
          setState(() {
            swipedIndex = null;
            swipeDirection = null;
          });
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: Stack(
          children: [
            if (swipedIndex == index)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 20.0),
                        child: GestureDetector(
                          onTap: () {
                            controller.deleteNotificationAPICall(
                              PreferenceUtils.getLoginUserId(),
                              controller.notificationList[index].appNotificationHistoryID,
                            );
                            setState(() {
                              swipedIndex = null;
                              swipeDirection = null;
                            });
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.delete, color: Colors.white, size: 20),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Delete',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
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

            GestureDetector(
              onPanUpdate: (details) {
                if (details.delta.dx < -5) {
                  setState(() {
                    swipedIndex = index;
                    swipeDirection = 'left';
                  });
                } else if (details.delta.dx > 5 &&
                    swipedIndex == index &&
                    swipeDirection == 'left') {
                  // Close swipe if swiped back to right
                  setState(() {
                    swipedIndex = null;
                    swipeDirection = null;
                  });
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                transform: Matrix4.translationValues(
                  swipedIndex == index && swipeDirection == 'left' ? -80.0 : 0.0,
                  0.0,
                  0.0,
                ),
                child: notificationItem(title, message, date, index),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget notificationItem(String title, String message, String date, int index) {
    final List<Color> circleColors = [
      Colors.blue.shade500,
      Colors.red.shade500,
      Colors.green.shade500,
      Colors.amber.shade500,
      Colors.purple.shade500,
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ColorConfig.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () {
          setState(() {
            expandedIndex = expandedIndex == index ? null : index;
          });
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(10),
                color: circleColors[index % circleColors.length],
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                title.isNotEmpty ? title.characters.first.toUpperCase() : '?',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          expandedIndex == index ? title : _truncateText(title),
                          overflow: expandedIndex == index ? null : TextOverflow.ellipsis,
                          maxLines: expandedIndex == index ? null : 2,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        children: [
                          FaIcon(FontAwesomeIcons.calendarDays, color: Colors.grey[500], size: 16),
                          const SizedBox(width: 8),
                          Text(
                            date,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    expandedIndex == index ? message : _truncateText(message),
                    overflow: expandedIndex == index ? null : TextOverflow.ellipsis,
                    maxLines: expandedIndex == index ? null : 2,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget headerSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ColorConfig.lightPrimaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.notifications, size: 24, color: ColorConfig.lightPrimaryColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Notifications',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${controller.notificationList.length} notification${controller.notificationList.length == 1 ? '' : 's'}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Obx(
            () => GestureDetector(
              onTap: controller.isRefreshing.value ? null : controller.manualRefresh,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: controller.isRefreshing.value
                      ? Colors.grey[200]
                      : ColorConfig.lightPrimaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: controller.isRefreshing.value
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(ColorConfig.lightPrimaryColor),
                        ),
                      )
                    : Icon(Icons.refresh, size: 20, color: ColorConfig.lightPrimaryColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyState() {
    return RefreshIndicator(
      onRefresh: controller.refreshNotifications,
      color: ColorConfig.lightPrimaryColor,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "No Notifications",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 8),
              Text(
                "You're all caught up! No new notifications at this time.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
              const SizedBox(height: 20),
              emptyStateAction(),
            ],
          ),
        ),
      ),
    );
  }

  Widget emptyStateAction() {
    return Obx(
      () => Column(
        children: [
          Container(
            width: MediaQuery.of(context).size.width * 0.5,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: ColorConfig.accentColor,
            ),
            child: TextButton(
              onPressed: () {
                controller.refreshNotifications();
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: controller.isRefreshing.value
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Refreshing...',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    )
                  : const Text(
                      'Retry',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  String _truncateText(String text) {
    const maxLength = 80;
    return text.length <= maxLength ? text : '${text.substring(0, maxLength)}...';
  }
}

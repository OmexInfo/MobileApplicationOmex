class NotificationResponse1 {
  final int statusCode;
  final String status;
  final String message;
  final List<NotificationItem> data;

  NotificationResponse1({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.data,
  });

  factory NotificationResponse1.fromJson(Map<String, dynamic> json) {
    return NotificationResponse1(
      statusCode: json['StatusCode'] ?? 0,
      status: json['Status'] ?? '',
      message: json['Message'] ?? '',
      data: (json['data'] as List<dynamic>?)?.map((e) => NotificationItem.fromJson(e)).toList() ?? [],
    );
  }
}

class NotificationItem {
  final String appNotificationHistoryID;
  final String userID;
  final String notificationTitle;
  final String notificationMessage;
  final String createDate;

  NotificationItem({
    required this.appNotificationHistoryID,
    required this.userID,
    required this.notificationTitle,
    required this.notificationMessage,
    required this.createDate,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      appNotificationHistoryID: json['App_NotificationHistoryID'] ?? '',
      userID: json['UserID'] ?? '',
      notificationTitle: json['NotificationTitle'] ?? '',
      notificationMessage: json['NotificationMessage'] ?? '',
      createDate: json['CreateDate'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'App_NotificationHistoryID': appNotificationHistoryID,
      'UserID': userID,
      'NotificationTitle': notificationTitle,
      'NotificationMessage': notificationMessage,
      'CreateDate': createDate,
    };
  }
}

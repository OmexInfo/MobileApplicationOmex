import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:divine_savior_2507/data/providers/dio_client.dart';
import 'package:divine_savior_2507/model/notification_response.dart';
import 'package:divine_savior_2507/utils/url.dart';
import 'package:divine_savior_2507/utils/utility.dart';
import 'package:divine_savior_2507/widget/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

import '../../../new/json_data_controller.dart';
import '../../../utils/network.dart';
import '../../product/controllers/home_view_controller.dart';

class NotificationController extends GetxController {
  var notificationList = <NotificationItem>[].obs;
  var isLoading = false.obs;
  var isRefreshing = false.obs;
  var statusCode = 0.obs;

  @override
  Future<void> onInit() async {
    super.onInit();

    try {
      await loadDataFromJson();
    } catch (e) {
      log("Error in NotificationController onInit: $e");
    }
  }

  Future<void> loadDataFromJson() async {
    try {
      isLoading.value = true;
      statusCode.value = 0;
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/api_data';
      final productFolderPath = '$folderPath/notifications.json';
      final file = File(productFolderPath);

      if (await file.exists()) {
        final String response = await file.readAsString();
        final data = jsonDecode(response);

        if (data['response'] != null) {
          notificationList.clear();
          var ss = (data['response']['data'] as List)
              .map((e) => NotificationItem.fromJson(e))
              .toList();
          notificationList.addAll(ss);
          statusCode.value = 200;
        } else {
          statusCode.value = 204;
        }
      } else {
        printE("notifications file not found!");
        statusCode.value = 404;
      }
    } catch (e) {
      printE("error $e");
      statusCode.value = 500;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshNotifications() async {
    try {
      isRefreshing.value = true;
      final homeController = Get.find<HomeViewController>();

      if (homeController.isJsonMode.value) {
        await loadDataFromJson();
      } else {
        await loadDataFromJson();
      }
    } catch (e) {
      log("Error refreshing notifications: $e");
      // CustomSnackBarHelper.showGetXCustomSnackBar(
      //   message: "Failed to refresh notifications",
      //   backgroundColor: Colors.red,
      // );
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<void> manualRefresh() async {
    if (!isLoading.value && !isRefreshing.value) {
      await refreshNotifications();
    }
  }

  Future<void> deleteNotificationAPICall(String userId, String historyId) async {
    try {
      final notificationToDelete = notificationList.firstWhere(
        (item) => item.appNotificationHistoryID == historyId,
        orElse: () => NotificationItem(
          appNotificationHistoryID: historyId,
          notificationTitle: 'Unknown Notification',
          notificationMessage: '',
          createDate: '',
          userID: '',
        ),
      );
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/api_data/notifications.json';
      final file = File(filePath);

      if (await file.exists()) {
        final content = await file.readAsString();
        final Map<String, dynamic> jsonData = jsonDecode(content);

        if (jsonData['response'] != null && jsonData['response']['data'] is List) {
          List<dynamic> dataList = jsonData['response']['data'];

          // Remove the notification by ID
          dataList.removeWhere((item) => item['App_NotificationHistoryID'].toString() == historyId);

          // Update the file content
          jsonData['response']['data'] = dataList;

          await file.writeAsString(jsonEncode(jsonData));

          // Optionally: Remove from in-memory list too
          notificationList.removeWhere((item) => item.appNotificationHistoryID == historyId);

          print("Notification $historyId deleted successfully.");
        } else {
          printE("No valid data found in JSON.");
        }
      } else {
        printE("notifications.json file not found.");
      }
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {"UserID": userId, "NotificationHistoryID": historyId};

        var json = await DioClient().post(deleteNotificationURL, param);
        var response = NotificationResponse1.fromJson(json);

        if (response.statusCode == 200 && response.status == 'OK') {
          notificationList.removeWhere((item) => item.appNotificationHistoryID == historyId);
          CustomSnackBarHelper.showGetXCustomSnackBar(
            message: response.message,
            backgroundColor: Colors.green,
          );
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        }
      } else {
        // Offline - store delete for later sync
        final success = await _storePendingNotificationDelete(historyId, {
          'id': notificationToDelete.appNotificationHistoryID,
          'title': notificationToDelete.notificationTitle,
          'message': notificationToDelete.notificationMessage,
          'createDate': notificationToDelete.createDate,
          'userId': userId,
        });

        if (success) {
          // Remove from local list immediately for UI consistency
          notificationList.removeWhere((item) => item.appNotificationHistoryID == historyId);

          CustomSnackBarHelper.showGetXCustomSnackBar(
            message: "Notification deleted offline. Will sync when online.",
            backgroundColor: Colors.orange,
          );
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(
            message: "Failed to delete notification offline",
            backgroundColor: Colors.red,
          );
        }
      }
    } catch (e) {
      log("Error deleting notification: $e");
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: "Error deleting notification: ${e.toString()}",
      );
    }
  }

  Future<bool> _storePendingNotificationDelete(
    String notificationId,
    Map<String, dynamic> notificationData,
  ) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/offline_data';

      // Ensure directory exists
      final folder = Directory(folderPath);
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }

      final filePath = '$folderPath/pending_notification_deletes.json';

      // Read existing deletes
      List<Map<String, dynamic>> existingDeletes = [];
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_deletes'] != null) {
          existingDeletes = List<Map<String, dynamic>>.from(jsonData['pending_deletes']);
        }
      }

      // Add new delete with metadata
      final deleteData = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'notification_id': notificationId,
        'user_id': notificationData['userId'],
        'notification_data': notificationData,
        'status': 'pending',
        'timestamp': DateTime.now().toIso8601String(),
        'sync_attempts': 0,
      };

      existingDeletes.add(deleteData);

      // Save to file
      final updatedData = {
        'file_info': {
          'type': 'notification_deletes',
          'created': DateTime.now().toIso8601String(),
          'last_updated': DateTime.now().toIso8601String(),
        },
        'pending_deletes': existingDeletes,
        'total_pending': existingDeletes.length,
      };

      await file.writeAsString(const JsonEncoder.withIndent('  ').convert(updatedData));

      log("Notification delete stored for offline sync: $notificationId");
      return true;
    } catch (e) {
      log("Error storing pending notification delete: $e");
      return false;
    }
  }

  Future<Map<String, dynamic>> syncPendingNotificationDeletes() async {
    int successfulDeletes = 0;
    int failedDeletes = 0;
    List<String> errorMessages = [];

    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/offline_data';

      // Load pending deletes from file
      final deleteFile = File('$folderPath/pending_notification_deletes.json');
      List<Map<String, dynamic>> pendingDeletes = [];

      if (await deleteFile.exists()) {
        final jsonString = await deleteFile.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_deletes'] != null) {
          pendingDeletes = List<Map<String, dynamic>>.from(jsonData['pending_deletes']);
        }
      }

      // Sync each pending delete
      for (var pendingDelete in pendingDeletes.where((d) => d['status'] == 'pending')) {
        try {
          final success = await _syncNotificationDeleteOperation(pendingDelete);
          if (success) {
            successfulDeletes++;
            await _markNotificationDeleteAsSynced(pendingDelete['id']);
            log("Notification delete synced successfully: ${pendingDelete['notification_id']}");
          } else {
            failedDeletes++;
            await _incrementNotificationDeleteSyncAttempts(pendingDelete['id']);
            errorMessages.add("Failed to delete notification: ${pendingDelete['notification_id']}");
          }
        } catch (e) {
          failedDeletes++;
          await _incrementNotificationDeleteSyncAttempts(pendingDelete['id']);
          errorMessages.add(
            "Error syncing notification delete ${pendingDelete['notification_id']}: $e",
          );
        }
      }

      final result = {
        'notification_deletes': {'successful': successfulDeletes, 'failed': failedDeletes},
        'total_successful': successfulDeletes,
        'total_failed': failedDeletes,
      };

      if (errorMessages.isNotEmpty) {
        result['error_details'] = errorMessages;
      }

      return result;
    } catch (e) {
      log("Error in syncPendingNotificationDeletes: $e");
      return {
        'error': e.toString(),
        'notification_deletes': {'successful': successfulDeletes, 'failed': failedDeletes},
        'total_successful': successfulDeletes,
        'total_failed': failedDeletes,
      };
    }
  }

  Future<bool> _syncNotificationDeleteOperation(Map<String, dynamic> pendingDelete) async {
    try {
      // Check network connection first
      if (!await Network.isConnected()) {
        log("No internet connection for syncing notification delete");
        return false;
      }

      final notificationId = pendingDelete['notification_id'];
      final userId = pendingDelete['user_id'];

      // Prepare API parameters
      Map<String, dynamic> deleteParams = {
        'UserID': userId,
        'NotificationHistoryID': notificationId,
      };

      // Make the actual API call
      var response = await DioClient().post(deleteNotificationURL, deleteParams);

      if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
        log("Successfully synced notification delete: $notificationId");
        return true;
      } else {
        log("Failed to sync notification delete: ${response['Message'] ?? 'Unknown error'}");
        return false;
      }
    } catch (e) {
      log("Error syncing notification delete operation: $e");
      return false;
    }
  }

  Future<void> _markNotificationDeleteAsSynced(String deleteId) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/offline_data';
      final filePath = '$folderPath/pending_notification_deletes.json';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_deletes'] != null) {
          List<Map<String, dynamic>> pendingList = List<Map<String, dynamic>>.from(
            jsonData['pending_deletes'],
          );

          // Find and update the item
          for (var item in pendingList) {
            if (item['id'] == deleteId) {
              item['status'] = 'synced';
              item['synced_at'] = DateTime.now().toIso8601String();
              break;
            }
          }

          jsonData['pending_deletes'] = pendingList;
          jsonData['file_info']['last_updated'] = DateTime.now().toIso8601String();

          await file.writeAsString(const JsonEncoder.withIndent('  ').convert(jsonData));
        }
      }
    } catch (e) {
      log("Error marking notification delete as synced: $e");
    }
  }

  Future<void> _incrementNotificationDeleteSyncAttempts(String deleteId) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/offline_data';
      final filePath = '$folderPath/pending_notification_deletes.json';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_deletes'] != null) {
          List<Map<String, dynamic>> pendingList = List<Map<String, dynamic>>.from(
            jsonData['pending_deletes'],
          );

          // Find and update the item
          for (var item in pendingList) {
            if (item['id'] == deleteId) {
              item['sync_attempts'] = (item['sync_attempts'] ?? 0) + 1;
              item['last_sync_attempt'] = DateTime.now().toIso8601String();
              break;
            }
          }

          jsonData['pending_deletes'] = pendingList;
          jsonData['file_info']['last_updated'] = DateTime.now().toIso8601String();

          await file.writeAsString(const JsonEncoder.withIndent('  ').convert(jsonData));
        }
      }
    } catch (e) {
      log("Error incrementing notification delete sync attempts: $e");
    }
  }

  Future<Map<String, dynamic>> getPendingNotificationDeleteStats() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/offline_data';
      final deleteFile = File('$folderPath/pending_notification_deletes.json');

      List<Map<String, dynamic>> pendingDeletes = [];

      if (await deleteFile.exists()) {
        final jsonString = await deleteFile.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_deletes'] != null) {
          pendingDeletes = List<Map<String, dynamic>>.from(jsonData['pending_deletes']);
        }
      }

      final pendingCount = pendingDeletes.where((d) => d['status'] == 'pending').length;
      final syncedCount = pendingDeletes.where((d) => d['status'] == 'synced').length;

      return {
        'notifications': {
          'pending': pendingCount,
          'synced': syncedCount,
          'total': pendingDeletes.length,
        },
        'overall': {'pending': pendingCount, 'synced': syncedCount, 'total': pendingDeletes.length},
      };
    } catch (e) {
      log("Error reading pending notification delete stats: $e");
      return {
        'notifications': {'pending': 0, 'synced': 0, 'total': 0},
        'overall': {'pending': 0, 'synced': 0, 'total': 0},
      };
    }
  }

  Future<void> clearSyncedNotificationDeletes() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/offline_data';
      final filePath = '$folderPath/pending_notification_deletes.json';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_deletes'] != null) {
          List<Map<String, dynamic>> pendingList = List<Map<String, dynamic>>.from(
            jsonData['pending_deletes'],
          );

          // Check if all items are synced
          final allSynced = pendingList.every((item) => item['status'] == 'synced');

          if (allSynced && pendingList.isNotEmpty) {
            // Delete the entire file if all items are synced
            await file.delete();
            log("Deleted pending_notification_deletes.json file - all items synced successfully");
          } else {
            // Keep only pending items
            pendingList.removeWhere((item) => item['status'] == 'synced');

            if (pendingList.isEmpty) {
              // Delete the file if no pending items remain
              await file.delete();
              log("Deleted pending_notification_deletes.json file - no pending items remain");
            } else {
              // Update the file with remaining pending items
              jsonData['pending_deletes'] = pendingList;
              jsonData['total_pending'] = pendingList.length;
              jsonData['file_info']['last_updated'] = DateTime.now().toIso8601String();

              await file.writeAsString(const JsonEncoder.withIndent('  ').convert(jsonData));
              log(
                "Updated pending_notification_deletes.json - ${pendingList.length} items still pending",
              );
            }
          }
        }
      }
    } catch (e) {
      log("Error clearing synced notification deletes: $e");
    }
  }

  Future<bool> deleteNotificationDeletesFileIfEmpty() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/offline_data';
      final filePath = '$folderPath/pending_notification_deletes.json';
      final file = File(filePath);

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = jsonDecode(jsonString);

        if (jsonData['pending_deletes'] != null) {
          List<Map<String, dynamic>> pendingList = List<Map<String, dynamic>>.from(
            jsonData['pending_deletes'],
          );

          // Check if there are any pending items
          final hasPendingItems = pendingList.any((item) => item['status'] == 'pending');

          if (!hasPendingItems) {
            await file.delete();
            log("Deleted empty pending_notification_deletes.json file");
            return true;
          }
        } else {
          // File exists but has no pending_deletes array, delete it
          await file.delete();
          log("Deleted invalid pending_notification_deletes.json file");
          return true;
        }
      }
      return false;
    } catch (e) {
      log("Error checking/deleting notification deletes file: $e");
      return false;
    }
  }
}

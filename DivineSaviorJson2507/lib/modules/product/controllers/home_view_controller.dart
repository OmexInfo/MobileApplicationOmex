import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:divine_savior_2507/data/providers/dio_client.dart';
import 'package:divine_savior_2507/model/category_response.dart';
import 'package:divine_savior_2507/model/doctor_list_response.dart';
import 'package:divine_savior_2507/model/product_response.dart';
import 'package:divine_savior_2507/utils/network.dart';
import 'package:divine_savior_2507/utils/preference_utils.dart';
import 'package:divine_savior_2507/utils/url.dart';
import 'package:divine_savior_2507/utils/utility.dart';
import 'package:divine_savior_2507/widget/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

import '../../../model/simple_common_response.dart';
import '../../../new/json_data_controller.dart';
import '../../../widget/widget/custom_full_screen_image_latest2.dart';
import '../../doctor/controllers/edit_doctor_controller.dart';
import '../../notification/controllers/notification_controller.dart';
import '../../profile/controllers/profile_controller.dart';

class HomeViewController extends GetxController {
  HomeViewController();
  final TextEditingController homeSearchController = TextEditingController();
  final TextEditingController productSearchController = TextEditingController();
  final notificationController = Get.put(NotificationController());
  final profileController = Get.put(ProfileController());

  var isDoctorDetailsExpanded = true.obs;

  String addACAPIErrorMSg = '';

  var doctorList = <Doctor>[].obs;
  var allDoctorList = <Doctor>[].obs;

  var actualProductList = <Product>[].obs;
  var actualProductListVisual = <Product>[].obs;

  var categoryWiseProductList = <Product>[].obs;
  var categoryWiseProductListVisual = <Product>[].obs;

  var tempSelectedList = <Product>[].obs;
  var tempSelectedListVisual = <Product>[].obs;

  var selectedProductIds = <String>[].obs;
  var selectedProductIdsVisual = <String>[].obs;

  var categoryList = <CategoryP>[].obs;
  var isCategoryLoading = false.obs;
  var isLoadingAddDoctor = false.obs;
  var isLoading = false.obs;
  var isLoadingUpdate = false.obs;
  var isDisable = false.obs;
  var isLoadingBtn = false.obs;
  var isFetchingAllData = false.obs;
  var currentProgress = 0.0.obs;
  var currentApiName = ''.obs;
  var showJsonSelector = false.obs;
  var isLoadingCategoryContain = false.obs;

  bool isAddAnotherACLoading = false;
  var selectedCategoryName = "All".obs;
  var selectedCategoryID = "".obs;
  int bottomNavIndex = 0;
  ValueNotifier<String> fullName = ValueNotifier<String>('');
  ValueNotifier<String> profileImageValue = ValueNotifier<String>('');

  RxInt currentPage = 1.obs;
  RxInt totalPages = 1.obs;
  var isJsonMode = false.obs;
  var jsonDataController = JsonDataController().obs;
  var allDoctorsFromJson = <Map<String, dynamic>>[].obs;
  var filteredDoctorsFromJson = <Map<String, dynamic>>[].obs;
  List<Map<String, dynamic>> categoryWiseDoctorList = [];
  var actualProductEditList = <Map<String, dynamic>>[].obs;

  TextEditingController searchController = TextEditingController();
  final TextEditingController doctorNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  String uniqId = "";

  // Category View
  TextEditingController nameCategoryController = TextEditingController();
  TextEditingController addressCategoryController = TextEditingController();

  var doctorCategoryNameErrorText = ''.obs;
  var addressCategoryErrorText = ''.obs;

  var isDisableCategory = false.obs;
  var isLoadingBtnCategory = false.obs;

  var selectedCategoryNameHome = "All".obs;
  var selectedCategoryIDHome = "".obs;

  var selectedCategoryNameProduct = "All".obs;
  var selectedCategoryIDProduct = "".obs;

  var selectedCategoryNameAddDoctor = "All".obs;
  var selectedCategoryIDAddDoctor = "".obs;
  var borderColor = Colors.black.obs;
  var borderCategoryColor = Colors.black.obs;
  var selectedFolder = ''.obs;
  var doctorNameErrorText = ''.obs;
  var addressErrorText = ''.obs;

  bool isItemSelected(int itemIndex) {
    final item = categoryWiseProductList[itemIndex];
    final productId = item.productId;
    return selectedProductIds.contains(productId);
  }

  Future<void> syncPendingOfflineData() async {
    try {
      if (!await Network.isConnected()) {
        CustomSnackBarHelper.showGetXCustomSnackBar(
          message: "No internet connection for syncing",
          backgroundColor: Colors.red,
        );
        return;
      }

      final deleteResults = await jsonDataController.value.syncPendingDeletes();
      final insertResults = await jsonDataController.value.syncPendingInsertsFromFile();
      final updatesResults = await jsonDataController.value.syncPendingUpdatesFromFile();

      final profileResults = await jsonDataController.value.syncPendingProfileUpdates();
      final notificationController = Get.find<NotificationController>();
      final notificationDeleteResults = await notificationController
          .syncPendingNotificationDeletes();

      final totalSuccessful =
          (insertResults['total_successful'] ?? 0) +
              (deleteResults['total_successful'] ?? 0) +
              (profileResults['total_successful'] ?? 0) +
              (updatesResults['total_successful'] ?? 0) +
              (notificationDeleteResults['total_successful'] ?? 0);
      final totalFailed =
          (insertResults['total_failed'] ?? 0) +
              (deleteResults['total_failed'] ?? 0) +
              (profileResults['total_failed'] ?? 0) +
              (updatesResults['total_failed'] ?? 0) +
              (notificationDeleteResults['total_failed'] ?? 0);

      String message = "";
      Color backgroundColor = Colors.green;

      // Optional: You can uncomment these lines if you want to show detailed sync messages
      // if (totalSuccessful > 0 && totalFailed == 0) {
      //   message = "Successfully synced $totalSuccessful operations";
      // } else if (totalSuccessful > 0 && totalFailed > 0) {
      //   message = "Synced $totalSuccessful operations, $totalFailed failed";
      //   backgroundColor = Colors.orange;
      // } else if (totalSuccessful == 0 && totalFailed > 0) {
      //   message = "Failed to sync $totalFailed operations";
      //   backgroundColor = Colors.red;
      // } else {
      //   message = "No operations to sync";
      //   backgroundColor = Colors.grey;
      // }

      // CustomSnackBarHelper.showGetXCustomSnackBar(
      //   message: message,
      //   backgroundColor: backgroundColor,
      // );

      if (totalSuccessful > 0) {
        await _refreshAfterSync();

        // Notify NotificationController to refresh notifications
        await notificationController.refreshNotifications();

        // Refresh profile controller to update UI
        final profileController = Get.put(ProfileController());
        await profileController.fetchUserProfileJson();

        // Clean up synced records and delete notification file if completely synced
        await clearAllSyncedRecords();
      }
    } catch (e) {
      log("Error syncing offline data: $e");
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: "Sync error: ${e.toString()}",
        backgroundColor: Colors.red,
      );
    }
  }

  Future<void> _refreshAfterSync() async {
    try {
      if (isJsonMode.value) {
        await loadDataFromJson();
      } else {
        currentPage.value = 1;
        await Future.wait([fetchCategoryListJson(), fetchDoctorListJson(), fetchProductListJson()]);
      }
    } catch (e) {
      log("Error refreshing data after sync: $e");
    }
  }

  Future<void> fetchDoctorListJson() async {
    final directory = await getApplicationDocumentsDirectory();
    final folderPath = '${directory.path}/api_data';
    final productFolderPath = '$folderPath/doctors_summary.json';
    final file = File(productFolderPath);

    if (await file.exists()) {
      final String response = await file.readAsString();
      final data = jsonDecode(response);

      if (data['all_doctors_data'] != null) {
        var ss = (data['all_doctors_data'] as List).map((e) => Doctor.fromJson(e)).toList();
        doctorList.clear();
        doctorList.addAll(ss);
        allDoctorList.value = List.from(doctorList);
      }
    } else {
      printE("doctors summary not found!");
    }

    print(doctorList.length);
  }

  Future<void> fetchProductListJson() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/api_data';
      final productFolderPath = '$folderPath/products.json';

      final file = File(productFolderPath);

      if (await file.exists()) {
        final String response = await file.readAsString();
        final data = jsonDecode(response);

        if (data['response'] != null) {
          var ss = (data['response']['data'] as List).map((e) => Product.fromJson(e)).toList();
          categoryWiseProductList.value = List.of(ss);
          categoryWiseProductListVisual.value = List.of(ss);
          actualProductList.addAll(ss);
          actualProductListVisual.addAll(ss);
        }
      } else {
        printE("products file not found!");
      }
    } catch (e) {
      printE("Error reading products file: $e");
    }
  }

  bool isItemSelectedProduct(int itemIndex) {
    final item = categoryWiseProductListVisual[itemIndex];
    final productId = item.productId;
    return selectedProductIdsVisual.contains(productId);
  }

  Future<void> loadDataFromJson() async {
    try {
      isLoadingCategoryContain.value = true;

      categoryList.clear();
      doctorList.clear();
      actualProductList.clear();

      categoryList.addAll(jsonDataController.value.categoryList as Iterable<CategoryP>);
      allDoctorsFromJson.addAll(jsonDataController.value.doctorList);
      actualProductList.addAll(jsonDataController.value.productList as Iterable<Product>);

      if (jsonDataController.value.userProfile.isNotEmpty) {
        final profile = jsonDataController.value.userProfile;
        profileImageValue.value = profile['ProfileImage'] ?? '';
        fullName.value = profile['FullName'] ?? '';
      }
      await loadAppLabelsFromJson();
      _filterDoctorsFromJson();
      _updateControllers();
    } catch (e) {
      handleException(e);
    } finally {
      isLoadingCategoryContain.value = false;
    }
  }

  void handleException(dynamic e) {
    CustomSnackBarHelper.showGetXCustomSnackBar(
      message: e.toString().replaceAll('Instance of ', '').replaceAll('"', '').replaceAll("'", ''),
    );
  }

  void _updateControllers() {
    final EditDoctorController doctorAddNewController = Get.put(EditDoctorController());
    doctorAddNewController.setCategoryList(categoryList as List<Map<String, dynamic>>);
    doctorAddNewController.setProductList(actualProductList as List<Map<String, dynamic>>);
  }

  Future<void> fetchAppLabels() async {
    if (isJsonMode.value) {
      await loadAppLabelsFromJson();
      return;
    }

    if (await Network.isConnected()) {
      Map<String, dynamic> param = {'UserID': PreferenceUtils.getLoginUserId()};

      try {
        var response = await DioClient().getQueryParam(getapplabels, queryParams: param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          if (data != null && data.isNotEmpty) {
            Map<String, dynamic> labels = data[0];
            await _updateAppLabelsInPreferences(labels);
          }
        } else {
          handleErrorResponse(response);
        }
      } catch (e) {
        log("Error fetching app labels: $e");
      }
    } else {
      showNetworkError();
    }
  }

  Future<Map<String, dynamic>> fetchCategoryListForJson() async {
    try {
      if (!await Network.isConnected()) {
        throw Exception('No internet connection');
      }

      Map<String, dynamic> param = {'Search': "", 'UserID': PreferenceUtils.getLoginUserId()};
      var response = await DioClient().getQueryParam(categoryListURL, queryParams: param);

      return {'response': response};
    } catch (e) {
      return {'error': e.toString(), 'timestamp': DateTime.now().toIso8601String()};
    }
  }

  Future<Map<String, dynamic>> fetchAllDoctorsForJson() async {
    try {
      if (!await Network.isConnected()) {
        throw Exception('No internet connection');
      }

      List<Map<String, dynamic>> allDoctors = [];
      Map<String, dynamic> lastResponse = {};
      int page = 1;
      int maxPages = 100;

      while (page <= maxPages) {
        Map<String, dynamic> param = {
          'pageNumber': page.toString(),
          'UserID': PreferenceUtils.getLoginUserId(),
          'Search': "",
          'categoreyID': "",
        };
        print("=========*=========");
        print(param);
        print("=========*=========");

        var response = await DioClient().getQueryParam(doctorListURL, queryParams: param);
        lastResponse = response;

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          if (data != null && data is List && data.isNotEmpty) {
            allDoctors.addAll(data.cast<Map<String, dynamic>>());
            page++;

            int totalPages = response['totalPages'] ?? 1;
            if (page > totalPages) {
              break;
            }
          } else {
            break;
          }
        } else {
          break;
        }
      }

      return {
        'all_doctors_data': allDoctors,
        'last_response_meta': {
          'StatusCode': lastResponse['StatusCode'],
          'Status': lastResponse['Status'],
          'totalPages': lastResponse['totalPages'],
        },
      };
    } catch (e) {
      return {
        'api_endpoint': "doctorlist",
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  Future<Map<String, dynamic>> fetchAllProductsForJson() async {
    try {
      if (!await Network.isConnected()) {
        throw Exception('No internet connection');
      }
      Map<String, dynamic> param = {
        'Search': "",
        'CategoreyID': "",
        'MstrDoctorID': "",
        'UserID': PreferenceUtils.getLoginUserId(),
      };

      var response = await DioClient().getQueryParam(
        productWithoutPaginationListURL,
        queryParams: param,
      );

      Map<String, dynamic> modifiedResponse = await processApiResponse({'response': response});

      return modifiedResponse;
    } catch (e) {
      return {'error': e.toString(), 'timestamp': DateTime.now().toIso8601String()};
    }
  }

  Future<Map<String, dynamic>> processApiResponse(Map<String, dynamic> apiResponse) async {
    try {
      if (apiResponse["response"]?["data"] is List) {
        List data = apiResponse["response"]["data"];

        for (var item in data) {
          if (item["Image"] != null && item["Image"].toString().isNotEmpty) {
            String? localPath = await downloadImage(item["Image"]);
            if (localPath != null) {
              item["Image"] = localPath; // replace URL with local path
            }
          }
        }
      }

      return apiResponse;
    } catch (e) {
      printE("Error processing API response: $e");
      return apiResponse;
    }
  }

  Future<Map<String, dynamic>> fetchUserProfileForJson() async {
    try {
      if (!await Network.isConnected()) {
        throw Exception('No internet connection');
      }

      Map<String, dynamic> param = {'UserID': PreferenceUtils.getLoginUserId()};

      var response = await DioClient().getQueryParam(getProfileURL, queryParams: param);

      return {'response': response};
    } catch (e) {
      return {'error': e.toString(), 'timestamp': DateTime.now().toIso8601String()};
    }
  }

  Future<Map<String, dynamic>> syncNotificationHistoryForJson() async {
    try {
      if (!await Network.isConnected()) {
        throw Exception('No internet connection');
      }

      Map<String, dynamic> param = {'UserID': PreferenceUtils.getLoginUserId()};
      var response = await DioClient().getQueryParam(notificationListURL, queryParams: param);
      return {'response': response};
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: e.toString(),
        backgroundColor: Colors.red,
      );
      return {};
    }
  }

  Future<Map<String, dynamic>> fetchAppLabelsForJson() async {
    try {
      if (!await Network.isConnected()) {
        throw Exception('No internet connection');
      }

      Map<String, dynamic> param = {'UserID': PreferenceUtils.getLoginUserId()};

      var response = await DioClient().getQueryParam(getapplabels, queryParams: param);

      return {
        'api_endpoint': getapplabels,
        'request_params': param,
        'response': response,
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {
        'api_endpoint': '',
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  Future<Map<String, dynamic>> getSyncStatus() async {
    var insertData = await jsonDataController.value.getPendingInsertsStatsFromFile();
    var deleteData = await _getPendingDeleteStats();
    var profileData = await jsonDataController.value.getPendingProfileUpdateStats();

    // Add notification delete stats
    final notificationController = Get.find<NotificationController>();
    var notificationDeleteData = await notificationController.getPendingNotificationDeleteStats();

    return {
      'doctors': {
        'pending':
        (insertData['doctors']['pending'] ?? 0) + (deleteData['doctors']['pending'] ?? 0),
        'total': (insertData['doctors']['total'] ?? 0) + (deleteData['doctors']['total'] ?? 0),
      },
      'products': {
        'pending':
        (insertData['products']['pending'] ?? 0) + (deleteData['products']['pending'] ?? 0),
        'total': (insertData['products']['total'] ?? 0) + (deleteData['products']['total'] ?? 0),
      },
      'profiles': {
        'pending': profileData['profiles']['pending'] ?? 0,
        'total': profileData['profiles']['total'] ?? 0,
      },
      'notifications': {
        'pending': notificationDeleteData['notifications']['pending'] ?? 0,
        'total': notificationDeleteData['notifications']['total'] ?? 0,
      },
      'overall': {
        'pending':
        (insertData['overall']['pending'] ?? 0) +
            (deleteData['overall']['pending'] ?? 0) +
            (profileData['profiles']['pending'] ?? 0) +
            (notificationDeleteData['overall']['pending'] ?? 0),
        'total':
        (insertData['overall']['total'] ?? 0) +
            (deleteData['overall']['total'] ?? 0) +
            (profileData['profiles']['total'] ?? 0) +
            (notificationDeleteData['overall']['total'] ?? 0),
      },
      'deletes': deleteData,
      'profile_updates': profileData,
      'notification_deletes': notificationDeleteData,
    };
  }

  // Add this method to clear synced notification records after successful sync
  Future<void> clearAllSyncedRecords() async {
    try {
      await jsonDataController.value.clearSyncedRecords();
      await jsonDataController.value.clearSyncedProfileUpdates();

      // Clear synced notification deletes
      final notificationController = Get.find<NotificationController>();
      await notificationController.clearSyncedNotificationDeletes();

      log("All synced records cleared successfully");
    } catch (e) {
      log("Error clearing synced records: $e");
    }
  }

  void toggleSelectedItem(int itemIndex, bool isSelected) {
    final item = categoryWiseProductList[itemIndex];
    final productId = item.productId;

    final productIndex = actualProductList.indexWhere((product) => product.productId == productId);
    if (productIndex != -1) {
      actualProductList[productIndex].isProductChecked = isSelected.toString();
    }

    if (isSelected) {
      if (!selectedProductIds.contains(productId)) {
        selectedProductIds.add(productId);
        tempSelectedList.add(item);
      }
    } else {
      selectedProductIds.remove(productId);
      tempSelectedList.removeWhere((product) => product.productId == productId);
    }
  }

  void toggleSelectedItemProduct(int itemIndex, bool isSelected) {
    final item = categoryWiseProductListVisual[itemIndex];
    final productId = item.productId;

    final productIndex = actualProductListVisual.indexWhere(
          (product) => product.productId == productId,
    );
    if (productIndex != -1) {
      actualProductListVisual[productIndex].isProductChecked = isSelected.toString();
    }

    if (isSelected) {
      if (!selectedProductIdsVisual.contains(productId)) {
        selectedProductIdsVisual.add(productId);
        tempSelectedListVisual.add(item);
      }
    } else {
      selectedProductIdsVisual.remove(productId);
      tempSelectedListVisual.removeWhere((product) => product.productId == productId);
    }
  }

  @override
  void onInit() {
    super.onInit();

    if (PreferenceUtils.getIsLoginFirstTime()) {
      fetchAllDataAndSaveToSeparateJsonFiles();
    } else {
      fetchCategoryListJson().then((ss) {
        fetchProductListJson();
      });
      fetchDoctorListJson();
    }
  }

  getAllDoctor() async {
    final directory = await getApplicationDocumentsDirectory();
    final folderPath = '${directory.path}/api_data';
    final doctorsFolderPath = '$folderPath/doctors';
    List<String> savedFiles = [];

    // currentApiName.value = 'Syncing data...';

    final allDoctorsResponse = await fetchAllDoctorsForJson();

    if (allDoctorsResponse['all_doctors_data'] != null) {
      List<Map<String, dynamic>> allDoctors = allDoctorsResponse['all_doctors_data'];
      int totalDoctors = allDoctors.length;
      int processedDoctors = 0;

      // Create individual doctor JSON files with their complete information
      for (var doctor in allDoctors) {
        try {
          String doctorId = doctor['value']?.toString() ?? '';
          String doctorName = doctor['Text']?.toString() ?? 'Unknown_Doctor';

          // Clean doctor name for filename (remove special characters)
          String cleanDoctorName = doctorName
              .replaceAll(RegExp(r'[^\w\s-]'), '')
              .replaceAll(RegExp(r'\s+'), '_')
              .trim();

          if (doctorId.isNotEmpty) {
            // Smooth progress from 0 to 1
            currentProgress.value = processedDoctors / totalDoctors;

            // Fetch complete doctor information including products
            Map<String, dynamic> doctorCompleteInfo = await _fetchDoctorCompleteInformation(
              doctorId,
              doctor,
            );

            await downloadImagesFromList(doctorCompleteInfo['data'], "ProdcutImage");

            // Save individual doctor file
            String doctorFileName = '${cleanDoctorName}_$doctorId.json';
            String doctorFilePath = '$doctorsFolderPath/$doctorFileName';

            await _saveIndividualJsonFile(doctorCompleteInfo, doctorFilePath);
            savedFiles.add('doctors/$doctorFileName');

            processedDoctors++;
          }
        } catch (e) {
          log('Error processing doctor ${doctor['Text']}: $e');
          processedDoctors++;
          currentProgress.value = processedDoctors / totalDoctors;
        }
      }
    }

    final doctorResponse = await fetchAllDoctorsForJson();
    await _saveIndividualJsonFile(doctorResponse, '$folderPath/doctors_summary.json');
    savedFiles.add('doctors_summary.json');

    currentProgress.value = 1.0;
    currentApiName.value = 'Complete!';

    doctorList.clear();
    await fetchDoctorListJson();
  }

  Future<void> fetchAllDataAndSaveToSeparateJsonFiles() async {
    List<String> savedFiles = [];
    try {
      isFetchingAllData.value = true;
      currentProgress.value = 0.0;
      currentApiName.value = 'Data is syncing. Please wait.';

      if (!await Network.isConnected()) {
        CustomSnackBarHelper.showGetXCustomSnackBar(
          message: 'No internet connection',
          backgroundColor: Colors.red,
        );
        return;
      }

      await syncPendingOfflineData();
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/api_data';
      final doctorsFolderPath = '$folderPath/doctors';

      final folder = Directory(folderPath);
      if (!await folder.exists()) await folder.create(recursive: true);

      final doctorsFolder = Directory(doctorsFolderPath);
      if (!await doctorsFolder.exists()) await doctorsFolder.create(recursive: true);

      // ====================================================================
      // Calculate total work units for smooth progress
      // ====================================================================
      // Fetch doctors list
      final allDoctorsResponse = await fetchAllDoctorsForJson();

      List<Map<String, dynamic>> allDoctors = [];
      if (allDoctorsResponse['all_doctors_data'] != null) {
        allDoctors = allDoctorsResponse['all_doctors_data'];
      }

      int totalDoctors = allDoctors.length;
      const int totalApis = 6; // Categories, Summary, Products, Profile, Notifications, Labels

      // Total work: each doctor (fetch + download images + save) + 6 APIs + UI update
      int totalWorkUnits = (totalDoctors * 2) + totalApis + 2; // *2 for fetch+images, +2 for UI tasks
      int completedWorkUnits = 0;

      // ====================================================================
      // Process individual doctors with smooth progress
      // ====================================================================
      for (var doctor in allDoctors) {
        try {
          String doctorId = doctor['value']?.toString() ?? '';
          String doctorName = doctor['Text']?.toString() ?? 'Unknown_Doctor';

          String cleanDoctorName = doctorName
              .replaceAll(RegExp(r'[^\w\s-]'), '')
              .replaceAll(RegExp(r'\s+'), '_')
              .trim();

          if (doctorId.isNotEmpty) {
            // Fetch doctor info
            Map<String, dynamic> doctorCompleteInfo = await _fetchDoctorCompleteInformation(
              doctorId,
              doctor,
            );

            completedWorkUnits++;
            currentProgress.value = completedWorkUnits / totalWorkUnits;

            // Download images for this doctor
            await downloadImagesFromList(doctorCompleteInfo['data'], "ProdcutImage");

            completedWorkUnits++;
            currentProgress.value = completedWorkUnits / totalWorkUnits;

            String doctorFileName = '${cleanDoctorName}_$doctorId.json';
            String doctorFilePath = '$doctorsFolderPath/$doctorFileName';

            await _saveIndividualJsonFile(doctorCompleteInfo, doctorFilePath);
            savedFiles.add('doctors/$doctorFileName');
          }
        } catch (e) {
          log('Error processing doctor ${doctor['Text']}: $e');
          // Still count as completed to maintain progress
          completedWorkUnits += 2;
          currentProgress.value = completedWorkUnits / totalWorkUnits;
        }
      }

      // ====================================================================
      // Fetch remaining API data with smooth progress
      // ====================================================================

      // API 1: Categories
      final categoryResponse = await fetchCategoryListForJson();
      await _saveIndividualJsonFile(categoryResponse, '$folderPath/categories.json');
      savedFiles.add('categories.json');
      completedWorkUnits++;
      currentProgress.value = completedWorkUnits / totalWorkUnits;

      // API 2: All Doctors Summary
      final doctorResponse = await fetchAllDoctorsForJson();
      await _saveIndividualJsonFile(doctorResponse, '$folderPath/doctors_summary.json');
      savedFiles.add('doctors_summary.json');
      completedWorkUnits++;
      currentProgress.value = completedWorkUnits / totalWorkUnits;

      // API 3: Products
      final productResponse = await fetchAllProductsForJson();
      await _saveIndividualJsonFile(productResponse, '$folderPath/products.json');
      savedFiles.add('products.json');
      completedWorkUnits++;
      currentProgress.value = completedWorkUnits / totalWorkUnits;

      // API 4: User Profile
      final profileResponse = await fetchUserProfileForJson();
      await _saveIndividualJsonFile(profileResponse, '$folderPath/user_profile.json');
      savedFiles.add('user_profile.json');
      completedWorkUnits++;
      currentProgress.value = completedWorkUnits / totalWorkUnits;

      // API 5: Notifications
      final notificationResponse = await syncNotificationHistoryForJson();
      await _saveIndividualJsonFile(notificationResponse, '$folderPath/notifications.json');
      savedFiles.add('notifications.json');
      completedWorkUnits++;
      currentProgress.value = completedWorkUnits / totalWorkUnits;

      // API 6: App Labels
      final appLabelsResponse = await fetchAppLabelsForJson();
      await _saveIndividualJsonFile(appLabelsResponse, '$folderPath/app_labels.json');
      savedFiles.add('app_labels.json');
      completedWorkUnits++;
      currentProgress.value = completedWorkUnits / totalWorkUnits;

      // ====================================================================
      // Update UI
      // ====================================================================
      await _clearExistingData();
      completedWorkUnits++;
      currentProgress.value = completedWorkUnits / totalWorkUnits;

      await _loadFreshDataAfterSync();
      completedWorkUnits++;
      currentProgress.value = completedWorkUnits / totalWorkUnits;

      await clearAllSyncedRecords();

      // Complete
      currentApiName.value = 'Complete!';
      currentProgress.value = 1.0;

      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: 'Data synced successfully!',
        backgroundColor: Colors.green,
      );

      final updateProfileFilePath = '$folderPath/updateprofile.json';
      final updateProfileFile = File(updateProfileFilePath);
      if (await updateProfileFile.exists()) {
        await updateProfileFile.delete();
        print('updateprofile.json deleted after sync.');
      }

      await notificationController.refreshNotifications();
      profileController.fetchUserProfileJson();

      printDataI(
        "Data sync and UI update completed!",
        '${savedFiles.length + 1} files saved in: api_data\nIndividual doctor files: ${savedFiles.where((file) => file.startsWith('doctors/')).length}\nUI refreshed with latest data',
      );
    } catch (e) {
      log("Error fetching all data: $e");
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: 'Error: ${e.toString()}',
        backgroundColor: Colors.red,
      );
    } finally {
      isFetchingAllData.value = false;
      currentProgress.value = 0.0;
      currentApiName.value = '';
      PreferenceUtils.setIsLoginFirstTime(false);
    }
  }

  Future<void> _loadFreshDataAfterSync() async {
    try {
      await fetchCategoryListJson();
      await fetchDoctorListJson();
      await fetchProductListJson();
      await loadAppLabelsFromJson();
      update();
      log(
        "Loaded fresh data after sync - Categories: ${categoryList.length}, Doctors: ${doctorList.length}, Products: ${actualProductList.length}",
      );
    } catch (e) {
      log("Error loading fresh data after sync: $e");
    }
  }

  // Add this new method to clear existing data
  Future<void> _clearExistingData() async {
    try {
      // Clear all observable lists
      doctorList.clear();
      allDoctorList.clear();
      categoryList.clear();
      actualProductList.clear();
      actualProductListVisual.clear();
      categoryWiseProductList.clear();
      categoryWiseProductListVisual.clear();

      // Reset selected values
      selectedCategoryIDHome.value = "";
      selectedCategoryNameHome.value = "All";
      selectedCategoryIDProduct.value = "";
      selectedCategoryNameProduct.value = "All";

      // Clear search
      searchController.clear();
      productSearchController.clear();

      log("Cleared existing data from UI");
    } catch (e) {
      log("Error clearing existing data: $e");
    }
  }

  Future<void> _saveIndividualJsonFile(Map<String, dynamic> data, String filePath) async {
    try {
      final file = File(filePath);
      final jsonString = const JsonEncoder.withIndent('  ').convert(data);
      await file.writeAsString(jsonString);
      log("JSON file saved at: $filePath");
    } catch (e) {
      log("Error saving JSON file at $filePath: $e");
      // throw Exception('Failed to save JSON file: $e');
    }
  }

  Future<Map<String, dynamic>> _fetchDoctorCompleteInformation(
      String doctorId,
      Map<String, dynamic> doctorBasicInfo,
      ) async {
    try {
      Map<String, dynamic> param = {'Search': "", 'DoctorID': doctorId};

      var response = await DioClient().getQueryParam(productImageViewURL, queryParams: param);

      return {
        'StatusCode': response['StatusCode'],
        'Status': response['Status'],
        'Message': response['Message'],
        'data': response['data'],
      };
    } catch (e) {
      return {
        'doctor_basic_info': doctorBasicInfo,
        'error': e.toString(),
        'api_endpoint': "getproductforview",
        'timestamp': DateTime.now().toIso8601String(),
        'doctor_id': doctorId,
      };
    }
  }

  Future<void> fetchCategoryListJson() async {
    var productFolderPath = await getFilePath("categories.json");
    final file = File(productFolderPath);
    if (await file.exists()) {
      final data = jsonDecode(await file.readAsString());
      if (data['response'] != null) {
        var response = CategoryResponse.fromJson(data['response']);
        var list = response.data;
        categoryList.clear();
        categoryList.addAll(list);
        filterProductListByCategory('0', 'All');
        filterDoctorListByCategory('0', 'All');
      }
    } else {
      printE("products file not found!");
    }
  }

  Future<void> deleteAPIData(BuildContext context, String doctorID) async {
    try {
      final doctorToDelete = doctorList.firstWhere(
            (doctor) => doctor.id == doctorID,
        orElse: () => Doctor(
          id: doctorID,
          text: 'Unknown Doctor',
          doctorAddress: '',
          username: 'Unknown',
          categoryIds: [],
        ),
      );

      if (await Network.isConnected()) {
        // Online - perform immediate delete
        final Map<String, dynamic> params = {
          'UserID': PreferenceUtils.getLoginUserId(),
          'MstrDoctorID': doctorID,
        };
        print("==============================");
        print(params);
        print("==============================");
        final json = await DioClient().post(deleteDoctorURL, params);
        SimpleCommonResponse response = SimpleCommonResponse.fromJson(json);

        if (response.statusCode == 200 && response.status == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(
            message: response.message,
            backgroundColor: Colors.green,
          );
          currentPage = 1.obs;
          doctorList.removeWhere((doctor) => doctor.id == doctorID);
        } else {
          handleErrorResponse(response.statusCode, msg: response.message);
        }
      } else {
        // Offline - store delete for later sync
        final success = await jsonDataController.value.storePendingDelete(doctorID, 'doctor', {
          'id': doctorToDelete.id,
          'name': doctorToDelete.text,
          'address': doctorToDelete.doctorAddress,
          'username': doctorToDelete.username,
        });

        if (success) {
          // Remove from local list immediately for UI consistency
          doctorList.removeWhere((doctor) => doctor.id == doctorID);
          allDoctorList.removeWhere((doctor) => doctor.id == doctorID);

          CustomSnackBarHelper.showGetXCustomSnackBar(
            message: "Doctor deleted offline. Will sync when online.",
            backgroundColor: Colors.orange,
          );
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(
            message: "Failed to delete doctor offline",
            backgroundColor: Colors.red,
          );
        }
      }
    } catch (e) {
      handleErrorResponse(0, msg: e.toString());
    }
  }

  void filterProductListByCategory(String categoryValue, String categoryName) {
    selectedCategoryIDProduct.value = categoryValue;
    selectedCategoryNameProduct.value = categoryName;

    if (categoryName.toLowerCase() == 'all') {
      categoryWiseProductList.value = List.from(actualProductList);
    } else {
      categoryWiseProductList.value = actualProductList
          .where((doctor) => doctor.categoryId == categoryValue)
          .toList();
    }
  }

  void filterProductListByCategoryVisual(String categoryValue, String categoryName) {
    selectedCategoryIDProduct.value = categoryValue;
    selectedCategoryNameProduct.value = categoryName;

    if (categoryName.toLowerCase() == 'all') {
      categoryWiseProductListVisual.value = List.from(actualProductListVisual);
    } else {
      categoryWiseProductListVisual.value = actualProductListVisual
          .where((doctor) => doctor.categoryId == categoryValue)
          .toList();
    }
  }

  Future<void> addDoctor(BuildContext context) async {
    if (doctorNameController.text.isEmpty) {
      doctorNameErrorText.value = 'Please enter ${PreferenceUtils.getDoctorNameLabel()}';
      borderColor.value = Colors.red;
    } else if (tempSelectedList.isEmpty) {
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: "Please Select At least One ${PreferenceUtils.getProductCategoryTitleLabel()}.",
      );
    } else {
      isLoadingBtn.value = true;
      isDisable.value = true;

      try {
        // final homeController = Get.find<HomeViewController>();

        try {
          if (await Network.isConnected()) {
            Map<String, dynamic> param = {
              'MstrDoctorID': uniqId,
              'MstrDoctorName': doctorNameController.text,
              'MstrDoctorAddress': addressController.text,
              'UserID': PreferenceUtils.getLoginUserId(),
              'CreatedBy': PreferenceUtils.getLoginUserId(),
              'MDLForProductListing': tempSelectedList,
            };
            print("3***********************");
            print(param);
            print("3***********************");

            var response = await DioClient().post(insertDoctorURL, param);

            if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
              CustomSnackBarHelper.showGetXCustomSnackBar(
                message: response['Message'],
                backgroundColor: Colors.green,
              );
              getAllDoctor();
            } else {
              throw Exception(response['Message'] ?? 'Failed to insert doctor');
            }
          } else {
            await insertDoctorToJson();
          }
        } catch (e) {
          log("Error inserting doctor to API: $e");
          rethrow;
        }

        clearFormAfterSuccess();
        HomeViewController controller = Get.put(HomeViewController());
        controller.currentPage.value = 1;
      } catch (e) {
        CustomSnackBarHelper.showGetXCustomSnackBar(
          message: e
              .toString()
              .replaceAll('Instance of ', '')
              .replaceAll('"', '')
              .replaceAll("'", ''),
        );
      } finally {
        isDisable.value = false;
        isLoadingBtn.value = false;
      }
    }
  }

  Future<void> addDoctorCategory(BuildContext context) async {
    if (nameCategoryController.text.isEmpty) {
      doctorCategoryNameErrorText.value = 'Please enter ${PreferenceUtils.getDoctorNameLabel()}';
      borderCategoryColor.value = Colors.red;
    } else if (tempSelectedListVisual.isEmpty) {
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: "Please Select At least One ${PreferenceUtils.getProductCategoryTitleLabel()}.",
      );
    } else {
      isLoadingBtnCategory.value = true;
      isDisableCategory.value = true;

      try {
        try {
          if (await Network.isConnected()) {
            Map<String, dynamic> param = {
              'MstrDoctorID': uniqId,
              'MstrDoctorName': nameCategoryController.text,
              'MstrDoctorAddress': addressCategoryController.text,
              'UserID': PreferenceUtils.getLoginUserId(),
              'CreatedBy': PreferenceUtils.getLoginUserId(),
              'MDLForProductListing': tempSelectedListVisual,
            };
            print("3***********************");
            print(param);
            print("3***********************");

            var response = await DioClient().post(insertDoctorURL, param);

            if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
              CustomSnackBarHelper.showGetXCustomSnackBar(
                message: response['Message'],
                backgroundColor: Colors.green,
              );
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CustomFullScreenImageLatest2(
                    doctorID: "",
                    list: tempSelectedListVisual,
                    initialIndex: 0,
                  ),
                ),
              ).then((_) {
                Future.delayed(Duration(microseconds: 1), () {
                  tempSelectedListVisual.clear();
                  selectedProductIdsVisual.clear();
                });
              });
              nameCategoryController.clear();

              addressCategoryController.clear();

              getAllDoctor();
            } else {
              throw Exception(response['Message'] ?? 'Failed to insert doctor');
            }
          } else {
            await insertCategoryDoctorToJson();
          }
        } catch (e) {
          log("Error inserting doctor to API: $e");
          rethrow;
        }

        clearCategoryFormAfterSuccess();
        HomeViewController controller = Get.put(HomeViewController());
        controller.currentPage.value = 1;
      } catch (e) {
        CustomSnackBarHelper.showGetXCustomSnackBar(
          message: e
              .toString()
              .replaceAll('Instance of ', '')
              .replaceAll('"', '')
              .replaceAll("'", ''),
        );
      } finally {
        isLoadingBtnCategory.value = false;
        isDisableCategory.value = false;
      }
    }
  }

  void clearFormAfterSuccess() {
    doctorNameController.clear();
    addressController.clear();
    selectedProductIds.clear();
    tempSelectedList.clear();
    selectedCategoryName.value = "ALL";
    doctorNameErrorText.value = '';
    addressErrorText.value = '';
    borderColor.value = Colors.black;
  }

  void clearCategoryFormAfterSuccess() {
    nameCategoryController.clear();
    addressCategoryController.clear();
    // selectedProductIdsVisual.clear();
    // tempSelectedListVisual.clear();
    selectedCategoryName.value = "ALL";
    doctorCategoryNameErrorText.value = '';
    addressCategoryErrorText.value = '';
    borderCategoryColor.value = Colors.black;
  }

  void updateDoctor() async {
    isLoadingUpdate.value = true;
    await Future.delayed(const Duration(seconds: 1));
    isLoadingUpdate.value = false;
  }

  void loadDoctorDetails(Doctor doctor) {}

  Future<void> loadAppLabelsFromJson() async {
    if (isJsonMode.value) {
      try {
        final labels = jsonDataController.value.getAllAppLabels();
        if (labels.isNotEmpty) {
          await _updateAppLabelsInPreferences(labels);
          log("App labels loaded from JSON: ${labels.length} labels");
        }
      } catch (e) {
        log("Error loading app labels from JSON: $e");
      }
    }
  }

  Future<void> _updateAppLabelsInPreferences(Map<String, dynamic> labels) async {
    try {
      if (labels.containsKey('TitleName')) {
        await PreferenceUtils.setTitleName(labels['TitleName'].toString());
      }
      if (labels.containsKey('ProductTitleLabel')) {
        await PreferenceUtils.setProductTitleLabel(labels['ProductTitleLabel'].toString());
      }
      if (labels.containsKey('ProductNameLabel')) {
        await PreferenceUtils.setProductNameLabel(labels['ProductNameLabel'].toString());
      }
      if (labels.containsKey('ProductCategoryTitleLabel')) {
        await PreferenceUtils.setProductCategoryTitleLabel(
          labels['ProductCategoryTitleLabel'].toString(),
        );
      }
      if (labels.containsKey('AddUserLabel')) {
        await PreferenceUtils.setAddUserLabel(labels['AddUserLabel'].toString());
      }
      if (labels.containsKey('UpdateUserLabel')) {
        await PreferenceUtils.setUpdateUserLabel(labels['UpdateUserLabel'].toString());
      }
      if (labels.containsKey('ByDefaultCategory')) {
        await PreferenceUtils.setByDefaultCategoryName(labels['ByDefaultCategory'].toString());
      }
      if (labels.containsKey('LoginBgImageUrl')) {
        await PreferenceUtils.setLoginScreenBGImage(labels['LoginBgImageUrl'].toString());
      }

      log("App labels updated in preferences");
    } catch (e) {
      log("Error updating app labels in preferences: $e");
    }
  }

  void _filterDoctorsFromJson() {
    filteredDoctorsFromJson.value = jsonDataController.value.getFilteredDoctors(
      categoryId: selectedCategoryName.value == 'ALL' ? null : selectedCategoryID.value,
      searchText: searchController.text.isEmpty ? null : searchController.text,
    );

    doctorList.value = filteredDoctorsFromJson as List<Doctor>;
    categoryWiseDoctorList = filteredDoctorsFromJson;
  }

  void filterDoctorListByCategory(String categoryValue, String categoryName) {
    selectedCategoryIDHome.value = categoryValue;
    selectedCategoryNameHome.value = categoryName;

    if (categoryName.toLowerCase() == 'all') {
      doctorList.value = List.from(allDoctorList);
    } else {
      doctorList.value = allDoctorList
          .where((doctor) => doctor.categoryIds.contains(categoryValue))
          .toList();
    }
  }

  Future<void> insertDoctorToJson() async {
    try {
      final homeController = Get.find<HomeViewController>();

      Map<String, dynamic> param = {
        'MstrDoctorID': uniqId,
        'MstrDoctorName': doctorNameController.text,
        'MstrDoctorAddress': addressController.text,
        'UserID': PreferenceUtils.getLoginUserId(),
        'CreatedBy': PreferenceUtils.getLoginUserId(),
        'MDLForProductListing': tempSelectedList,
      };
      print("1***********************");
      print(param);
      print("1***********************");

      final success = await homeController.jsonDataController.value.insertDoctorToJson(param);

      if (success) {
        clearFormAfterSuccess();
        CustomSnackBarHelper.showGetXCustomSnackBar(
          message: "Doctor saved offline successfully! Will sync when online.",
          backgroundColor: Colors.orange,
        );
      }
    } catch (e) {
      log("Error inserting doctor to JSON: $e");
    }
  }

  Future<void> insertCategoryDoctorToJson() async {
    try {
      final homeController = Get.find<HomeViewController>();

      Map<String, dynamic> param = {
        'MstrDoctorID': uniqId,
        'MstrDoctorName': nameCategoryController.text,
        'MstrDoctorAddress': addressCategoryController.text,
        'UserID': PreferenceUtils.getLoginUserId(),
        'CreatedBy': PreferenceUtils.getLoginUserId(),
        'MDLForProductListing': tempSelectedListVisual,
      };
      print("1***********************");
      print(param);
      print("1***********************");

      final success = await homeController.jsonDataController.value.insertDoctorToJson(param);

      if (success) {
        clearFormAfterSuccess();
        CustomSnackBarHelper.showGetXCustomSnackBar(
          message: "Doctor saved offline successfully! Will sync when online.",
          backgroundColor: Colors.orange,
        );
      }
    } catch (e) {
      log("Error inserting doctor to JSON: $e");
    }
  }

  Future<Map<String, dynamic>> _getPendingDeleteStats() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = selectedFolder.value.isNotEmpty
          ? '${directory.path}/${selectedFolder.value}'
          : '${directory.path}/offline_data';

      final deleteFile = File('$folderPath/pending_deletes.json');
      List<Map<String, dynamic>> pendingDeletes = [];

      if (await deleteFile.exists()) {
        final jsonString = await deleteFile.readAsString();
        final jsonData = jsonDecode(jsonString);
        if (jsonData['pending_deletes'] != null) {
          pendingDeletes = List<Map<String, dynamic>>.from(jsonData['pending_deletes']);
        }
      }

      final doctorDeletes = pendingDeletes.where((d) => d['item_type'] == 'doctor');
      final productDeletes = pendingDeletes.where((d) => d['item_type'] == 'product');

      final pendingDoctorDeletes = doctorDeletes.where((d) => d['status'] == 'pending').length;
      final pendingProductDeletes = productDeletes.where((d) => d['status'] == 'pending').length;

      return {
        'doctors': {'pending': pendingDoctorDeletes, 'total': doctorDeletes.length},
        'products': {'pending': pendingProductDeletes, 'total': productDeletes.length},
        'overall': {
          'pending': pendingDoctorDeletes + pendingProductDeletes,
          'total': pendingDeletes.length,
        },
      };
    } catch (e) {
      log("Error reading pending delete stats: $e");
      return {
        'doctors': {'pending': 0, 'total': 0},
        'products': {'pending': 0, 'total': 0},
        'overall': {'pending': 0, 'total': 0},
      };
    }
  }

  Future<void> insertDoctorToJsonOffline(
      String doctorName,
      String doctorAddress,
      List<Product> selectedProducts,
      ) async {
    try {
      final doctorData = {
        'MstrDoctorID': DateTime.now().millisecondsSinceEpoch.toString(),
        'MstrDoctorName': doctorName,
        'MstrDoctorAddress': doctorAddress,
        'User ID': PreferenceUtils.getLoginUserId(),
        'CreatedBy': PreferenceUtils.getLoginUserId(),
        'MDLForProductListing': selectedProducts.map((p) => p.toJson()).toList(),
      };

      final success = await jsonDataController.value.insertDoctorToJson(doctorData);

      if (success) {
        clearFormAfterSuccess();
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: "Failed to save doctor offline: $e",
        backgroundColor: Colors.red,
      );
    }
  }
}
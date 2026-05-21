import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

import '../../../data/providers/dio_client.dart';
import '../../../model/category_response.dart';
import '../../../model/doctor_list_response.dart';
import '../../../model/doctor_product_view_response.dart';
import '../../../model/product_response.dart';
import '../../../model/simple_common_response.dart';
import '../../../utils/constants.dart';
import '../../../utils/network.dart';
import '../../../utils/preference_utils.dart';
import '../../../utils/url.dart';
import '../../../widget/widget/custom_snackbar.dart';

class EditDoctorController extends GetxController {
  String addACAPIErrorMSg = '';

  var doctorList = <Doctor>[].obs;
  var allDoctorList = <Doctor>[].obs;

  var actualProductList = <Product>[].obs;
  var categoryWiseProductList = <Product>[].obs;
  var tempSelectedList = <Product>[].obs;

  var selectedProductIds = <String>[].obs;
  var doctorAssociatedProductIds = <String>[].obs;

  var categoryList = <CategoryP>[].obs;
  var isCategoryLoading = false.obs;
  var isLoading = false.obs;
  var isLoadingUpdate = false.obs;
  var isDisable = false.obs;
  bool isAddAnotherACLoading = false;

  TextEditingController searchController = TextEditingController();
  final TextEditingController doctorNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  var selectedCategoryNameHome = "All".obs;
  var selectedCategoryIDHome = "".obs;

  var selectedCategoryNameProduct = "All".obs;
  var selectedCategoryIDProduct = "".obs;
  List<Map<String, dynamic>> actualProductList1 = [];

  Doctor? currentDoctor;

  @override
  void onInit() {
    super.onInit();
    final doctor = Get.arguments;
    isLoading.value = true;
    if (doctor != null && doctor is Doctor) {
      currentDoctor = doctor;
    }
    initializeData();
  }

  Future<bool> saveOfflineDoctorUpdate(Map<String, dynamic> updateData) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/offline_data';
      final file = File('$folderPath/update_doctor.json');

      if (!await Directory(folderPath).exists()) {
        await Directory(folderPath).create(recursive: true);
      }

      Map<String, dynamic> finalData = {
        "file_info": {
          "type": "doctor_updates",
          "created": DateTime.now().toIso8601String(),
          "last_updated": DateTime.now().toIso8601String(),
        },
        "pending_updates": [],
        "total_pending": 0,
      };

      if (await file.exists()) {
        final content = await file.readAsString();
        if (content.isNotEmpty) {
          final existing = jsonDecode(content);
          finalData = existing;
        }
      }

      // Update file_info timestamp
      finalData["file_info"]["last_updated"] = DateTime.now().toIso8601String();

      // Add additional fields required in the target format
      final now = DateTime.now().toIso8601String();
      final doctorId = updateData["id"] ?? "";

      Map<String, dynamic> newUpdate = {
        "id": doctorId,
        "status": "pending",
        "data": updateData["data"],
        "timestamp": now,
        "sync_attempts": 0,
        "synced_at": null,
      };

      // Check if doctor already has a pending update
      List<dynamic> updates = finalData["pending_updates"];
      int existingIndex = updates.indexWhere((update) => update["id"] == doctorId);

      if (existingIndex != -1) {
        // Update existing entry with new data
        updates[existingIndex] = {
          ...updates[existingIndex],
          "data": updateData["data"],
          "timestamp": now,
          "status": "pending", // Reset status to pending
          "sync_attempts": updates[existingIndex]["sync_attempts"] ?? 0, // Keep existing attempts
        };
      } else {
        // Add new update entry
        updates.add(newUpdate);
      }

      finalData["pending_updates"] = updates;
      finalData["total_pending"] = updates.length;

      // Save to file
      await file.writeAsString(jsonEncode(finalData));

      return true;
    } catch (e) {
      print('Error saving offline doctor update: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> loadOfflineDoctorUpdates() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/offline_data/doctors_updates/update_doctor.json');
      if (await file.exists()) {
        final content = await file.readAsString();
        final jsonData = jsonDecode(content);
        // Convert map values to a list
        return (jsonData as Map<String, dynamic>).values.cast<Map<String, dynamic>>().toList();
      }
      return [];
    } catch (e) {
      print('Error loading offline doctor updates: $e');
      return [];
    }
  }

  Future<void> clearOfflineDoctorUpdates() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/offline_data/doctors_updates/update_doctor.json');
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error clearing offline doctor updates: $e');
    }
  }

  Future<void> syncOfflineDoctorUpdates() async {
    if (await Network.isConnected()) {
      List<Map<String, dynamic>> offlineUpdates = await loadOfflineDoctorUpdates();
      if (offlineUpdates.isNotEmpty) {
        log('Syncing ${offlineUpdates.length} offline doctor updates...');
        bool allSuccess = true;
        List<Map<String, dynamic>> successfullySyncedUpdates = [];

        for (var updateData in offlineUpdates) {
          try {
            // Reconstruct the parameters for the API call
            Map<String, dynamic> param = {
              'MstrDoctorID': updateData['MstrDoctorID'],
              'MstrDoctorName': updateData['MstrDoctorName'],
              'MstrDoctorAddress': updateData['MstrDoctorAddress'],
              'UserID': updateData['UserID'],
              'CreatedBy': updateData['CreatedBy'],
              'MDLForProductListing': updateData['MDLForProductListing'], // Already a list of maps
            };

            var jsonResponse = await DioClient().post(insertDoctorURL, param);
            SimpleCommonResponse response = SimpleCommonResponse.fromJson(jsonResponse);

            if (response.statusCode == 200 && response.status == 'OK') {
              log('Successfully synced update for doctor ID: ${updateData['MstrDoctorID']}');
              successfullySyncedUpdates.add(updateData);
            } else {
              allSuccess = false;
              log(
                'Failed to sync update for doctor ID: ${updateData['MstrDoctorID']}. Error: ${response.message}',
              );
            }
          } catch (e) {
            allSuccess = false;
            log('Exception during sync for doctor ID: ${updateData['MstrDoctorID']}. Error: $e');
          }
        }

        if (allSuccess) {
          await clearOfflineDoctorUpdates();
          log('All offline doctor updates synced successfully and cleared.');
        } else {
          log('Some offline doctor updates failed to sync. They remain in the offline storage.');
        }
      }
    }
  }

  Future<void> initializeData() async {
    try {
      // First try to load categories and products
      await loadCategoriesAndProducts();

      // Then load doctor's associated products if available
      if (currentDoctor != null) {
        await loadDoctorAssociatedProducts(currentDoctor!);
        initializeDoctorData(currentDoctor!);
      }
    } catch (e) {
      log('Error initializing data: $e');
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: 'Error loading data: ${e.toString()}',
        backgroundColor: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCategoriesAndProducts() async {
    try {
      // Check if we have offline data first
      bool hasOfflineData = await _hasOfflineData();

      // if (hasOfflineData) {
      //   log('Loading categories and products from JSON files');
      //   await loadCategoryListFromJson();
      //   await loadProductListFromJson();
      // } else {
      //   log('No offline data found, trying to fetch from API');
      // }
      await loadCategoryListFromJson();
      await loadProductListFromJson();
    } catch (e) {
      log('Error loading categories and products: $e');
      rethrow;
    }
  }

  Future<bool> _hasOfflineData() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/api_data';

      final categoryFile = File('$folderPath/categories.json');
      final productFile = File('$folderPath/products.json');

      return await categoryFile.exists() && await productFile.exists();
    } catch (e) {
      return false;
    }
  }

  Future<void> loadCategoryListFromJson() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/api_data';
      final categoryFilePath = '$folderPath/categories.json';

      final file = File(categoryFilePath);
      if (await file.exists()) {
        final String response = await file.readAsString();
        final data = jsonDecode(response);

        if (data['response'] != null) {
          var categoryResponse = CategoryResponse.fromJson(data['response']);
          categoryList.clear();
          if (categoryResponse.statusCode == 200 && categoryResponse.status == 'OK') {
            final categoryData = categoryResponse.data;
            if (categoryData.isNotEmpty) {
              categoryList.addAll(categoryData);
              log('Loaded ${categoryList.length} categories from JSON');
            }
          }
        }
      } else {
        throw Exception('Categories JSON file not found');
      }
    } catch (e) {
      log('Error loading categories from JSON: $e');
      throw e;
    }
  }

  Future<void> loadProductListFromJson() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/api_data';
      final productFilePath = '$folderPath/products.json';

      final file = File(productFilePath);
      if (await file.exists()) {
        final String response = await file.readAsString();
        final data = jsonDecode(response);

        if (data['response'] != null && data['response']['data'] != null) {
          var products = (data['response']['data'] as List)
              .map((e) => Product.fromJson(e))
              .toList();

          actualProductList.clear();
          categoryWiseProductList.clear();

          actualProductList.addAll(products);
          categoryWiseProductList.addAll(products);

          log('Loaded ${actualProductList.length} products from JSON');
        }
      } else {
        throw Exception('Products JSON file not found');
      }
    } catch (e) {
      log('Error loading products from JSON: $e');
      throw e;
    }
  }

  Future<void> loadDoctorAssociatedProducts(Doctor doctor) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/api_data';
      final doctorsFolderPath = '$folderPath/doctors';
      String cleanDoctorName = doctor.text
          .replaceAll(RegExp(r'[^\w\s-]'), '')
          .replaceAll(RegExp(r'\s+'), '_')
          .trim();

      final filePath = '$doctorsFolderPath/${cleanDoctorName}_${doctor.id}.json';
      final file = File(filePath);

      if (await file.exists()) {
        String jsonString = await file.readAsString();
        final jsonData = json.decode(jsonString);

        DoctorProductViewResponse response = DoctorProductViewResponse.fromJson(jsonData);

        if (response.statusCode == 200 && response.status == 'OK') {
          final data = response.data;

          if (data.isNotEmpty) {
            List<String> associatedProductIds = data
                .map((item) => item.productIds)
                .expand((ids) => ids)
                .toList();
            doctorAssociatedProductIds.assignAll(associatedProductIds);
            log(
              'Loaded ${associatedProductIds.length} associated products for doctor ${doctor.text}',
            );
          }
        }
      } else {
        log('Doctor file not found: $filePath - will load from API if online');
      }
    } catch (e) {
      log('Error loading doctor associated products: $e');
    }
  }

  Future<void> insertDoctorAPICall(
    BuildContext context,
    String mstrDoctorID,
    String mstrDoctorName,
    String mstrDoctorAddress,
    String userId,
    String createdBy,
    String selectedArray,
  ) async {
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'MstrDoctorID': mstrDoctorID,
          'MstrDoctorName': mstrDoctorName,
          'MstrDoctorAddress': mstrDoctorAddress,
          'UserID': userId,
          'CreatedBy': createdBy,
          'MDLForProductListing': jsonDecode(selectedArray),
        };

        log("API Call Parameters:");
        log(param.toString());

        var json = await DioClient().post(insertDoctorURL, param);
        SimpleCommonResponse response = SimpleCommonResponse.fromJson(json);

        if (response.statusCode == 200 && response.status == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(
            message: "Successfully Updated Data !",
            backgroundColor: Colors.green,
          );

          // Navigate back on success
          if (context.mounted) {
            Navigator.pop(context);
          }
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(
            message: response.message,
            backgroundColor: Colors.red,
          );
          print("=======response.message=======");
          print(response.message);
          print("=======response.message=======");
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(
          message: Constants.networkMsg,
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      log("Error updating doctor: $e");
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: 'Error updating doctor: ${e.toString()}',
        backgroundColor: Colors.red,
      );
    }
  }

  void initializeDoctorData(Doctor doctor) {
    doctorNameController.text = doctor.text;
    addressController.text = doctor.doctorAddress;

    // Initialize with "All" category to show all products initially
    selectedCategoryIDProduct.value = "0"; // or whatever your "All" category ID is
    selectedCategoryNameProduct.value = "All";

    // Show ALL products initially, don't filter by doctor's categories
    categoryWiseProductList.value = List.from(actualProductList);

    // Use the products that are actually associated with the doctor
    final selectedProducts = actualProductList
        .where((product) => doctorAssociatedProductIds.contains(product.productId))
        .toList();

    selectedProductIds.assignAll(selectedProducts.map((p) => p.productId));

    tempSelectedList.assignAll(selectedProducts);

    // Update the actual product list to reflect the correct checked state
    for (var product in actualProductList) {
      product.isProductChecked = doctorAssociatedProductIds.contains(product.productId)
          ? "true"
          : "false";
    }

    // Update category wise product list to show correct checked states
    for (var product in categoryWiseProductList) {
      product.isProductChecked = doctorAssociatedProductIds.contains(product.productId)
          ? "true"
          : "false";
    }

    log(
      'Initialized doctor data for ${doctor.text} with ${selectedProducts.length} selected products',
    );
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

  void filterProductListByCategory(String categoryValue, String categoryName) {
    selectedCategoryIDProduct.value = categoryValue;
    selectedCategoryNameProduct.value = categoryName;

    if (categoryName.toLowerCase() == 'all' || categoryValue == '0') {
      categoryWiseProductList.value = List.from(actualProductList);
    } else {
      categoryWiseProductList.value = actualProductList
          .where((product) => product.categoryId == categoryValue)
          .toList();
    }

    for (var product in categoryWiseProductList) {
      product.isProductChecked = doctorAssociatedProductIds.contains(product.productId)
          ? "true"
          : "false";
    }

    update();
  }

  bool isItemSelected(int itemIndex) {
    final item = categoryWiseProductList[itemIndex];
    final productId = item.productId;
    print("categoryWiseProductList::$productId");
    return selectedProductIds.contains(productId);
  }

  void updateDoctor() async {
    if (doctorNameController.text.trim().isEmpty) {
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: 'Please enter doctor name',
        backgroundColor: Colors.red,
      );
      return;
    }

    if (selectedProductIds.isEmpty) {
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: 'Please select at least one product',
        backgroundColor: Colors.red,
      );
      return;
    }

    try {
      isLoadingUpdate.value = true;
      isDisable.value = true;

      List<Map<String, dynamic>> selectedProductsData = tempSelectedList
          .map(
            (product) => {
              'ProductID': product.productId,
              'ProdctName': product.productName,
              'Description': product.description,
              'Image': product.image,
              'CategoreyID': product.categoryId,
              'CategoreyName': product.categoryName,
              'IsProductChecked': product.isProductChecked,
              'MrProductListingID': product.mrProductListingId,
            },
          )
          .toList();
      print("======tempSelectedList=========");
      print(tempSelectedList);
      print("======tempSelectedList=========");
      if (await Network.isConnected()) {
        await insertDoctorAPICall(
          Get.context!,
          currentDoctor?.id ?? '',
          doctorNameController.text.trim(),
          addressController.text.trim(),
          PreferenceUtils.getLoginUserId(),
          PreferenceUtils.getLoginUserId(),
          jsonEncode(selectedProductsData),
        );
      } else {



        Map<String, dynamic> offlineUpdateData = {
          'id': currentDoctor?.id ?? '',
          'data': {
            'MstrDoctorID': currentDoctor?.id ?? '',
            'MstrDoctorName': doctorNameController.text.trim(),
            'MstrDoctorAddress': addressController.text.trim(),
            'UserID': PreferenceUtils.getLoginUserId(),
            'CreatedBy': PreferenceUtils.getLoginUserId(),
            'MDLForProductListing': selectedProductsData,
          },
        };
        bool saved = await saveOfflineDoctorUpdate(offlineUpdateData);
        if (saved) {
          CustomSnackBarHelper.showGetXCustomSnackBar(
            message: 'Doctor update saved offline.',
            backgroundColor: Colors.orange,
          );
          // Navigate back on success
          if (Get.context!.mounted) {
            Navigator.pop(Get.context!);
          }
          // Get.back();
        }
      }
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/api_data';
      final doctorsFolderPath = '$folderPath/doctors';

      String cleanDoctorName = doctorNameController.text.trim()
          .replaceAll(RegExp(r'[^\w\s-]'), '')
          .replaceAll(RegExp(r'\s+'), '_')
          .trim();

      final filePath = '$doctorsFolderPath/${cleanDoctorName}_${currentDoctor?.id ?? ''}.json';
      final file = File(filePath);

      if (await file.exists()) {
        String jsonString = await file.readAsString();
        final jsonData = json.decode(jsonString);

        DoctorProductViewResponse response = DoctorProductViewResponse.fromJson(jsonData);

        if (response.statusCode == 200 && response.status == 'OK') {
          final data = response.data;

          if (data.isNotEmpty) {
            // Prepare updated fields
            List<String> updatedProductIds = selectedProductsData.map((p) => p['ProductID'].toString()).toList();
            List<String> updatedProductNames = selectedProductsData.map((p) => p['ProdctName']?.toString() ?? '').toList();
            List<String> updatedCategoryIds = selectedProductsData.map((p) => p['CategoreyID'].toString()).toList();
            List<String> updatedCategoryNames = selectedProductsData.map((p) => p['CategoreyName']?.toString() ?? '').toList();
            List<String> updatedProductImages = selectedProductsData.map((p) => p['Image']?.toString() ?? '').toList();

            // Update the first (or only) entry in data list
            DoctorProduct doctorEntry = data.first;

            doctorEntry.productIds = updatedProductIds;
            doctorEntry.productNames = updatedProductNames;
            doctorEntry.categoryIds = updatedCategoryIds;
            doctorEntry.categoryNames = updatedCategoryNames;
            doctorEntry.productImages = updatedProductImages;

            // Save the updated data back to the file
            final updatedJsonString = jsonEncode(response.toJson());
            await file.writeAsString(updatedJsonString, flush: true);

            log('Updated doctor file saved at: $filePath');
          } else {
            log('No data found in doctor response.');
          }
        } else {
          log('Invalid doctor response status.');
        }
      } else {
        log('Doctor file not found: $filePath');
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: 'Error updating doctor: ${e.toString()}',
        backgroundColor: Colors.red,
      );
    } finally {
      isLoadingUpdate.value = false;
      isDisable.value = false;
    }
  }

  void setCategoryList(List<Map<String, dynamic>> products) {
    categoryList.assignAll(products as Iterable<CategoryP>);
  }

  void setProductList(List<Map<String, dynamic>> products) {
    actualProductList1.assignAll(products);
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
}

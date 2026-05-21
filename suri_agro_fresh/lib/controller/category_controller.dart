import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suri_agro_fresh/controller/product_controller.dart';
import 'package:suri_agro_fresh/model/category_item_model.dart';
import 'package:suri_agro_fresh/utils/preference_utils.dart';

import '../model/product_item.dart';
import '../services/api_service.dart';

class CategoryController extends GetxController {
  final RxList<CategoryItem> categories = <CategoryItem>[].obs;
  final ProductController productController = Get.put(ProductController());
  final RxList<CategoryItem> filteredCategories = <CategoryItem>[].obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
    ever(categories, (_) => _updateFilteredCategories());
  }

  Future<void> loadCategories() async {
    try {
      isLoading.value = true;
      productController.isLoading.value = true;
      productController.filteredProducts.clear();
      productController.itemTypeId.value = 0;
      error.value = '';

      final data = await ApiService.getCategories({'unitId': PreferenceUtils.getUnitId()});
      if (data.data.isNotEmpty) {
        categories.assignAll((data.data));
        productController.itemTypeId.value = categories.first.id;
        productController.refreshProducts();
        filteredCategories.assignAll(categories);
      } else {}
    } catch (e) {
      error.value = 'Failed to load categories: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void searchCategories(String query) {
    searchQuery.value = query.trim();
    _updateFilteredCategories();
  }

  void _updateFilteredCategories() {
    if (searchQuery.value.isEmpty) {
      filteredCategories.assignAll(categories);
    } else {
      final query = searchQuery.value.toLowerCase();
      filteredCategories.assignAll(categories.where((category) => category.name.toLowerCase().contains(query)).toList());
    }
  }

  // Clear search and reset filtered list
  void clearSearch() {
    searchQuery.value = '';
    filteredCategories.assignAll(categories);
  }

  // Refresh categories
  Future<void> refreshCategories() async {
    await loadCategories();
  }

  // Get category by ID
  CategoryItem? getCategoryById(int id) {
    try {
      return categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get filtered category count
  int get filteredCount => filteredCategories.length;

  // Get total category count
  int get totalCount => categories.length;

  // Check if search is active
  bool get isSearchActive => searchQuery.value.isNotEmpty;
}

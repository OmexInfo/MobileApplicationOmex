import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suri_agro_fresh/model/invoice_response.dart';
import 'package:suri_agro_fresh/services/api_service.dart';
import 'package:suri_agro_fresh/utils/custom_snackbar.dart';
import 'package:suri_agro_fresh/utils/preference_utils.dart';

class OrderController extends GetxController {
  final invoiceList = <InvoiceResponse>[].obs;
  final filteredInvoiceList = <InvoiceResponse>[].obs;

  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMoreProducts = true.obs;

  final error = RxString('');
  final selectedStatus = RxString('billingdate');
  final selectedSortOrder = RxString('desc');
  final searchQuery = RxString('');
  final sortBy = RxString('date');
  final sortAscending = false.obs;

  final selectedMenuItem = RxString('');

  int currentPage = 1;
  int totalPages = 1;

  @override
  void onInit() {
    super.onInit();
    loadOrders(isLoadFirstTime: true);
  }

  Future<void> loadNextPage() async {
    if (isLoadingMore.value || !hasMoreProducts.value) return;
    isLoadingMore.value = true;
    await loadOrders(page: currentPage + 1);
    isLoadingMore.value = false;
  }

  Future<void> loadOrders({int page = 1, bool isLoadFirstTime = false}) async {
    if (isLoadFirstTime) {
      isLoading.value = true;
      error.value = '';
    }

    try {
      Map<String, dynamic> hashData = {
        'unitId': PreferenceUtils.getUnitId(),
        'pageNumber': page,
        'userId': PreferenceUtils.getLoginUserId(),
        'SortColumn': selectedMenuItem.value,
        'SortOrder': selectedSortOrder.value,
        'Search': searchQuery.value,
      };
      log(hashData.toString());
      final data = await ApiService.getOrderInvoiceList(hashData);
      if (data != null) {
        totalPages = data.totalPages;
        currentPage = data.currentPage;
        hasMoreProducts.value = currentPage < totalPages;
        if (page == 1) {
          invoiceList.assignAll(data.data);
        } else {
          invoiceList.addAll(data.data);
        }
        filteredInvoiceList.assignAll(invoiceList);
        // applyFilters();
      }
    } catch (e) {
      error.value = 'Failed to load orders: $e';
      debugPrint('Error loading orders: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteInvoice(InvoiceResponse invoice, String remark) async {
    isLoading.value = true;
    error.value = '';

    try {
      final success = await ApiService.deleteSaleInvoice(invoice.invoiceId, remark);
      if (success != null && success.statusCode == 200) {
        invoiceList.removeWhere((order) => order == invoice);
        filteredInvoiceList.removeWhere((order) => order == invoice);
        error.value = '';
        CustomSnackBarHelper.showGetXCustomSnackBar(message: success.message, backgroundColor: Colors.green);
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: success!.message, backgroundColor: Colors.red);

        error.value = 'Failed to delete invoice: ${invoice.costingInvoicePrefix + invoice.invoiceNo}. Please try again.';
      }
    } catch (e) {
      error.value = 'Error deleting invoice: $e';
      debugPrint('Error deleting invoice: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void searchOrders(String query) {
    searchQuery.value = query;
    // if (query.isNotEmpty && query.length >= 3) {
    //   loadOrders(page: 1, isLoadFirstTime: true);
    // }
    loadOrders(page: 1, isLoadFirstTime: true);
    // applyFilters();
  }

  void filterByStatus(String? status) {
    selectedStatus.value = status ?? '';
    applyFilters();
  }

  void sortOrders(String sortBy) {
    isLoading.value = true;
    // if (this.sortBy.value == sortBy) {
    //   selectedSortOrder.value = "asc";
    // } else {
    //   this.sortBy.value = sortBy;
    //   selectedSortOrder.value = "desc";
    // }
    selectedSortOrder.value = selectedSortOrder.value == "asc" ? "desc" : "asc";
    loadOrders(isLoadFirstTime: true, page: 1);
    // applyFilters();
  }

  void applyFilters() {
    final query = searchQuery.value.trim().toLowerCase();

    filteredInvoiceList.assignAll(
      invoiceList.where((order) {
        final invoiceNo = '${order.costingInvoicePrefix}${order.invoiceNo}'.toLowerCase();
        final billedTo = order.billedTo.toLowerCase();
        final invoiceIdStr = order.invoiceId.toString();
        final invDate = order.invoiceDate.toString();
        final billedToName = order.billedToName.toLowerCase();

        bool matchesSearch =
            query.isEmpty ||
            invoiceNo.contains(query) ||
            billedTo.contains(query) ||
            invoiceIdStr.contains(query) ||
            invDate.contains(query) ||
            billedToName.contains(query);

        bool matchesStatus = selectedStatus.value.isEmpty || getOrderStatusText(order.status) == selectedStatus.value;

        return matchesSearch && matchesStatus;
      }).toList(),
    );
    _sortOrders();
  }

  void _sortOrders() {
    filteredInvoiceList.sort((a, b) {
      int comparison = 0;
      switch (sortBy.value) {
        case 'date':
          comparison = a.invoiceDate.compareTo(b.invoiceDate);
          break;
        case 'amount':
          comparison = a.amount.compareTo(b.amount);
          break;
        case 'status':
          comparison = getOrderStatusText(a.status).compareTo(getOrderStatusText(b.status));
          break;
        case 'name':
          comparison = a.billedToName.compareTo(b.billedToName);
          break;
      }
      return sortAscending.value ? comparison : -comparison;
    });
  }

  void clearFilters() {
    selectedStatus.value = '';
    searchQuery.value = '';
    sortBy.value = 'date';
    sortAscending.value = false;
    selectedMenuItem.value = "";
    loadOrders(page: 1, isLoadFirstTime: true);
    // applyFilters();
  }

  Future<void> refreshOrders() async {
    currentPage = 1;
    hasMoreProducts.value = true;
    await loadOrders(isLoadFirstTime: true);
  }

  String getFormattedPrice(double price) => '₹${price.toStringAsFixed(2)}';

  String getOrderStatusText(bool status) => status ? 'Approved' : 'Unapproved';

  Color getOrderStatusColor(bool status) => status ? Colors.green : Colors.red;
}

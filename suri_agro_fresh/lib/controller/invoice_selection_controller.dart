import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suri_agro_fresh/model/existing_invoice.dart';
import 'package:suri_agro_fresh/services/api_service.dart';
import 'package:suri_agro_fresh/utils/preference_utils.dart';

class InvoiceSelectionController extends GetxController {
  final _invoices = <ExistingInvoice>[].obs;
  final _isLoading = false.obs;
  final RxnString _error = RxnString(null);

  final _currentPage = 1.obs;
  final _totalPages = 1.obs;
  final _hasMoreInvoices = true.obs;
  final _isLoadingMore = false.obs;

  List<ExistingInvoice> get invoices => _invoices.toList();

  bool get isLoading => _isLoading.value;

  String? get error => _error.value;

  bool get hasMoreInvoices => _hasMoreInvoices.value;

  bool get isLoadingMore => _isLoadingMore.value;

  @override
  void onInit() {
    super.onInit();
    fetchInvoices(isInitialLoad: true);
  }

  @override
  void onClose() {
    _invoices.clear();
    super.onClose();
  }

  Future<void> fetchInvoices({bool isInitialLoad = false, int page = 1}) async {
    if (isLoading || isLoadingMore) return;

    if (isInitialLoad) {
      _isLoading.value = true;
      _error.value = null;
      _invoices.clear();
      _currentPage.value = 1;
      _hasMoreInvoices.value = true;
    } else if (page > _currentPage.value) {
      _isLoadingMore.value = true;
    } else {
      _isLoading.value = true;
      _error.value = null;
      _invoices.clear();
      _currentPage.value = 1;
      _hasMoreInvoices.value = true;
    }

    try {
      final String userId = PreferenceUtils.getLoginUserId();
      final String unitId = PreferenceUtils.getUnitId();

      if (userId.isEmpty || unitId.isEmpty) {
        _error.value = "User ID or Unit ID not found. Please log in again.";
        return;
      }

      Map<String, dynamic> requestData = {'userId': userId, 'unitId': unitId, 'pageNumber': page};
      final data = await ApiService.getSaleInvoiceNo(requestData);

      _totalPages.value = data.totalPages;
      _currentPage.value = data.currentPage;
      _hasMoreInvoices.value = _currentPage.value < _totalPages.value;

      if (page == 1) {
        _invoices.assignAll(data.data);
      } else {
        _invoices.addAll(data.data);
      }
    } catch (e) {
      _error.value = "Failed to fetch invoices: $e";
      debugPrint("Error fetching invoices in InvoiceSelectionController: $e");
    } finally {
      _isLoading.value = false;
      _isLoadingMore.value = false;
    }
  }

  Future<void> loadNextPage() async {
    if (!isLoadingMore && hasMoreInvoices) {
      await fetchInvoices(page: _currentPage.value + 1);
    }
  }

  Future<void> refreshInvoices() async {
    await fetchInvoices(isInitialLoad: true, page: 1);
  }

  String getFormattedPrice(double price) {
    return '₹${price.toStringAsFixed(2)}';
  }
}

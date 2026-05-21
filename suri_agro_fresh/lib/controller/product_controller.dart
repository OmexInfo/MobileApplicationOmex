import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suri_agro_fresh/controller/sales_invoice_controller.dart';
import 'package:suri_agro_fresh/model/existing_invoice.dart';
import 'package:suri_agro_fresh/model/invoice_response.dart';
import 'package:suri_agro_fresh/model/product_item.dart';
import 'package:suri_agro_fresh/utils/custom_snackbar.dart';
import 'package:suri_agro_fresh/utils/preference_utils.dart';

import '../helper/cart_database.dart';
import '../model/cart_item_model.dart';
import '../model/party_response_model.dart';
import '../model/product_response.dart';
import '../services/api_service.dart';

class ProductController extends GetxController {
  final products = <ProductItem>[].obs;
  final existingInvoices = <ExistingInvoice>[].obs;
  final filteredProducts = <ProductItem>[].obs;
  final invoiceList = <InvoiceResponse>[].obs;
  final TextEditingController searchController = TextEditingController();
  final quantities = <String, int>{}.obs;
  final prices = <String, double>{}.obs;
  final count = <String, String>{}.obs;
  final controllers = <String, TextEditingController>{}.obs;

  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMoreProducts = true.obs;
  final itemTypeId = 0.obs;

  final error = RxString('');
  final toast = RxString('');
  final searchQuery = RxString('');
  final selectedCount = RxString('');
  final sortBy = RxString('name');
  final sortAscending = true.obs;
  final selectedStock = RxInt(0);
  RxList<CartItem> cartList = <CartItem>[].obs;

  int currentPage = 1;
  int totalPages = 1;

  int getQuantity(String productId) => quantities[productId] ?? 0;

  String getCount(String productId) => count[productId] ?? '';

  double getPrice(String productId) => prices[productId] ?? 0.0;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // loadProducts(isLoadFirstTime: true);
    });
  }

  // Example in your controller's method (e.g., onInit() or a loadCart() function)
  Future<void> loadCart() async {
    List<CartItem> fetchedItems = await CartDatabase.instance.getCartItems();
    cartList.assignAll(fetchedItems); // This updates the RxList correctly
    // No need for extra .refresh()—GetX handles reactivity
  }

  @override
  void onClose() {
    controllers.forEach((key, controller) => controller.dispose());
    controllers.clear();
    super.onClose();
  }

  void setUom(String productId, String uom) {
    count[productId] = uom;
  }

  void setPrice(String productId, double value) {
    prices[productId] = value;
  }

  void decreaseQuantity(String productId) {
    if (getQuantity(productId) > 1) {
      quantities[productId] = getQuantity(productId) - 1;
      updateTextController(productId);
    }
  }

  void increaseQuantity(String productId) {
    quantities[productId] = getQuantity(productId) + 1;
    updateTextController(productId);
  }

  void updateTextController(String productId) {
    final controller = controllers[productId];
    if (controller != null) {
      controller.text = getQuantity(productId).toString();
    }
  }

  TextEditingController getQuantityController(String productId) {
    if (!controllers.containsKey(productId)) {
      final quantity = getQuantity(productId);
      controllers[productId] = TextEditingController(text: quantity.toString());
    }
    return controllers[productId]!;
  }

  void setQuantity(String productId, int value) {
    quantities[productId] = value.clamp(0, 9999);
  }

    Future<void> addToCart(String itemId, String itemName, int itemQty, double salesPrice, String count, ProductItem product,Party? billTo) async {
      if (itemQty <= 0) {
        error.value = "Quantity must be greater than 0";
        return;
      }

      final cartItem = CartItem(
        itemId: itemId,
        cartEntryId: UniqueKey().toString(),
        billToID: billTo?.partyId.toString(),
        billToName: billTo?.partyName.toString(),
        name: itemName,
        totalQty: itemQty,
        salesPrice: salesPrice,
        count: count,
        description: product.description,
        originName: product.originName,
        originId: product.originId.toString(),
        guidePrice: product.guidePrice,
        stockType: product.stockType,
        uom: product.uom,
        brandName: product.brandName,
        brandId: product.brandId,
        condition: product.condition,
        conditionId: product.conditionId,
        tax: product.tax,
        image: product.image,
      );

      try {
        await CartDatabase.instance.insertCartItem(cartItem);
        Get.back();
        CustomSnackBarHelper.showGetXCustomSnackBar(message: "$itemName $itemQty Quantity added to the cart", backgroundColor: Colors.green);
      } catch (e) {
        error.value = "Failed to add to cart: ${e.toString()}";
      }
    }

  Future<void> fetchExistingInvoices(String partyId) async {
    if (isLoading.value) return;
    isLoading.value = true;

    try {
      final String userId = PreferenceUtils.getLoginUserId();
      final String unitId = PreferenceUtils.getUnitId();

      if (userId.isEmpty || unitId.isEmpty) {
        error.value = "User ID or Unit ID not found. Please log in again.";
        return;
      }

      Map<String, dynamic> requestData = {'userId': userId, 'unitId': unitId, 'PartyId': partyId};
      final data = await ApiService.getSaleInvoiceNo(requestData);
      existingInvoices.assignAll(data.data);
    } catch (e) {
      error.value = "Failed to fetch invoices: $e";
      debugPrint("Error fetching invoices in InvoiceSelectionController: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadProducts({int page = 1, bool isLoadFirstTime = false, String search = ''}) async {
    try {
      if (isLoadFirstTime) {
        isLoading.value = true; // Only set if it's the first time
      }
      error.value = '';
      final data = await ApiService.getProducts(itemTypeId.value, page: page, search: search);
      if (data != null) {
        var productData = ProductResponse.fromJson(data);

        totalPages = productData.totalPages;
        currentPage = productData.currentPage;
        hasMoreProducts.value = currentPage < totalPages;

        if (page == 1) {
          products.assignAll(productData.data); // Replace for page 1
        } else {
          products.addAll(productData.data); // Append for pagination
        }
        filteredProducts.assignAll(products); // Apply filters and sort if needed
        applyFiltersAndSort(); // Uncommented to ensure consistency
      }
    } catch (e) {
      error.value = 'Failed to load products: ${e.toString()}';
      isLoading.value = false;
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false; // Reset if needed
    }
  }

  Future<void> loadNextPage() async {
    if (isLoadingMore.value || !hasMoreProducts.value) return;
    isLoadingMore.value = true;
    await loadProducts(page: currentPage + 1);
  }

  Future<void> refreshProducts() async {
    currentPage = 1;
    // searchController.clear();
    hasMoreProducts.value = true;
    await loadProducts(isLoadFirstTime: true, search: '');
  }

  /*void searchProducts(String query) {
    searchQuery.value = query.toLowerCase();
    applyFiltersAndSort();
  }*/
  Future<void> searchProducts(String query) async {
    searchQuery.value = query.trim().toLowerCase(); // Update the search query
    currentPage = 1; // Reset to first page for search
    filteredProducts.clear(); // Clear previous results
    hasMoreProducts.value = true; // Reset for new search
    isLoading.value = true; // Show loading for search
    error.value = ''; // Clear any previous errors

    await loadProducts(page: 1, search: query, isLoadFirstTime: true); // Call loadProducts with search
  }

  void sortProducts(String sortBy, {bool? ascending}) {
    this.sortBy.value = sortBy;
    if (ascending != null) {
      sortAscending.value = ascending;
    } else {
      if (this.sortBy.value == sortBy) {
        sortAscending.value = !sortAscending.value;
      } else {
        sortAscending.value = true;
      }
    }
    applyFiltersAndSort();
  }

  void clearFilters() {
    searchQuery.value = '';
    applyFiltersAndSort();
  }

  void applyFiltersAndSort() {
    filteredProducts.assignAll(
      products.where((product) {
        bool matchesSearch =
            searchQuery.value.trim().isEmpty ||
            product.itemName.contains(searchQuery.value.trim()) ||
            (product.originName.contains(searchQuery.value.trim()) ||
                product.itemName.toLowerCase().contains(searchQuery.value.trim()) ||
                (product.originName.toLowerCase().contains(searchQuery.value.trim())) ||
                product.itemName.toUpperCase().contains(searchQuery.value.trim()) ||
                (product.originName.toUpperCase().contains(searchQuery.value.trim())));

        return matchesSearch;
      }).toList(),
    );

    filteredProducts.sort((a, b) {
      int comparison = 0;

      switch (sortBy.value) {
        case 'name':
          comparison = a.itemName.compareTo(b.itemName);
          break;
        case 'stock':
          comparison = (int.parse(a.totalQty)).compareTo(int.parse(b.totalQty));
          break;
        default:
          comparison = a.itemName.compareTo(b.itemName);
      }

      return sortAscending.value ? comparison : -comparison;
    });
  }

  String getFormattedPrice(double price) => '₹${price.toStringAsFixed(2)}';

  String getStockStatus(String stock) {
    if (stock == 'high') return 'In Stock';
    if (stock == 'low') return 'Low Stock';
    return 'Low Stock';
  }

  Color getStockStatusColor(String stock) {
    if (stock == 'low') return const Color(0xFFD32F2F);
    if (stock == 'high') return const Color(0xFF388E3C);
    return const Color(0xFFFF9800);
  }

  Future<void> getItemDetails({bool isLoadFirstTime = false, required int costingInvoiceId}) async {
    if (isLoadFirstTime) {
      isLoading.value = true;
      toast.value = '';
    }

    try {
      Map<String, dynamic> hashData = {
        'unitId': PreferenceUtils.getUnitId(),
        'pageNumber': 1,
        'userId': PreferenceUtils.getLoginUserId(),
        'costingInvoiceId': costingInvoiceId,
      };
      final data = await ApiService.getOrderInvoiceList(hashData);

      if (data != null) {
        invoiceList.assignAll(data.data);
      }
    } catch (e) {
      toast.value = 'Failed to load orders: $e';
      debugPrint('Error loading orders: $e');
    }
  }

  Future<void> getAndUpdateItemDetails(BuildContext context, Map<String, dynamic> updateRequest, int costingInvoiceId) async {
    await getItemDetails(costingInvoiceId: costingInvoiceId);
    try {
      var invoice = invoiceList.first;
      var data = {
        "costingInvoiceId": invoice.invoiceId.toInt(),
        "unitCode": PreferenceUtils.getUnitCode(),
        "userId": PreferenceUtils.getLoginUserId(),
        "orderDate": invoice.invoiceDate,
        "deliveryDate": invoice.invoiceDate,
        "deliveryToId": invoice.deliveryToId,
        "billingToId": invoice.billingToId,
        "billingToType": invoice.billingToType.trim(),
        "salePointId": invoice.salePointId,
        "salesManId": invoice.saleManId,
        "gatepassId": invoice.vehicleId,
        "remarks": invoice.remarks,
        'updateSundryExpenses': invoice.invoiceSundryExpenses,
      };

      updateRequest.addAll(data);
      final success = await ApiService.updateOrderDetails(updateRequest);
      if (success != null && success.statusCode == 200) {
        toast.value = '';
        CustomSnackBarHelper.showGetXCustomSnackBar(message: success.message, backgroundColor: Colors.green);
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: success!.message, backgroundColor: Colors.red);
        toast.value = 'Failed to update invoice: ${invoice.invoiceId}  Please try again.';
      }
    } catch (e) {
      debugPrint('getAndUpdateItemDetailItemDetails: $e');
    } finally {
      isLoading.value = false;
    }
  }
}

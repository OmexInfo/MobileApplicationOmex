import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:suri_agro_fresh/model/party_response_model.dart';
import 'package:suri_agro_fresh/model/sale_man_response.dart';
import 'package:suri_agro_fresh/model/sale_point_response.dart';
import 'package:suri_agro_fresh/model/sundry_expenses_model.dart';
import 'package:suri_agro_fresh/model/sundry_response.dart';
import 'package:suri_agro_fresh/model/vehicle_response.dart';
import 'package:suri_agro_fresh/utils/preference_utils.dart';
import 'package:suri_agro_fresh/utils/utils.dart';

import '../helper/cart_database.dart';
import '../model/TaxResponse.dart';
import '../model/cart_item_model.dart';
import '../model/sales_invoice_model.dart';
import '../model/tds_response.dart';
import '../services/api_service.dart';
import '../utils/custom_snackbar.dart';

class SalesInvoiceController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final sundryFormKey = GlobalKey<FormState>();

  final billingDateController = TextEditingController();
  final remarksController = TextEditingController();
  final priceControllers = <String, TextEditingController>{};
  final qtyControllers = <String, TextEditingController>{};
  RxBool billToAutoSelected = false.obs;

  var selectedBillToParty = Rxn<Party>();
  var selectedDeliveredToParty = Rxn<Party>();
  var isLoading = false.obs;
  var isSaving = false.obs;
  var _initialized = false;

  // Store all cart items from database
  var allCartItems = <CartItem>[].obs;

  // Display filtered cart items based on selected party
  var cartItems = <CartItem>[].obs;
  var billToList = <Party>[].obs;
  var selectedBillToList = <Party>[].obs;
  var deliveredToList = <Party>[].obs;
  var salesPointList = <SalePoint>[].obs;

  var selectedSalesPointId = Rxn<String>();
  var salesManList = <SalesMan>[].obs;
  var selectedSalesManId = Rxn<String>();
  var vehicleList = <Vehicle>[].obs;
  var selectedVehicleId = Rxn<String>();
  var sundryList = <SundryItem>[].obs;
  var selectedSundryItem = Rxn<SundryItem>();
  var taxList = <TaxItem>[].obs;
  var selectedTax = Rxn<TaxItem>();
  var tdsList = <TdsItem>[].obs;
  var selectedTds = Rxn<TdsItem>();

  final amountController = TextEditingController();
  final taxController = TextEditingController();
  final expenseLedgerController = TextEditingController();
  final hsnSacCodeController = TextEditingController();
  double roundOffValue = 0.0;
  var grandAmount = 0.0;

  RxBool isTaxableProduct = false.obs;
  RxList<SundryExpensesModel> sundryExpensesList = <SundryExpensesModel>[].obs;
  RxBool isEditSundry = false.obs;

  RxnInt editingSundryIndex = RxnInt();

  double lineTotalWithTax(CartItem item) {
    final subtotal = item.salesPrice * item.totalQty;
    final taxPct = parseTaxPercent(item.tax);
    final total = subtotal * (1 + (taxPct / 100.0)) - (item.discount * (taxPct / 100));
    return double.parse(total.toStringAsFixed(2)) - item.discount;
  }

  double lineTotal(CartItem item) {
    final subtotal = item.salesPrice * item.totalQty;
    return double.parse(subtotal.toStringAsFixed(2));
  }

  double parseTaxPercent(String tax) {
    if (tax is num) return double.parse(tax);
    final s = tax.toString().trim();
    if (s.isEmpty) return 0.0;
    final cleaned = s.replaceAll('%', '').trim();
    return double.tryParse(cleaned) ?? 0.0;
  }

  Future<void> addPartyToBillToList() async {
    selectedBillToList.clear();
    // final addedPartyIds = <String>{};
    final addedPartyNames = <String>{};

    for (final item in allCartItems) {
      final cartParty = item.billToID;
      final cartPartyName = item.billToName;

      // if (cartParty != null) {
      //   final partyId = cartParty.toString();
      //   final partyName = cartPartyName.toString();
      //   if (addedPartyNames.add(partyName)) {
      //     final foundParty = billToList.firstWhereOrNull((party) => party.partyName == partyName);
      //     if (foundParty != null) {
      //       selectedBillToList.add(foundParty);
      //     }
      //   }
      // }
      if (cartParty != null) {
        final partyId = cartParty.toString();
        final partyName = cartPartyName.toString();
        final partyKey = '$partyId-$partyName'; // Create unique key

        if (addedPartyNames.add(partyKey)) {
          final foundParty = billToList.firstWhereOrNull(
                  (party) => party.partyId == partyId && party.partyName == partyName
          );
          if (foundParty != null) {
            selectedBillToList.add(foundParty);
          }
        }
      }
    }
  }

  // Filter cart items based on selected party
  // void _filterCartItemsByParty(Party? party) {
  //   if (party == null) {
  //     cartItems.clear();
  //     return;
  //   }
  //
  //   final partyId = party.partyId;
  //   cartItems.assignAll(allCartItems.where((item) => item.billToID == partyId).toList());
  //
  //   _initControllersForItems(cartItems);
  //   // ✅ Update taxable status
  //   updateIsTaxableProduct();
  // }
  void _filterCartItemsByParty(Party? party) {
    if (party == null) {
      cartItems.clear();
      return;
    }

    final partyId = party.partyId;
    final partyName = party.partyName;

    cartItems.assignAll(
        allCartItems.where((item) =>
        item.billToID == partyId && item.billToName == partyName
        ).toList()
    );

    _initControllersForItems(cartItems);
    // ✅ Update taxable status
    updateIsTaxableProduct();
  }


  void updateIsTaxableProduct() {
    if (cartItems.isEmpty) {
      isTaxableProduct.value = false;
      return;
    }

    // Check if the first item is taxable - since all items have same tax status
    final taxPct = parseTaxPercent(cartItems.first.tax);
    isTaxableProduct.value = taxPct > 0;

    // Optional: Add validation to ensure all items have same tax status
    _validateUniformTaxStatus();
  }

  // Optional: Validation method to ensure data consistency
  void _validateUniformTaxStatus() {
    if (cartItems.isEmpty) return;

    final firstItemTaxable = parseTaxPercent(cartItems.first.tax) > 0;

    for (var item in cartItems) {
      final itemTaxable = parseTaxPercent(item.tax) > 0;
      if (itemTaxable != firstItemTaxable) {
        debugPrint('⚠️ WARNING: Mixed tax status detected in cart!');
        debugPrint('Item: ${item.name} - Tax: ${item.tax}');
        // You could throw an error or handle this case
      }
    }
  }

  void setSelectedBillToParty(Party? party) {
    if (party == null) return;

    print(party.toJson());
    selectedBillToParty.value = party;
    selectedDeliveredToParty.value = null;
    deliveredToList.clear();

    // Clear sundry expenses when party changes
    clearSundryExpenses();

    // Filter cart items based on selected party
    _filterCartItemsByParty(party);

    // Reset discounts on all cart items
    for (var item in cartItems) {
      item.discount = 0.0;
    }
    cartItems.refresh();

    // ✅ Update taxable status
    updateIsTaxableProduct();

    loadDeliveredToList(int.parse(party.partyId), party.partyType);
  }

  void clearSundryExpenses() {
    sundryExpensesList.clear();
    _cancelSundry();
  }

  Future<void> _cancelSundry() async {
    selectedSundryItem.value = null;
    sundryFormKey.currentState?.reset();
    amountController.clear();
    selectedTax.value = null;
    expenseLedgerController.clear();
    hsnSacCodeController.clear();
    selectedTds.value = null;
    isEditSundry(false);
    editingSundryIndex.value = null;
  }

  void setSelectedSundry(SundryItem? sundryItem) {
    print(sundryItem!.toJson());
    amountController.text = "";
    selectedSundryItem.value = sundryItem;
    expenseLedgerController.text = sundryItem.expenseAccountName;

    if (selectedSundryItem.value?.sundryRateType == "PR" && selectedSundryItem.value?.calculatedOn == "GTO") {
      double finalAmount =
          (cartItems.fold<double>(0.0, (sum, item) => sum + lineTotal(item)) +
          sundryExpensesList.fold<double>(0.0, (sum, element) {
            if (element.sundryType?.sundryType == "SUB") {
              return sum;
            } else {
              final amount = double.tryParse(element.amount ?? "0.0") ?? 0.0;
              // final tax = double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0;
              // final totalWithTax = amount + (amount * tax / 100);
              // return sum + totalWithTax;
              return sum + amount;
            }
          }));
      var amount = (sundryItem.rate * finalAmount / 100);
      amountController.text = amount.toStringAsFixed(2);
    } else if (selectedSundryItem.value?.sundryRateType == "PR" && selectedSundryItem.value?.calculatedOn == "SUB") {
      double finalAmount = cartItems.fold<double>(0.0, (sum, item) => sum + lineTotal(item));
      var amount = (sundryItem.rate * finalAmount / 100);
      amountController.text = amount.toStringAsFixed(2);
    } else if (selectedSundryItem.value?.sundryRateType == "FX") {
      var amount = (sundryItem.rate);
      amountController.text = amount.toStringAsFixed(2);
    }
  }

  void setSelectedTax(TaxItem? taxItem) {
    print(taxItem!.toJson());
    selectedTax.value = taxItem;
    taxController.text = "${taxItem.tax}";
  }

  void setSelectedTds(TdsItem? tdsItem) {
    print(tdsItem!.toJson());
    selectedTds.value = tdsItem;
  }

  Future<void> initialize2() async {
    if (_initialized) return;
    _initialized = true;
    await _loadDataAndSetState();
  }

  Future<void> _loadDataAndSetState() async {
    try {
      isLoading.value = true;
      billingDateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
      await loadInitialDataConcurrently();
      await addPartyToBillToList();
      setSelectedBillToParty(selectedBillToList.first);
      isLoading.value = false;

      await loadSalesManList();
      await loadVehicleList();
      await loadSundryList();
      await loadTaxList();
      await loadTdsList();
    } catch (e, stackTrace) {
      debugPrint('Error initializing controller: $e');
      debugPrint(stackTrace.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadInitialDataConcurrently() async {
    try {
      allCartItems.assignAll(await CartDatabase.instance.getCartItems());
      _initControllersForItems(allCartItems);

      await ApiService.getBillToList({'unitId': PreferenceUtils.getUnitId()}).then((onValue) async {
        billToList.assignAll(onValue);
        await ApiService.getSalesPointList({'unitId': PreferenceUtils.getUnitId()}).then((onValue) {
          if (onValue.length == 1) {
            selectedSalesPointId.value = onValue.first.salePointId.toString();
          }
          salesPointList.assignAll(onValue);
        });
      });
      // ✅ Update taxable status after loading all items
      if (allCartItems.isNotEmpty) {
        final taxPct = parseTaxPercent(allCartItems.first.tax);
        isTaxableProduct.value = taxPct > 0;
      }
    } catch (e) {
      printInfo("error in load InitialData", e);
    }
  }

  void _initControllersForItems(List<CartItem> items) {
    for (final item in items) {
      qtyControllers[item.cartEntryId.toString()] ??= TextEditingController(text: item.totalQty.toString());
      priceControllers[item.cartEntryId.toString()] ??= TextEditingController(text: item.salesPrice.toStringAsFixed(2));
    }
  }

  Future<void> loadDeliveredToList(int partyId, String partyType) async {
    try {
      Map<String, dynamic> hashData = {'unitId': PreferenceUtils.getUnitId(), 'isOrderHistoryApi': false, 'partyId': partyId, 'partyType': partyType};
      var list = await ApiService.getDeliveredToList(hashData);
      deliveredToList.assignAll(list);
    } catch (e) {
      debugPrint('Error loading delivered to list: $e');
      deliveredToList.clear();
    }
  }

  Future<void> loadSalesManList() async {
    try {
      Map<String, dynamic> hashData = {'unitId': PreferenceUtils.getUnitId()};
      var list = await ApiService.getSalesManList(hashData);
      salesManList.addAll(list);
    } catch (e) {
      debugPrint('Error loading sales man $e');
    }
  }

  Future<void> loadVehicleList() async {
    try {
      Map<String, dynamic> hashData = {'unitId': PreferenceUtils.getUnitId()};
      var list = await ApiService.getVehicleList(hashData);
      vehicleList.addAll(list);
    } catch (e) {
      debugPrint('Error loading sales man $e');
    }
  }

  Future<void> loadSundryList() async {
    try {
      var list = await ApiService.getSundryList();
      sundryList.addAll(list);
    } catch (e) {
      debugPrint('Error loading sales man $e');
    }
  }

  Future<void> loadTaxList() async {
    try {
      var list = await ApiService.getTaxList();
      taxList.addAll(list);
    } catch (e) {
      debugPrint('Error loading sales man $e');
    }
  }

  Future<void> loadTdsList() async {
    try {
      var list = await ApiService.getTdsList();
      tdsList.addAll(list);
    } catch (e) {
      debugPrint('Error loading sales man $e');
    }
  }

  Future<void> updateCartItemQuantity(CartItem item, int newQuantity) async {
    if (newQuantity < 0) {
      await removeCartItem(item);
      return;
    }

    // Update in filtered list
    final index = cartItems.indexWhere((element) => element.cartEntryId == item.cartEntryId);
    if (index != -1) {
      try {
        final updatedItem = item.copyWith(totalQty: newQuantity);
        await CartDatabase.instance.updateCartItem(updatedItem);
        cartItems[index] = updatedItem;

        // Update in all items list as well
        final allIndex = allCartItems.indexWhere((element) => element.cartEntryId == item.cartEntryId);
        if (allIndex != -1) {
          allCartItems[allIndex] = updatedItem;
        }

        qtyControllers[item.cartEntryId]?.text = newQuantity.toString();
        cartItems.refresh();
      } catch (e) {
        printError("Error in updateCartItem", e);
      }
    }
  }

  Future<void> updateCartItemPrice(CartItem item, double newPrice) async {
    if (newPrice < 0) return;

    final index = cartItems.indexWhere((element) => element.cartEntryId == item.cartEntryId);
    if (index != -1) {
      final updatedItem = item.copyWith(salesPrice: newPrice);
      await CartDatabase.instance.updateCartItem(updatedItem);
      cartItems[index] = updatedItem;

      // Update in all items list as well
      final allIndex = allCartItems.indexWhere((element) => element.cartEntryId == item.cartEntryId);
      if (allIndex != -1) {
        allCartItems[allIndex] = updatedItem;
      }

      priceControllers[item.cartEntryId]?.text = newPrice.toStringAsFixed(2);
      cartItems.refresh();
    }
  }

  Future<void> removeCartItem(CartItem item) async {
    await CartDatabase.instance.deleteCartItem(item);
    cartItems.removeWhere((element) => element.id == item.id && element.cartEntryId == item.cartEntryId && element.count == item.count);
    allCartItems.removeWhere((element) => element.id == item.id && element.cartEntryId == item.cartEntryId && element.count == item.count);
    qtyControllers.remove(item.cartEntryId.toString())?.dispose();
    priceControllers.remove(item.cartEntryId.toString())?.dispose();
    await addPartyToBillToList();

    // ✅ Update taxable status after removal
    updateIsTaxableProduct();
  }

  Future<void> saveSalesInvoice(String billToId, String delDate, String delToId, String orderDate, String remarks, String finalAmount) async {
    if (!formKey.currentState!.validate()) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please fill all required fields...', backgroundColor: Colors.red);
    }

    if (cartItems.isEmpty) {
      debugPrint('Cart is empty. Cannot save invoice.');
    }

    isSaving.value = true;
    var orderListNew = <OrderItem>[];
    var sundryExpensesListNew = <SundryExpense>[];

    for (var item in cartItems) {
      OrderItem newItem = OrderItem(
        itemId: int.parse(item.itemId),
        itemName: item.name,
        originName: item.originName,
        originId: item.originId,
        count: item.count,
        uom: item.uom,
        totalQty: item.totalQty.toInt().toString(),
        salesPrice: item.salesPrice.toString(),
        guidePrice: item.guidePrice,
        brandName: item.brandName,
        brandId: item.brandId,
        condition: item.condition,
        conditionId: item.conditionId,
        tax: item.tax,
        discount: 0.0,
      );
      orderListNew.add(newItem);
    }

    for (var item in sundryExpensesList) {
      SundryExpense newItem = SundryExpense(
        costingInvoiceExpensesId: item.costingInvoiceExpensesId ?? 0,
        accountTypeId: item.sundryType!.accountTypeId,
        accountType: item.sundryType!.accountType,
        amount: double.parse(item.amount.toString()),
        tax: item.tax?.tax ?? "NA",
        totalAmount: double.parse(
          (((double.tryParse(item.amount.toString()) ?? 0.0) * (double.tryParse(item.tax?.tax ?? "0.0") ?? 0.0) / 100) +
                  (double.tryParse(item.amount.toString()) ?? 0.0))
              .toStringAsFixed(2),
        ),
        sundryType: item.sundryType!.sundryType,
        sundryRateType: item.sundryType!.sundryRateType,
        rate: item.sundryType!.rate,
        calculatedOn: item.sundryType!.calculatedOn,
        ledgerMapping: item.sundryType!.ledgerMapping,
        tdsApplicable: item.sundryType!.tdsApplicable,
        tdsMasterId: item.tds?.tdsMasterId ?? 0,
        individualPer: item.tds?.individualPer ?? 0.0,
        hsnCode: item.hsn_sac.toString(),
      );
      sundryExpensesListNew.add(newItem);
    }

    try {
      isLoading.value = true;
      final invoice = SalesInvoiceRequest(
        unitCode: PreferenceUtils.getUnitCode().toLowerCase(),
        userId: PreferenceUtils.getLoginUserId(),
        orderDate: orderDate,
        deliveryDate: delDate,
        deliveryToId: delToId,
        billingToId: billToId,
        billingToType: selectedBillToParty.value!.partyType.toString(),
        salePointId: selectedSalesPointId.value.toString(),
        salesManId: selectedSalesManId.value.toString(),
        vehicleId: selectedVehicleId.value.toString(),
        remarks: remarks,
        finalAmount: finalAmount,
        orderItems: orderListNew,
        sundryExpenses: sundryExpensesListNew,
      );

      var respo = await ApiService.saveSalesInvoice(invoice);
      if (respo == null) {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Failed to save Sales Invoice. Please try again.', backgroundColor: Colors.red);
      } else if (respo.statusCode == 200 && respo.status.toLowerCase() == "ok") {
        clearForm(true);
        Get.back();
        CustomSnackBarHelper.showGetXCustomSnackBar(message: respo.message, backgroundColor: Colors.green);
      } else {
        // CustomSnackBarHelper.showGetXCustomSnackBar(message: respo.message, backgroundColor: Colors.red);
        CustomSnackBarHelper.snackBarErrorMsg(Get.context!, respo.message, ErrorType.isError, duration: 5);
      }
    } catch (e) {
      debugPrint('Error saving sales invoice: $e');
    } finally {
      isSaving.value = false;
      isLoading.value = false;
    }
  }

  // Future<void> clearForm(bool isGoBack) async {
  //   try {
  //     billingDateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
  //     remarksController.clear();
  //
  //     await removeItemsFromCards();
  //
  //     selectedBillToParty.value = null;
  //     selectedDeliveredToParty.value = null;
  //
  //     await loadInitialDataConcurrently();
  //     await addPartyToBillToList();
  //     setSelectedBillToParty(selectedBillToList.first);
  //     // cartItems.clear();
  //     // allCartItems.clear();
  //     // await CartDatabase.instance.clearCart();
  //   } catch (e) {
  //     debugPrint('Error clearing form: $e');
  //   }
  // }

  Future<void> clearForm(bool isGoBack) async {
    try {
      // Clear cart items first (before reloading data)
      await removeItemsFromCards();

      // Reset form fields
      billingDateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
      remarksController.clear();

      // Clear selections
      selectedBillToParty.value = null;
      selectedDeliveredToParty.value = null;
      selectedSalesPointId.value = null;
      selectedSalesManId.value = null;
      selectedVehicleId.value = null;

      // ✅ Reset taxable status
      isTaxableProduct.value = false;

      // Clear sundry expenses
      clearSundryExpenses();

      // Clear delivery list
      deliveredToList.clear();

      // Reload fresh data
      await loadInitialDataConcurrently();
      await addPartyToBillToList();

      // Auto-select first party if available
      if (selectedBillToList.isNotEmpty) {
        setSelectedBillToParty(selectedBillToList.first);
      }

      // Reload dependent data
      await loadSalesManList();
      await loadVehicleList();
    } catch (e) {
      debugPrint('Error clearing form: $e');
      CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Error clearing form: $e', backgroundColor: Colors.red);
    }
  }

  // Future<void> removeItemsFromCards() async {
  //   try {
  //     for (var item in cartItems) {
  //       cartItems.remove(item);
  //       allCartItems.remove(item);
  //       await removeCartItem(item);
  //     }
  //   } catch (e) {
  //     debugPrint('Error clearing form: $e');
  //   }
  // }
  Future<void> removeItemsFromCards() async {
    try {
      // Get all cart item IDs to remove
      final itemsToRemove = List<CartItem>.from(cartItems);

      // Process all items concurrently for better performance
      await Future.wait(cartItems.toList().map((item) => removeCartItem(item)));

      // Clear the observable lists
      cartItems.clear();
      allCartItems.clear();

      // Refresh the party list
      await addPartyToBillToList();
    } catch (e) {
      debugPrint('Error clearing cart items: $e');
    }
  }

  @override
  void onClose() {
    billingDateController.dispose();
    remarksController.dispose();

    for (final c in qtyControllers.values) {
      c.dispose();
    }
    for (final c in priceControllers.values) {
      c.dispose();
    }
    qtyControllers.clear();
    priceControllers.clear();

    super.onClose();
  }
}

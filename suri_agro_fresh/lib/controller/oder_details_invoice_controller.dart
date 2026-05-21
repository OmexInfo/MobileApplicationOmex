import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:suri_agro_fresh/model/invoice_response.dart';
import 'package:suri_agro_fresh/model/party_response_model.dart';
import 'package:suri_agro_fresh/model/sale_point_response.dart';
import 'package:suri_agro_fresh/utils/custom_snackbar.dart';
import 'package:suri_agro_fresh/utils/preference_utils.dart';

import '../model/TaxResponse.dart';
import '../model/cart_item_model.dart';
import '../model/outward_item.dart';
import '../model/sale_man_response.dart';
import '../model/sundry_expenses_model.dart';
import '../model/sundry_response.dart';
import '../model/tds_response.dart';
import '../model/vehicle_response.dart';
import '../services/api_service.dart';
import 'order_controller.dart';

class OderDetailsInvoiceController extends GetxController {
  final OrderController orderController = Get.put(OrderController());
  final formKey = GlobalKey<FormState>();
  var isBackResult = false.obs;

  final partyGroupController = TextEditingController();
  final billingDateController = TextEditingController();
  final salesPointController = TextEditingController();
  final salesManController = TextEditingController();
  final remarksController = TextEditingController();
  final searchController = TextEditingController();
  final qtyControllers = <String, TextEditingController>{};
  final priceControllers = <String, TextEditingController>{};

  var selectedBillToParty = Rxn<Party>();
  var selectedDeliveredToParty = Rxn<Party>();
  var selectedSalesPoint = Rxn<SalePoint>();
  var editInvoice = Rxn<InvoiceResponse>();

  var salesManList = <SalesMan>[].obs;
  var selectedSalesManId = Rxn<String>();

  var vehicleList = <Vehicle>[].obs;
  var selectedVehicleId = Rxn<String>();

  var isLoading = false.obs;
  var isDownloadFile = false.obs;
  var isSaving = false.obs;
  var taxable = true.obs;
  var cartItems = <CartItem>[].obs;
  var billToList = <Party>[].obs;
  var deliveredToList = <Party>[].obs;
  var salesPointList = <SalePoint>[].obs;
  var outwardItems = <OutwardItem>[].obs;
  var finalAmount = 0.0.obs;
  var grandAmount = 0.0;
  var toast = ''.obs;

  final sundryFormKey = GlobalKey<FormState>();
  var sundryList = <SundryItem>[].obs;
  var selectedSundryItem = Rxn<SundryItem>();
  RxnInt editingSundryIndex = RxnInt();

  var taxList = <TaxItem>[].obs;
  var selectedTax = Rxn<TaxItem>();

  var tdsList = <TdsItem>[].obs;
  var selectedTds = Rxn<TdsItem>();

  RxBool isTaxableProduct = false.obs;

  var amountController = TextEditingController();
  var taxController = TextEditingController();
  var expenseLedgerController = TextEditingController();
  var hsnSacCodeController = TextEditingController();
  RxList<SundryExpensesModel> sundryExpensesList = <SundryExpensesModel>[].obs;
  RxBool isEditSundry = false.obs;
  int tampCostingInvoiceExpensesId = 0;

  double lineTotalWithTax(CartItem item) {
    final subtotal = item.salesPrice * item.totalQty;
    final taxPct = parseTaxPercent(item.tax);
    final total = subtotal * (1 + (taxPct / 100.0)) - (item.discount * (taxPct / 100));
    return double.parse(total.toStringAsFixed(2)) - item.discount;
    // final taxPct = parseTaxPercent(item.tax);
    // final total = finalAmount * (1 + (taxPct / 100.0));
    // return double.parse(total.toStringAsFixed(2));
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

  void setSelectedSundry(SundryItem? sundryItem) {
    log(sundryItem!.toJson().toString());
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

    // print("Final Amount: $finalAmount");
  }

  void setSelectedTax(TaxItem? taxItem) {
    log(taxItem!.toJson().toString());
    selectedTax.value = taxItem;
    taxController.text = taxItem.tax;
  }

  void setSelectedTds(TdsItem? tdsItem) {
    log(tdsItem!.toJson().toString());
    selectedTds.value = tdsItem;
    // taxController.text = "${tdsItem.tax}";
  }

  void removeItem(CartItem item) {
    cartItems.remove(item);
    qtyControllers.remove(item.cartEntryId.toString())?.dispose();
    priceControllers.remove(item.cartEntryId.toString())?.dispose();
  }

  Future<void> clearForm() async {
    partyGroupController.clear();
    billingDateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
    editInvoice.value = null;
    salesPointController.clear();
    salesManController.clear();
    remarksController.clear();
    searchController.clear();
    amountController.clear();
    taxable.value = true;
    outwardItems.clear();
    finalAmount.value = 0.0;
    selectedBillToParty.value = null;
    selectedDeliveredToParty.value = null;
    deliveredToList.clear();
    cartItems.clear();
    billToList.clear();

    await loadInitialDataConcurrently();
  }

  void setSelectedBillToParty(Party party) {
    selectedBillToParty.value = party;
    selectedDeliveredToParty.value = null;
    deliveredToList.clear();

    loadDeliveredToList(int.parse(party.partyId), party.partyType);
  }

  void setSelectedDeliverToParty(Party? party) {
    selectedDeliveredToParty.value = party;
  }

  double get calculateFinalAmount {
    return cartItems.fold(0.0, (sum, item) => sum + (item.salesPrice * item.totalQty));
  }

  void markBackResultTrue() {
    isBackResult.value = true;
  }

  Future<void> initialize(InvoiceResponse? invoice) async {
    editInvoice.value = null;
    editInvoice.value = invoice;
    sundryExpensesList = invoice!.invoiceSundryExpenses
        .map(
          (e) => SundryExpensesModel(
            amount: e.amount.toString(),
            expenseLeger: e.accountType,
            hsn_sac: e.hsnCode,
            costingInvoiceExpensesId: e.costingInvoiceExpensesId,
            sundryType: SundryItem(
              accountType: e.accountType.toString(),
              accountTypeId: e.accountTypeId ?? 0,
              expenseAccount: 0,
              expenseAccountName: "",
              expenseAccountType: "",
              sundryMappingId: 0,
              sundryType: e.sundryType.toString(),
              sundryRateType: e.sundryRateType.toString(),
              rate: (e.rate ?? 0.0),
              calculatedOn: e.calculatedOn.toString(),
              ledgerMapping: e.ledgerMapping ?? false,
              tdsApplicable: e.tdsApplicable ?? false,
            ),
            tax: TaxItem(taxId: e.taxId ?? 1, tax: e.tax.toString(), taxName: e.tax.toString()),
            tds: TdsItem(
              tdsMasterId: e.tdsMasterId ?? 0,
              limit: "",
              tds: e.tds.toString(),
              individualPer: e.individualPer ?? 0.0,
              companyPer: "",
              effectiveDate: "",
              maxDate: "",
            ),
          ),
        )
        .toList()
        .obs;
    print(invoice.toJson());
    await _loadDataAndSetState().then((g1) async {
      await loadSalesManList().then((g2) async {
        selectedSalesManId.value = salesManList
            .firstWhere(
              (test) => editInvoice.value!.saleManId == test.salesManId,
              orElse: () => salesManList.isNotEmpty ? salesManList.first : SalesMan(salesManId: 0, salesManName: 'Unknown'),
            )
            .salesManId
            .toString();

        await loadVehicleList().then((g3) {
          selectedVehicleId.value = vehicleList
              .firstWhere(
                (test) => editInvoice.value!.vehicleId == test.vehicleId,
                orElse: () => vehicleList.isNotEmpty ? vehicleList.first : Vehicle(vehicleId: 0, vehicleName: 'Unknown'), // <-- default Vehicle
              )
              .vehicleId
              .toString();
        });
      });
    });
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
      debugPrint('Error loading Vehicle List $e');
    }
  }

  void _addDiscount() {
    if (sundryExpensesList.isEmpty) {
      for (var element in cartItems) {
        element.discount = 0.0;
      }
      cartItems.refresh();
      return;
    }

    double totalAmount = cartItems.map((element) => element.totalQty * element.salesPrice).fold(0.0, (previousValue, element) => previousValue + element);

    final totalDiscountAmount = sundryExpensesList
        .map((element) {
          if (element.sundryType!.sundryType == "SUB") {
            return double.tryParse(element.amount ?? "0") ?? 0.0;
          }
          return 0.0;
        })
        .fold(0.0, (previousValue, element) => previousValue + (element));
    final discountRatio = totalDiscountAmount / totalAmount;

    for (int i = 0; i < cartItems.length; i++) {
      final element = cartItems[i];
      double applyDiscount = discountRatio * (element.totalQty * element.salesPrice);
      cartItems[i].discount = applyDiscount;
    }

    cartItems.refresh();
  }

  Future<void> _loadDataAndSetState() async {
    isLoading.value = true;
    try {
      await loadInitialDataConcurrently().then((rr) {
        _setEditInvoiceData();
      });
      _addDiscount();
      await loadSundryList();
      await loadTaxList();
      await loadTdsList();

      // billingDateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
    } catch (e, stackTrace) {
      isLoading.value = false;
      debugPrint('Error initializing controller: $e');
      debugPrint(stackTrace.toString());
      toast.value = 'Failed to load initial data. Please try again.';
    }
  }

  Future<void> loadSundryList() async {
    try {
      // Map<String, dynamic> hashData = {'unitId': PreferenceUtils.getUnitId()};
      var list = await ApiService.getSundryList();
      sundryList.addAll(list);
    } catch (e) {
      debugPrint('Error loading sales man $e');
    }
  }

  Future<void> loadTaxList() async {
    try {
      // Map<String, dynamic> hashData = {'unitId': PreferenceUtils.getUnitId()};
      var list = await ApiService.getTaxList();
      taxList.addAll(list);
    } catch (e) {
      debugPrint('Error loading sales man $e');
    }
  }

  Future<void> loadTdsList() async {
    try {
      // Map<String, dynamic> hashData = {'unitId': PreferenceUtils.getUnitId()};
      var list = await ApiService.getTdsList();
      tdsList.clear();
      tdsList.addAll(list);
    } catch (e) {
      debugPrint('Error loading sales man $e');
    }
  }

  Future<void> _setEditInvoiceData() async {
    final invoice = editInvoice.value!;
    log(invoice.toJson().toString());
    finalAmount.value = calculateFinalAmount;
    billingDateController.text = invoice.invoiceDate;
    remarksController.text = invoice.remarks;
    salesPointController.text = invoice.salePointId.toString();
    // selectedBillToParty.value = billToList.firstWhereOrNull((p) => p.partyId == invoice.billingToId.toString());
    selectedBillToParty.value = billToList.firstWhereOrNull(
            (p) => p.partyId == invoice.billingToId.toString() &&
            p.partyName == invoice.billedToName
    );
    cartItems.assignAll(invoice.invoiceItems.map((e) => CartItem.fromInvoiceItem(e)).toList());
    _initControllersForItems(cartItems);

    await loadDeliveredToList(int.parse(selectedBillToParty.value!.partyId), selectedBillToParty.value!.partyType);
    selectedDeliveredToParty.value = deliveredToList.firstWhereOrNull((p) => p.addressesId == invoice.deliveryToId.toString());

    selectedSalesPoint.value = salesPointList.firstWhereOrNull((point) => point.salePointId == editInvoice.value!.salePointId);

    // amountController.text = invoice.amount.toString();
  }

  Future<void> deleteSundry(int costingInvoiceId) async {
    try {
      var data = {"costingInvoiceExpensesId": costingInvoiceId, "userId": PreferenceUtils.getLoginUserId()};
      final success = await ApiService.deleteSundrtExpenses(data);
      if (success != null && success.statusCode == 200) {
        orderController.loadOrders(page: 1, isLoadFirstTime: true);
        CustomSnackBarHelper.showGetXCustomSnackBar(message: "Sundry item removed successfully", backgroundColor: Colors.green);
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: success!.message, backgroundColor: Colors.red);
      }
    } catch (e) {
      debugPrint('getAndUpdateItemDetails: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _initControllersForItems(List<CartItem> items) {
    for (final item in items) {
      qtyControllers[item.cartEntryId.toString()] ??= TextEditingController(text: item.totalQty.toString());
      priceControllers[item.cartEntryId.toString()] ??= TextEditingController(text: item.salesPrice.toStringAsFixed(2));
    }
  }

  Future<void> loadInitialDataConcurrently() async {
    try {
      // print("Card Database list: ${cartItems[0].tax}");
      final taxValueProduct = double.tryParse(cartItems[0].tax) ?? 0;
      isTaxableProduct(taxValueProduct > 0);
      _initControllersForItems(cartItems);

      await ApiService.getBillToList({'unitId': PreferenceUtils.getUnitId()}).then((onValue) async {
        billToList.assignAll(onValue);
        await ApiService.getSalesPointList({'unitId': PreferenceUtils.getUnitId()}).then((onValue) {
          salesPointList.assignAll(onValue);
          isLoading.value = false;
        });
      });
    } catch (e) {
      isLoading.value = false;

      // printInfo("error in loadInitialDataConcurrently", e);
    }
  }

  Future<void> loadDeliveredToList(int partyId, String partyType) async {
    try {
      Map<String, dynamic> hashData = {'unitId': PreferenceUtils.getUnitId(), 'partyId': partyId, 'partyType': partyType};
      var list = await ApiService.getDeliveredToList(hashData);
      deliveredToList.assignAll(list);
    } catch (e) {
      debugPrint('Error loading delivered to list: $e');
      deliveredToList.clear();
    }
  }

  void setTaxable(bool value) => taxable.value = value;

  void updateCartItemQuantity(CartItem item, int newQty) {
    final index = cartItems.indexWhere((i) => i == item);
    if (index != -1) {
      cartItems[index] = cartItems[index].copyWith(totalQty: newQty);
      qtyControllers[item.itemId]?.text = newQty.toString();
    }
  }

  void updateCartItemPrice(CartItem item, double newPrice) {
    final index = cartItems.indexWhere((i) => i == item);
    if (index != -1) {
      cartItems[index] = cartItems[index].copyWith(salesPrice: newPrice);
    }
  }

  Future<void> removeCartItem(CartItem item) async {
    cartItems.removeWhere((element) => element == item);
    finalAmount.value = calculateFinalAmount;
  }

  Future<void> updateSalesInvoice() async {
    try {
      isSaving(true);
      final List<Map<String, dynamic>> orderItems = cartItems.map((item) {
        return {
          'itemId': int.parse(item.itemId),
          'itemName': item.name,
          'originName': item.originName,
          'originId': int.parse(item.originId),
          'count': item.count,
          'uom': item.uom,
          'brandName': item.brandName,
          'brandId': item.brandId,
          'condition': item.condition,
          'conditionId': item.conditionId,
          'totalQty': item.totalQty,
          'salesPrice': double.parse(item.salesPrice.toString()),
          'guidePrice': double.parse(item.guidePrice),
          'isEdit': true,
          'isAdd': false,
          'isDelete': false,
        };
      }).toList();

      final List<Map<String, dynamic>> invoiceSundryExpensesItems = sundryExpensesList.map((item) {
        return {
          "costingInvoiceExpensesId": item.costingInvoiceExpensesId ?? 0,
          "accountTypeId": item.sundryType?.accountTypeId,
          "accountType": item.sundryType?.accountType,
          "amount": item.amount,
          "tax": item.tax?.tax ?? "NA",
          "totalAmount": double.parse(
            (((double.tryParse(item.amount.toString()) ?? 0.0) * (double.tryParse(item.tax?.tax ?? "0.0") ?? 0.0) / 100) +
                    (double.tryParse(item.amount.toString()) ?? 0.0))
                .toStringAsFixed(2),
          ),
          "sundryType": item.sundryType?.sundryType,
          "sundryRateType": item.sundryType?.sundryRateType,
          "rate": item.sundryType?.rate,
          "calculatedOn": item.sundryType?.calculatedOn,
          "ledgerMapping": item.sundryType?.ledgerMapping,
          "tdsApplicable": item.sundryType?.tdsApplicable,
          "tdsMasterId": item.tds?.tdsMasterId ?? 0,
          "individualPer": item.tds?.individualPer ?? 0.0,
          "hsnCode": item.hsn_sac,
          "isEdit": item.isEdit,
          "isAdd": item.isAdd,
        };
      }).toList();

      final Map<String, dynamic> salesInvoiceArgs = {'updateOrderItems': orderItems, 'updateSundryExpenses': invoiceSundryExpensesItems};

      var data = {
        "costingInvoiceId": editInvoice.value?.invoiceId.toInt(),
        "unitCode": PreferenceUtils.getUnitCode(),
        "userId": PreferenceUtils.getLoginUserId(),
        "orderDate": billingDateController.text,
        "deliveryDate": billingDateController.text,
        "deliveryToId": selectedDeliveredToParty.value!.addressesId,
        "billingToId": selectedBillToParty.value!.partyId,
        "billingToType": selectedBillToParty.value!.partyType,
        "salePointId": selectedSalesPoint.value!.salePointId,
        'salesManId': selectedSalesManId.value,
        'gatepassId': selectedVehicleId.value,
        "remarks": remarksController.text,
        "finalAmount": grandAmount.toString(),
      };
      salesInvoiceArgs.addAll(data);

      final success = await ApiService.updateOrderDetails(salesInvoiceArgs);

      if (success != null && success.statusCode == 200) {
        markBackResultTrue();
        clearForm();
        orderController.loadOrders(isLoadFirstTime: true);
        Get.back();
        CustomSnackBarHelper.showGetXCustomSnackBar(message:  success.message, backgroundColor: Colors.green);
      } else {
        String message = success?.message.toString() ?? 'Please try again';
        CustomSnackBarHelper.showGetXCustomSnackBar(message: message, backgroundColor:  Colors.red);
      }
    } catch (e) {
      debugPrint('getAndUpdateItemDetails: $e');
    } finally {
      isSaving(false);
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    clearForm();

    partyGroupController.dispose();
    billingDateController.dispose();
    salesPointController.dispose();
    salesManController.dispose();
    remarksController.dispose();
    searchController.dispose();
    amountController.dispose();
    editInvoice.value = null;
    super.onClose();
  }

  Future<void> deleteInvoiceItemDetails(Map<String, dynamic> updateRequest, int costingInvoiceId, InvoiceResponse invoice, CartItem item) async {
    try {
      final List<Map<String, dynamic>> invoiceSundryExpensesItems = sundryExpensesList.map((item) {
        return {
          "costingInvoiceExpensesId": item.costingInvoiceExpensesId ?? 0,
          "accountTypeId": item.sundryType?.accountTypeId,
          "accountType": item.sundryType?.accountType,
          "amount": item.amount,
          "tax": item.tax?.tax ?? "NA",
          "totalAmount": double.parse(
            (((double.tryParse(item.amount.toString()) ?? 0.0) * (double.tryParse(item.tax?.tax ?? "0.0") ?? 0.0) / 100) +
                    (double.tryParse(item.amount.toString()) ?? 0.0))
                .toStringAsFixed(2),
          ),
          "sundryType": item.sundryType?.sundryType,
          "sundryRateType": item.sundryType?.sundryRateType,
          "rate": item.sundryType?.rate,
          "calculatedOn": item.sundryType?.calculatedOn,
          "ledgerMapping": item.sundryType?.ledgerMapping,
          "tdsApplicable": item.sundryType?.tdsApplicable,
          "tdsMasterId": item.tds?.tdsMasterId ?? 0,
          "individualPer": item.tds?.individualPer ?? 0.0,
          "hsnCode": item.hsn_sac,
          "isEdit": item.isEdit,
          "isAdd": item.isAdd,
        };
      }).toList();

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
        'salesManId': selectedSalesManId.value,
        'gatepassId': selectedVehicleId.value,
        "remarks": invoice.remarks,
        'updateSundryExpenses': invoiceSundryExpensesItems,
      };
      updateRequest.addAll(data);
      final success = await ApiService.updateOrderDetails(updateRequest);
      if (success != null && success.statusCode == 200) {
        cartItems.removeWhere((test) {
          return item.cartEntryId == test.cartEntryId;
        });
        markBackResultTrue();
        cartItems.refresh();
        CustomSnackBarHelper.showGetXCustomSnackBar(message: "Product item removed successfully", backgroundColor: Colors.green);
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: success!.message, backgroundColor: Colors.red);
      }
    } catch (e) {
      debugPrint('getAndUpdateItemDetails: $e');
    } finally {
      isLoading.value = false;
    }
  }
}

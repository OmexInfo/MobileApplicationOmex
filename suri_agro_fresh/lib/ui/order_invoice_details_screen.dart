import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:suri_agro_fresh/controller/oder_details_invoice_controller.dart';
import 'package:suri_agro_fresh/model/party_response_model.dart';
import 'package:suri_agro_fresh/model/sale_point_response.dart';
import 'package:suri_agro_fresh/utils/app_color.dart';
import 'package:suri_agro_fresh/utils/custom_snackbar.dart';
import 'package:suri_agro_fresh/utils/preference_utils.dart';
import 'package:suri_agro_fresh/utils/utils.dart';
import '../model/TaxResponse.dart';
import '../model/cart_item_model.dart';
import '../model/invoice_response.dart';
import '../model/sale_man_response.dart';
import '../model/sundry_expenses_model.dart';
import '../model/sundry_response.dart';
import '../model/tds_response.dart';
import '../model/vehicle_response.dart';
import '../utils/custom_appbar.dart';
import '../utils/custom_dropdown.dart';

class OrderInvoiceDetailsScreen extends StatefulWidget {
  final InvoiceResponse? invoice;
  final bool isBackResult;

  const OrderInvoiceDetailsScreen({super.key, required this.invoice, this.isBackResult = false});

  @override
  State<OrderInvoiceDetailsScreen> createState() => _OrderInvoiceDetailsScreenState();
}

class _OrderInvoiceDetailsScreenState extends State<OrderInvoiceDetailsScreen> {
  late final OderDetailsInvoiceController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(OderDetailsInvoiceController());
    controller.salesManController.text = PreferenceUtils.getLoginUserName();
    controller.cartItems = widget.invoice!.invoiceItems
        .map(
          (e) => CartItem(
            itemId: e.itemId.toString(),
            cartEntryId: UniqueKey().toString(),
            name: e.itemName,
            description: '',
            originName: e.originName,
            originId: e.originId.toString(),
            totalQty: e.qty,
            salesPrice: double.parse(e.price.toString()),
            guidePrice: e.guidePrice.toString(),
            stockType: e.stockType,
            count: e.count,
            uom: e.uom,
            brandName: e.brandName,
            brandId: e.brandId,
            condition: e.condition,
            conditionId: e.conditionId,
            image: e.image,
            tax: e.tax.toString(),
            discount: 0.0,
          ),
        )
        .toList()
        .obs;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await controller.initialize(widget.invoice);
      controller.sundryExpensesList.refresh();
      _addDiscount();
    });
  }

  @override
  void dispose() {
    _cancelSundry();
    Get.delete<OderDetailsInvoiceController>();
    controller.sundryExpensesList.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final invoice = widget.invoice!;
    return SafeArea(
      top: false,
      right: false,
      left: false,
      child: Scaffold(
        appBar: customAppBar(
          title: 'Invoice Details',
          actions: [if (invoice.status) IconButton(icon: const Icon(Icons.print), onPressed: () => downloadFile(invoice.printUrl, invoice.invoiceNo))],
        ),
        body: invoice.status
            ? _buildViewUI(invoice)
            : Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primaryColor));
                }
                return Form(
                  key: controller.formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeaderSection(),
                        _buildCartItemsSection(),
                        _buildBillingDetailsSection(),
                        _buildSundryExpenses(),
                        _buildFinalAmountSection(invoice),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: controller.isSaving.value ? null : _saveSalesInvoice,
                                icon: controller.isSaving.value
                                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                    : const Icon(Icons.save),
                                label: Text(controller.isSaving.value ? 'Updating...' : 'Update'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  backgroundColor: AppColors.primaryColor,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                );
              }),
      ),
    );
  }

  Future<void> downloadFile(String url, String fileName) async {
    try {
      CustomSnackBarHelper.snackBarErrorMsg(context, "Please wait while download invoice...", ErrorType.isSuccess);

      final tempDir = await getTemporaryDirectory();
      final savePath = '${tempDir.path}/suri_$fileName.pdf';
      final dio = Dio();
      await dio.download(url, savePath);
      await OpenFilex.open(savePath);
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: "Download failed");
      printDebug("Error", e);
    }
  }

  Widget _buildViewUI(InvoiceResponse invoice) {
    final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInvoiceHeader(invoice),
          // _buildBasicInfoCard(invoice),
          _buildCartItemsCard(invoice, currency),
          _buildBillingDetailsCard(invoice),
          _buildFinalAmountSection1(invoice),
        ],
      ),
    );
  }

  Widget _buildFinalAmountSection1(InvoiceResponse invoice) {
    return Obx(() {
      if (controller.cartItems.isEmpty) {
        return const SizedBox.shrink();
      }

      final subtotal = controller.cartItems.fold<double>(0.0, (sum, item) => sum + (item.salesPrice * item.totalQty));

      final totalTax = invoice.type
          ? controller.cartItems.fold<double>(0.0, (sum, item) {
              final taxRate = double.tryParse(item.tax) ?? 0.0;
              final itemTotal = item.salesPrice * item.totalQty;
              return sum + (itemTotal * taxRate / 100);
            })
          : 0.0;

      final totalDiscount = controller.cartItems.fold<double>(0.0, (sum, item) => sum + item.discount);

      final grandTotal =
          subtotal +
          totalTax -
          totalDiscount +
          controller.sundryExpensesList.fold<double>(0.0, (sum, element) {
            if (element.sundryType?.sundryType == "SUB") {
              return sum;
            } else {
              final amount = double.tryParse(element.amount ?? "0.0") ?? 0.0;
              final tax = double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0;
              final totalWithTax = amount + (amount * tax / 100);
              return sum + totalWithTax;
            }
          });
      controller.grandAmount = grandTotal;
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 8.0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.primaryColor.shade50, borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.add_shopping_cart, color: AppColors.primaryColor, size: 20),
                      ),
                      const SizedBox(width: 8),
                      const Text('Amount Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (controller.sundryExpensesList.isNotEmpty)
                    Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(flex: 4, child: _buildHeaderCell('Sundry Type')),
                            Expanded(flex: 2, child: _buildHeaderCell('Tax')),
                            Expanded(flex: 2, child: _buildHeaderCell('Amount')),
                            Expanded(flex: 2, child: _buildHeaderCell('Total')),
                          ],
                        ),
                        Column(
                          children: controller.sundryExpensesList.map((element) {
                            return Container(
                              decoration: BoxDecoration(
                                border: Border(bottom: BorderSide(color: Colors.grey[400]!, width: 0.5)),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8.0),
                                child: Row(
                                  children: [
                                    Expanded(flex: 4, child: valueCell(element.sundryType?.accountType ?? "")),
                                    Expanded(
                                      flex: 2,
                                      child: Builder(
                                        builder: (context) {
                                          final taxValue = element.tax?.tax;
                                          final displayText = (taxValue == null || taxValue == 'NA') ? (taxValue ?? 'NA') : '$taxValue%';
                                          return valueCell(displayText);
                                        },
                                      ),
                                    ),
                                    Expanded(flex: 2, child: valueCell('₹${element.amount ?? "0"}')),
                                    Expanded(
                                      flex: 2,
                                      child: valueCell(
                                        '₹${(((double.tryParse(element.amount ?? "0.0") ?? 0.0) * (double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0) / 100) + (double.tryParse(element.amount ?? "0.0") ?? 0.0)).toStringAsFixed(2)}',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colors.grey[400]!, width: 0.5)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              children: [
                                Expanded(flex: 4, child: titleValueCell("Total:")),
                                Expanded(flex: 2, child: valueCell(' ')),
                                Expanded(
                                  flex: 2,
                                  child: titleValueCell(
                                    '₹${controller.sundryExpensesList.fold<double>(0.0, (sum, item) {
                                      if (item.sundryType?.sundryType == "SUB") {
                                        return sum;
                                      } else {
                                        final amount = double.tryParse(item.amount ?? "0.0") ?? 0.0;
                                        return sum + amount;
                                      }
                                    }).toStringAsFixed(2)}',
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: titleValueCell(
                                    '₹${controller.sundryExpensesList.fold<double>(0.0, (sum, element) {
                                      if (element.sundryType?.sundryType == "SUB") {
                                        return sum;
                                      } else {
                                        final amount = double.tryParse(element.amount ?? "0.0") ?? 0.0;
                                        final tax = double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0;
                                        final totalWithTax = amount + (amount * tax / 100);
                                        return sum + totalWithTax;
                                      }
                                    }).toStringAsFixed(2)}',
                                  ),
                                ),
                                // Expanded(flex: 2, child: valueCell("")),
                              ],
                            ),
                          ),
                        ),
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(vertical: 8.0),
                        //   child: Row(
                        //     children: [
                        //       Expanded(flex: 4, child: titleValueCell('Grand Total:')),
                        //       Expanded(flex: 2, child: valueCell('')),
                        //       Expanded(flex: 2, child: valueCell('')),
                        //       Expanded(
                        //         flex: 2,
                        //         child: titleValueCell(
                        //           '₹' +
                        //               (controller.cartItems.fold<double>(0.0, (sum, item) => sum + controller.lineTotalWithTax(item)) +
                        //                       controller.sundryExpensesList.fold<double>(0.0, (sum, element) {
                        //                         if (element.sundryType?.sundryType == "SUB") {
                        //                           return sum;
                        //                         } else {
                        //                           final amount = double.tryParse(element.amount ?? "0.0") ?? 0.0;
                        //                           final tax = double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0;
                        //                           final totalWithTax = amount + (amount * tax / 100);
                        //                           return sum + totalWithTax;
                        //                         }
                        //                       }))
                        //                   .toStringAsFixed(2),
                        //           isGrandTotal: true,
                        //         ),
                        //       ),
                        //       Expanded(flex: 2, child: valueCell('')),
                        //     ],
                        //   ),
                        // ),
                      ],
                    ),

                  // Row(
                  //   children: [
                  //     Icon(Icons.wallet_outlined, color: Colors.green[700], size: 18),
                  //     const SizedBox(width: 8),
                  //     Text(
                  //       'Final Amount',
                  //       style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green[700]),
                  //     ),
                  //   ],
                  // ),
                  // const SizedBox(height: 12),
                  // _amountRow("Subtotal", subtotal),
                  // if (invoice.type) _amountRow("Item Tax", totalTax, highlight: true),
                  // if (invoice.type) _amountRow("Discount", totalDiscount, highlight: true),
                ],
              ),
            ),
          ),
          _amountRow(invoice.type ? "Grand Total" : "Total", grandTotal, highlight: true, big: true),
          const SizedBox(height: 12),
        ],
      );
    });
  }

  Widget _buildHeaderSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.primaryColor.shade50, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.info_outline, color: AppColors.primaryColor, size: 20),
                ),
                const SizedBox(width: 8),
                const Text('Basic Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 1000) {
                  return Column(
                    children: [
                      Row(children: [Expanded(child: _buildUnitField())]),
                      const SizedBox(height: 16),
                      Row(children: [Expanded(flex: 3, child: _buildCheckboxRow())]),
                    ],
                  );
                } else if (constraints.maxWidth > 600) {
                  return Column(
                    children: [
                      Row(children: [Expanded(child: _buildUnitField())]),
                      _buildCheckboxRow(),
                    ],
                  );
                } else {
                  return Column(children: [_buildUnitField(), const SizedBox(height: 8), _buildCheckboxRow()]);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitField() {
    return TextFormField(
      style: const TextStyle(color: Colors.grey),
      readOnly: true,
      initialValue: PreferenceUtils.getUnitName(),
      decoration: const InputDecoration(
        labelText: 'Unit *',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _buildCheckboxRow() {
    return Obx(() {
      final invoice = controller.editInvoice.value;
      return InkWell(
        onTap: () => controller.setTaxable(!(invoice?.type ?? false)),
        child: Row(
          children: [
            Checkbox(value: invoice?.type ?? false, onChanged: (value) => controller.setTaxable(value ?? true), activeColor: AppColors.primaryColor),
            const Text('Taxable', style: TextStyle(fontSize: 16)),
          ],
        ),
      );
    });
  }

  Widget _buildCartItemsSection() {
    final total = controller.cartItems.fold<double>(0.0, (sum, item) => sum + controller.lineTotalWithTax(item)).toStringAsFixed(2);
    final qty = controller.cartItems.fold<int>(0, (sum, item) => controller.cartItems.fold<int>(0, (sum, item) => sum + item.totalQty));
    return Obx(
      () => Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.primaryColor.shade50, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.shopping_cart_outlined, color: AppColors.primaryColor, size: 20),
                  ),
                  const SizedBox(width: 8),
                  const Text('Cart Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  if (controller.cartItems.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.primaryColor.shade50, borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        '${controller.cartItems.length} items',
                        style: TextStyle(color: AppColors.primaryColor, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (controller.cartItems.isEmpty)
                Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_cart_outlined, color: Colors.grey[400]),
                        Text('No items in cart', style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 700) {
                      return Column(
                        children: controller.cartItems.map((item) {
                          final itemTotal = item.salesPrice * item.totalQty;
                          final double taxPercent = double.tryParse(item.tax) ?? 0.0;
                          final double taxRate = itemTotal * (taxPercent / 100);
                          final double total = itemTotal + taxRate - item.discount;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[200]!),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text("${item.name}(${item.count})", style: const TextStyle(fontWeight: FontWeight.w600)),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(4)),
                                      child: Text(item.originName, style: TextStyle(color: Colors.black, fontSize: 10)),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                                      onPressed: () => _showDeleteItemConfirmationDialog(context, item),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(flex: 2, child: _buildQuantityInput(item)),
                                    const SizedBox(width: 8),
                                    Expanded(flex: 4, child: _buildPriceInput(item)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      flex: 2,
                                      child: Column(
                                        children: [
                                          if (item.discount != 0)
                                            Text(
                                              "-₹(${item.discount.toStringAsFixed(2)})",
                                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                                            ),
                                          Text(
                                            "= ₹${(total).toStringAsFixed(2)}",
                                            style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryColor.shade700),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    } else {
                      return ConstrainedBox(
                        constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width),
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(Colors.grey[100]!),
                          columnSpacing: 13,
                          dataRowHeight: 65,
                          headingRowHeight: 60,
                          columns: const [
                            DataColumn(label: Text('Item')),
                            DataColumn(label: Text('Origin')),
                            DataColumn(label: Text('Count')),
                            DataColumn(label: Text('Qty')),
                            DataColumn(label: Text('Price')),
                            DataColumn(label: Text('UOM')),
                            DataColumn(label: Text('Discount')),
                            DataColumn(label: Text('tax')),
                            DataColumn(label: Text('Total')),
                            DataColumn(label: Text('Action')),
                          ],
                          rows: controller.cartItems.map((item) {
                            final itemTotal = item.salesPrice * item.totalQty;
                            final double taxPercent = double.tryParse(item.tax) ?? 0.0;
                            final double taxRate = (itemTotal * (taxPercent / 100)) - (item.discount * (taxPercent / 100));

                            final double total = itemTotal + taxRate - item.discount;
                            return DataRow(
                              cells: [
                                DataCell(Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(4)),

                                    child: Text(item.originName, style: TextStyle(color: Colors.black, fontSize: 10)),
                                  ),
                                ),
                                DataCell(Text(item.count)),
                                DataCell(_buildQuantityInput(item)),
                                DataCell(_buildPriceInput(item)),
                                DataCell(Text(item.uom)),
                                DataCell(
                                  Text(
                                    (item.discount == 0) ? "NA" : "-₹${item.discount.toStringAsFixed(2)}",
                                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red[700]),
                                  ),
                                ),
                                DataCell(Text(taxRate.toStringAsFixed(2))),
                                DataCell(
                                  Text(
                                    '₹${(total).toStringAsFixed(2)}',
                                    style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryColor.shade700),
                                  ),
                                ),
                                DataCell(
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () => _showDeleteItemConfirmationDialog(context, item),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      );
                    }
                  },
                ),
              if (controller.cartItems.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primaryColor.shade200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.wallet_outlined, color: AppColors.primaryColor.shade700, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Total',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryColor.shade700),
                          ),
                        ],
                      ),
                      Text(
                        'Qty: ${qty}',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryColor.shade700),
                      ),
                      Text(
                        '₹${total}',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryColor.shade700),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuantityInput(CartItem item) {
    return TextFormField(
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(7),
      ],
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      controller: controller.qtyControllers[item.cartEntryId],
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        hintText: item.uom,
        labelText: item.uom,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        isDense: true,
      ),
      onChanged: (value) {
        final newQty = int.tryParse(value);
        if (newQty != null) {
          controller.updateCartItemQuantity(item, newQty);
          _addDiscount();
        }
      },
      onFieldSubmitted: (value) {
        final newQty = int.tryParse(value);
        if (newQty != null) {
          controller.updateCartItemQuantity(item, newQty);
          controller.cartItems.refresh();
          _addDiscount();
        }
      },
    );
  }

  Widget _buildPriceInput(CartItem item) {
    return TextFormField(
      controller: controller.priceControllers[item.cartEntryId],
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        hintText: "Price ₹",
        labelText: "Price (₹) • Tax: ${item.tax}%",
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        isDense: true,
        prefixText: '₹',
      ),
      onChanged: (value) {
        final newPrice = double.tryParse(value);
        if (newPrice != null) {
          controller.updateCartItemPrice(item, newPrice);
          controller.cartItems.refresh();
          _addDiscount();
        }
      },
      onFieldSubmitted: (value) {
        final newPrice = double.tryParse(value);
        if (newPrice != null) {
          controller.updateCartItemPrice(item, newPrice);
          controller.cartItems.refresh();
          _addDiscount();
        }
      },
    );
  }

  void _showDeleteItemConfirmationDialog(BuildContext context, CartItem item) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Remove Item'),
          content: Text('Are you sure you want to remove "${item.name}(${item.count})" from the cart?'),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(true);
                final List<Map<String, dynamic>> updateOrderItems = [];
                updateOrderItems.add({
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
                  'tax': item.tax,
                  'discount': item.discount,
                  'totalQty': item.totalQty,
                  'salesPrice': item.salesPrice.toString(),
                  'guidePrice': item.guidePrice,
                  'isEdit': false,
                  'isAdd': false,
                  'isDelete': true,
                });

                updateOrderItems.addAll(
                  controller.cartItems.where((test) => test != item).map((cartItem) {
                    return {
                      'itemId': int.parse(cartItem.itemId),
                      'itemName': cartItem.name,
                      'originName': cartItem.originName,
                      'originId': int.parse(cartItem.originId),
                      'count': cartItem.count,
                      'uom': cartItem.uom,
                      'totalQty': cartItem.totalQty,
                      'salesPrice': cartItem.salesPrice.toString(),
                      'guidePrice': cartItem.guidePrice,
                      'brandName': cartItem.brandName,
                      'brandId': cartItem.brandId,
                      'condition': cartItem.condition,
                      'conditionId': cartItem.conditionId,
                      'isEdit': true,
                      'isAdd': false,
                      'isDelete': false,
                    };
                  }),
                );

                final Map<String, dynamic> salesInvoiceArgs = {'updateOrderItems': updateOrderItems};

                await controller.deleteInvoiceItemDetails(salesInvoiceArgs, widget.invoice!.invoiceId, widget.invoice!, item);
              },
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBillingDetailsSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.primaryColor.shade50, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.receipt_long, color: AppColors.primaryColor, size: 20),
                ),
                const SizedBox(width: 8),
                const Text('Billing Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 600) {
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _buildBillingDateField()),
                          const SizedBox(width: 16),
                          Expanded(child: _buildBillToDropdown()),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildDeliveredToDropdown()),
                          const SizedBox(width: 16),
                          Expanded(child: _buildSalesPointDropdown()),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildSalesManSelector()),
                          const SizedBox(width: 16),
                          Expanded(child: _buildVehicleDropdown()),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildRemarksField(),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      _buildBillingDateField(),
                      const SizedBox(height: 16),
                      _buildBillToDropdown(),
                      const SizedBox(height: 16),
                      _buildDeliveredToDropdown(),
                      const SizedBox(height: 16),
                      _buildSalesPointDropdown(),
                      const SizedBox(height: 16),
                      _buildSalesManSelector(),
                      const SizedBox(height: 16),
                      _buildVehicleDropdown(),
                      const SizedBox(height: 16),
                      _buildRemarksField(),
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSundryExpenses() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sundry Expenses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Form(
                key: controller.sundryFormKey,
                child: Column(
                  children: [
                    _buildSundryTypeDropdown(),
                    const SizedBox(height: 16),
                    _buildInputField(
                      controller: controller.amountController,
                      labelText: "Amount *",
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please Enter Amount.";
                        }
                        return null;
                      },
                      readOnly: controller.selectedSundryItem.value?.sundryRateType != "OP",
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
                    ),
                    const SizedBox(height: 16),
                    if (controller.isTaxableProduct.value && controller.selectedSundryItem.value?.sundryType != "SUB") ...[
                      _buildTaxDropdown(),
                      const SizedBox(height: 16),
                    ],
                    if (controller.isTaxableProduct.value && controller.selectedSundryItem.value?.sundryType != "SUB") ...[
                      _buildInputField(
                        controller: controller.hsnSacCodeController,
                        labelText: controller.isTaxableProduct.value != "SUB" ? "HSN/SAC Code *" : "HSN/SAC Code",
                        validator: controller.isTaxableProduct.value
                            ? (value) {
                                if (value == null || value.isEmpty) {
                                  return "Please enter HSN/SAC Code.";
                                }
                                return null;
                              }
                            : null,
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (controller.selectedSundryItem.value?.tdsApplicable ?? false) ...[_buildTdsDropdown(), const SizedBox(height: 16)],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            _cancelSundry();
                          },
                          label: const Text('Cancel'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                            backgroundColor: const Color(0xFFC2C2C2),
                            foregroundColor: Colors.black,
                            textStyle: const TextStyle(fontSize: 14),
                          ),
                        ),
                        const SizedBox(width: 20),
                        ElevatedButton.icon(
                          onPressed: () => _addSundry(controller.isEditSundry.value, controller.selectedSundryItem.value),
                          label: Text(controller.isEditSundry.value ? 'Save Changes' : 'Add'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                            backgroundColor: AppColors.primaryColor,
                            foregroundColor: Colors.white,
                            textStyle: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSundryTypeDropdown() {
    return Obx(() {
      final list = controller.sundryList;
      final seen = <int>{};
      final uniqueList = list.where((p) => seen.add(p.accountTypeId)).toList();

      if (list.length == 1 && controller.selectedSundryItem.value == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.setSelectedSundry(list.first);
        });
      }

      return SimpleSearchableDropdown<SundryItem>(
        labelText: 'Sundry Type *',
        items: uniqueList,
        enabled: !controller.isEditSundry.value,
        value: controller.selectedSundryItem.value,
        displayText: (sundryItem) => sundryItem.accountType,
        onChanged: (sundryItem) {
          _cancelSundry();
          controller.setSelectedSundry(sundryItem);
        },
        validator: (value) {
          if (value == null) {
            return 'Please Select Sundry Type.';
          }
          return null;
        },
      );
    });
  }

  Widget _buildTaxDropdown() {
    return Obx(() {
      final list = controller.taxList;
      final seen = <int>{};
      final uniqueList = list.where((p) => seen.add(p.taxId)).toList();

      if (list.length == 1 && controller.selectedTax.value == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.setSelectedTax(list.first);
        });
      }

      return SimpleSearchableDropdown<TaxItem>(
        labelText: 'Tax(%) *',
        items: uniqueList,
        value: controller.selectedTax.value,
        displayText: (taxItem) => taxItem.tax,
        onChanged: (taxItem) {
          controller.setSelectedTax(taxItem);
        },
        validator: (value) {
          if (value == null) {
            return 'Please Select Tax.';
          }
          return null;
        },
      );
    });
  }

  Widget _buildTdsDropdown() {
    return Obx(() {
      final list = controller.tdsList;

      if (list.length == 1 && controller.selectedTds.value == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.setSelectedTds(list.first);
        });
      }

      return SimpleSearchableDropdown<TdsItem>(
        labelText: 'Tds(%) *',
        items: list,
        value: controller.selectedTds.value,
        displayText: (tdsItem) => tdsItem.tds,
        onChanged: (tdsItem) {
          controller.setSelectedTds(tdsItem);
        },
        validator: (value) {
          if (value == null) {
            return 'Please select a Tds';
          }
          return null;
        },
      );
    });
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String labelText,
    bool readOnly = false,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters,
    TextInputType keyboardType = TextInputType.text,
    String? prefixText,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      enabled: !readOnly,
      validator: validator,
      inputFormatters: inputFormatters,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: labelText,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        prefixText: prefixText,
      ),
    );
  }

  Widget _buildBillingDateField() {
    return TextFormField(
      controller: controller.billingDateController,
      decoration: const InputDecoration(
        labelText: 'Billing Date *',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        suffixIcon: Icon(Icons.calendar_today),
      ),
      readOnly: true,
      onTap: () => _selectDate(Get.context!, controller.billingDateController),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Billing Date is required';
        }
        return null;
      },
    );
  }

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2022), lastDate: DateTime(2030));
    if (picked != null) {
      controller.text = DateFormat('dd/MM/yyyy').format(picked);
    }
  }

  Widget _buildBillToDropdown() {
    return Obx(() {
      final list = controller.billToList;
      final seen = <String>{};
      // final uniqueList = list.where((p) => seen.add(p.partyId)).toList();
      final uniqueList = list.where((p) {
        final key = '${p.partyId}_${p.partyName}';
        return seen.add(key);
      }).toList();

      if (list.length == 1 && controller.selectedBillToParty.value == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.setSelectedBillToParty(list.first);
        });
      }

      return SimpleSearchableDropdown<Party>(
        value: controller.selectedBillToParty.value,
        displayText: (party) => party.partyName,
        onChanged: (party) {
          if (party!.isPartySuspended) {
            CustomSnackBarHelper.snackBarErrorMsg(Get.context!, "Party is Suspended", ErrorType.isWarning, duration: 3);
          } else if (party.isPartyInActive) {
            CustomSnackBarHelper.snackBarErrorMsg(Get.context!, "Party is InActive", ErrorType.isWarning, duration: 3);
          }
          controller.setSelectedBillToParty(party);
        },
        validator: (value) {
          if (value == null) {
            return 'Please select a Bill To party';
          }
          return null;
        },
        labelText: 'Bill To *',
        items: uniqueList,
      );
    });
  }

  Widget _buildDeliveredToDropdown() {
    return Obx(() {
      final list = controller.deliveredToList;
      final seen = <String>{};
      final uniqueList = list.where((p) => seen.add(p.addressesId)).toList();

      if (list.length == 1 && controller.selectedDeliveredToParty.value == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.setSelectedDeliverToParty(list.first);
        });
      }

      return SimpleSearchableDropdown<Party>(
        value: controller.selectedDeliveredToParty.value,
        displayText: (party) => party.partyName,
        onChanged: (party) {
          controller.setSelectedDeliverToParty(party!);
        },
        validator: (value) {
          if (value == null) {
            return 'Please select a Deliver To party';
          }
          return null;
        },
        labelText: 'Delivered To *',
        items: uniqueList,
      );
    });
  }

  Widget _buildSalesPointDropdown() {
    return Obx(() {
      return SimpleSearchableDropdown<SalePoint>(
        labelText: 'Sales Point *',
        items: controller.salesPointList,
        value: controller.selectedSalesPoint.value,
        displayText: (item) => item.salePointName,
        onChanged: (value) {
          if (value != null) {
            controller.salesPointController.text = value.salePointId.toString();
            controller.selectedSalesPoint.value = value;
          } else {
            controller.salesPointController.text = '';
            controller.selectedSalesPoint.value = null;
          }
        },
        validator: (value) {
          if (value == null) {
            return 'Please select a Sales Point';
          }
          return null;
        },
      );
    });
  }

  Widget _buildSalesManSelector() {
    return Obx(() {
      final list = controller.salesManList;

      final seen = <String>{};
      final uniqueList = list.where((e) => seen.add(e.salesManId.toString())).toList();

      if (uniqueList.length == 1 && controller.selectedSalesManId.value == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.selectedSalesManId.value = uniqueList.first.salesManId.toString();
        });
      }

      final ids = uniqueList.map((e) => e.salesManId.toString()).toList();
      final selected = controller.selectedSalesManId.value;
      if (selected != null) {
        final matches = ids.where((id) => id == selected).length;
        if (matches != 1) {
          controller.selectedSalesManId.value = null;
        }
      }

      return SimpleSearchableDropdown<SalesMan>(
        labelText: 'Sales Man *',
        items: uniqueList,
        value: controller.selectedSalesManId.value != null
            ? uniqueList.firstWhereOrNull((man) => man.salesManId.toString() == controller.selectedSalesManId.value)
            : null,
        displayText: (item) => item.salesManName,
        onChanged: (value) {
          controller.selectedSalesManId.value = value?.salesManId.toString();
        },
        validator: (value) {
          if (value == null) {
            return 'Please select a Sales Man';
          }
          return null;
        },
      );
    });
  }

  Widget _buildVehicleDropdown() {
    return Obx(() {
      final list = controller.vehicleList;

      final seen = <String>{};
      final uniqueList = list.where((e) => seen.add(e.vehicleId.toString())).toList();

      if (uniqueList.length == 1 && controller.selectedVehicleId.value == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.selectedVehicleId.value = uniqueList.first.vehicleId.toString();
        });
      }

      final ids = uniqueList.map((e) => e.vehicleId.toString()).toList();
      final selected = controller.selectedVehicleId.value;
      if (selected != null) {
        final matches = ids.where((id) => id == selected).length;
        if (matches != 1) {
          controller.selectedVehicleId.value = null;
        }
      }

      return SimpleSearchableDropdown<Vehicle>(
        labelText: 'Vehicle *',
        items: uniqueList,
        value: controller.selectedVehicleId.value != null
            ? uniqueList.firstWhereOrNull((vehicle) => vehicle.vehicleId.toString() == controller.selectedVehicleId.value)
            : null,
        displayText: (item) => item.vehicleName,
        onChanged: (value) {
          controller.selectedVehicleId.value = value?.vehicleId.toString();
        },
        validator: (value) {
          if (value == null) {
            return 'Please select a Vehicle';
          }
          return null;
        },
      );
    });
  }

  Widget _buildRemarksField() {
    return TextFormField(
      controller: controller.remarksController,
      decoration: const InputDecoration(
        labelText: 'Remarks',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      maxLines: 3,
    );
  }

  Widget _buildFinalAmountSection(InvoiceResponse invoice) {
    return Obx(() {
      if (controller.cartItems.isEmpty) {
        return const SizedBox.shrink();
      }

      final subtotal = controller.cartItems.fold<double>(0.0, (sum, item) => sum + (item.salesPrice * item.totalQty));

      final totalTax = invoice.type
          ? controller.cartItems.fold<double>(0.0, (sum, item) {
              final taxRate = double.tryParse(item.tax) ?? 0.0;
              final itemTotal = item.salesPrice * item.totalQty;
              return sum + (itemTotal * taxRate / 100);
            })
          : 0.0;

      final totalDiscount = controller.cartItems.fold<double>(0.0, (sum, item) => sum + item.discount);
      //
      // final grandTotal =
      //     subtotal +
      //     totalTax -
      //     totalDiscount +
      //     controller.sundryExpensesList.fold<double>(0.0, (sum, element) {
      //       if (element.sundryType?.sundryType == "SUB") {
      //         return sum;
      //       } else {
      //         final amount = double.tryParse(element.amount ?? "0.0") ?? 0.0;
      //         final tax = double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0;
      //         final totalWithTax = amount + (amount * tax / 100);
      //         return sum + totalWithTax;
      //       }
      //     });
      final grandTotal =
          (controller.cartItems.fold<double>(0.0, (sum, item) => sum + controller.lineTotalWithTax(item)) +
          controller.sundryExpensesList.fold<double>(0.0, (sum, element) {
            if (element.sundryType?.sundryType == "SUB") {
              return sum;
            } else {
              final amount = double.tryParse(element.amount ?? "0.0") ?? 0.0;
              final tax = double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0;
              final totalWithTax = amount + (amount * tax / 100);
              return sum + totalWithTax;
            }
          }));
      controller.grandAmount = grandTotal;

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 8.0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.primaryColor.shade50, borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.add_shopping_cart, color: AppColors.primaryColor, size: 20),
                      ),
                      const SizedBox(width: 8),
                      const Text('Amount Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (controller.sundryExpensesList.isNotEmpty)
                    Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(flex: 4, child: _buildHeaderCell('Sundry Type')),
                            Expanded(flex: 2, child: _buildHeaderCell('Tax')),
                            Expanded(flex: 2, child: _buildHeaderCell('Amount')),
                            Expanded(flex: 2, child: _buildHeaderCell('Total')),
                            Expanded(flex: 2, child: _buildHeaderCell('Actions')),
                          ],
                        ),
                        Column(
                          children: controller.sundryExpensesList.map((element) {
                            return Container(
                              decoration: BoxDecoration(
                                border: Border(bottom: BorderSide(color: Colors.grey[400]!, width: 0.5)),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8.0),
                                child: Row(
                                  children: [
                                    Expanded(flex: 4, child: valueCell(element.sundryType?.accountType ?? "")),
                                    Expanded(
                                      flex: 2,
                                      child: Builder(
                                        builder: (context) {
                                          final taxValue = element.tax?.tax;
                                          final displayText = (taxValue == null || taxValue == 'NA') ? (taxValue ?? 'NA') : '$taxValue%';
                                          return valueCell(displayText);
                                        },
                                      ),
                                    ),
                                    Expanded(flex: 2, child: valueCell('₹${element.amount ?? "0"}')),
                                    Expanded(
                                      flex: 2,
                                      child: valueCell(
                                        '₹${(((double.tryParse(element.amount ?? "0.0") ?? 0.0) * (double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0) / 100) + (double.tryParse(element.amount ?? "0.0") ?? 0.0)).toStringAsFixed(2)}',
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          GestureDetector(
                                            onTap: () => _editSundry(element),
                                            child: const Icon(Icons.edit_outlined, color: Colors.green, size: 20),
                                          ),
                                          const SizedBox(width: 5),
                                          GestureDetector(
                                            onTap: () {
                                              showDialog(
                                                context: context,
                                                builder: (BuildContext context) {
                                                  return AlertDialog(
                                                    title: const Text('Remove Item'),
                                                    content: Text('Are you sure you want to remove this Sundry?'),
                                                    actions: [
                                                      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                                                      TextButton(
                                                        onPressed: () async {
                                                          _cancelSundry();
                                                          Navigator.of(context).pop(true);
                                                          controller.sundryExpensesList.removeWhere((item) => item == element);
                                                          if (element.costingInvoiceExpensesId!.toInt() != 0) {
                                                            controller.deleteSundry(element.costingInvoiceExpensesId!.toInt());
                                                          }
                                                          _addDiscount();
                                                        },
                                                        child: const Text('Remove'),
                                                      ),
                                                    ],
                                                  );
                                                },
                                              );
                                            },
                                            child: const Icon(Icons.delete_outlined, color: Colors.red, size: 20),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colors.grey[400]!, width: 0.5)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              children: [
                                Expanded(flex: 4, child: titleValueCell("Total:")),
                                Expanded(flex: 2, child: valueCell(' ')),
                                Expanded(
                                  flex: 2,
                                  child: titleValueCell(
                                    '₹${controller.sundryExpensesList.fold<double>(0.0, (sum, item) {
                                      if (item.sundryType?.sundryType == "SUB") {
                                        return sum;
                                      } else {
                                        final amount = double.tryParse(item.amount ?? "0.0") ?? 0.0;
                                        return sum + amount;
                                      }
                                    }).toStringAsFixed(2)}',
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: titleValueCell(
                                    '₹${controller.sundryExpensesList.fold<double>(0.0, (sum, element) {
                                      if (element.sundryType?.sundryType == "SUB") {
                                        return sum;
                                      } else {
                                        final amount = double.tryParse(element.amount ?? "0.0") ?? 0.0;
                                        final tax = double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0;
                                        final totalWithTax = amount + (amount * tax / 100);
                                        return sum + totalWithTax;
                                      }
                                    }).toStringAsFixed(2)}',
                                  ),
                                ),
                                Expanded(flex: 2, child: valueCell("")),
                              ],
                            ),
                          ),
                        ),
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(vertical: 8.0),
                        //   child: Row(
                        //     children: [
                        //       Expanded(flex: 4, child: titleValueCell('Grand Total:')),
                        //       Expanded(flex: 2, child: valueCell('')),
                        //       Expanded(flex: 2, child: valueCell('')),
                        //       Expanded(
                        //         flex: 2,
                        //         child: titleValueCell(
                        //           '₹' +
                        //               (controller.cartItems.fold<double>(0.0, (sum, item) => sum + controller.lineTotalWithTax(item)) +
                        //                       controller.sundryExpensesList.fold<double>(0.0, (sum, element) {
                        //                         if (element.sundryType?.sundryType == "SUB") {
                        //                           return sum;
                        //                         } else {
                        //                           final amount = double.tryParse(element.amount ?? "0.0") ?? 0.0;
                        //                           final tax = double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0;
                        //                           final totalWithTax = amount + (amount * tax / 100);
                        //                           return sum + totalWithTax;
                        //                         }
                        //                       }))
                        //                   .toStringAsFixed(2),
                        //           isGrandTotal: true,
                        //         ),
                        //       ),
                        //       Expanded(flex: 2, child: valueCell('')),
                        //     ],
                        //   ),
                        // ),
                      ],
                    ),

                  // Row(
                  //   children: [
                  //     Icon(Icons.wallet_outlined, color: Colors.green[700], size: 18),
                  //     const SizedBox(width: 8),
                  //     Text(
                  //       'Final Amount',
                  //       style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green[700]),
                  //     ),
                  //   ],
                  // ),
                  // const SizedBox(height: 12),
                  // _amountRow("Subtotal", subtotal),
                  // if (invoice.type) _amountRow("Item Tax", totalTax, highlight: true),
                  // if (invoice.type) _amountRow("Discount", totalDiscount, highlight: true),
                ],
              ),
            ),
          ),
          _amountRow(invoice.type ? "Grand Total" : "Total", grandTotal, highlight: true, big: true),
          const SizedBox(height: 12),
        ],
      );
    });
  }

  Widget _amountRow(String label, double value, {bool highlight = false, bool big = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryColor.shade50, AppColors.primaryColor.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryColor.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.primaryColor.shade100, borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.wallet_outlined, color: AppColors.primaryColor.shade700, size: 20),
                ),
                const SizedBox(width: 12),
                  Text(
                    label,
                  style: TextStyle(
                    fontSize: big ? 16 : 14,
                    fontWeight: highlight || big ? FontWeight.bold : FontWeight.normal,
                    color: highlight ? AppColors.primaryColor.shade700 : Colors.black,
                  ),
                ),
              ],
            ),
            Text(
              "₹${value.toStringAsFixed(2)}",
              style: TextStyle(
                fontSize: big ? 18 : 14,
                fontWeight: highlight || big ? FontWeight.bold : FontWeight.normal,
                color: highlight ? AppColors.primaryColor.shade700 : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceHeader(InvoiceResponse invoice) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 8.0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primaryColor.shade600, AppColors.primaryColor.shade800],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.receipt_long, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    PreferenceUtils.getUnitName(),
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text('Date: ${invoice.invoiceDate}', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Text(
                invoice.type ? 'TAXABLE' : 'NON-TAXABLE',
                style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItemsCard(InvoiceResponse invoice, NumberFormat currency) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 8.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200, width: 1.5),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.primaryColor.shade50, borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.shopping_cart_outlined, color: AppColors.primaryColor, size: 20),
                      ),
                      const SizedBox(width: 8),
                      const Text('Cart Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primaryColor, width: 1.5),
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.transparent,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shopping_bag_outlined, size: 14, color: AppColors.primaryColor),
                        const SizedBox(width: 4),
                        Text(
                          '${invoice.invoiceItems.length} items',
                          style: const TextStyle(fontSize: 12, color: AppColors.primaryColor, fontWeight: FontWeight.w600, letterSpacing: 0.2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: invoice.invoiceItems.isEmpty
                  ? _buildEmptyState()
                  : Column(
                      children: [
                        ...invoice.invoiceItems.map((item) => _buildCartItem(item, currency)),
                        if (controller.cartItems.isNotEmpty) ...[_buildTotalSummary(invoice, currency)],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(Icons.shopping_cart_outlined, size: 48, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text('No items found', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildCartItem(dynamic item, NumberFormat currency) {
    final total = item.price * item.qty;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("${item.itemName} (${item.count})", style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 4),
                Text("Origin: ${item.originName}", style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(currency.format(item.price), style: TextStyle(color: Colors.grey[700], fontSize: 13)),
              Text('x ${item.qty} ${item.uom}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                currency.format(total),
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryColor, fontSize: 15),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotalSummary(InvoiceResponse invoice, NumberFormat currency) {
    final total = invoice.invoiceItems.fold(0.0, (sum, i) => sum + (i.price * i.qty));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryColor.shade50, AppColors.primaryColor.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryColor.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppColors.primaryColor.shade100, borderRadius: BorderRadius.circular(8)),
            child: Icon(Icons.wallet_outlined, color: AppColors.primaryColor.shade700, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Subtotal',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryColor.shade800),
            ),
          ),
          Text(
            currency.format(total),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryColor.shade800),
          ),
        ],
      ),
    );
  }

  Widget _buildBillingDetailsCard(InvoiceResponse invoice) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 8.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200, width: 1.5),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.primaryColor.shade50, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.person_outline, color: AppColors.primaryColor, size: 20),
                  ),
                  const SizedBox(width: 8),
                  const Text('Billing Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildInfoRow('Billing Date', invoice.invoiceDate, Icons.calendar_today),
                  _buildInfoRow('Bill Name', invoice.billedToName, Icons.person),
                  _buildInfoRow('Delivered To', invoice.billedToName, Icons.local_shipping),
                  if (invoice.remarks.isNotEmpty) ...[_buildInfoRow('Remarks', invoice.remarks, Icons.note)],
                  _buildInfoRow('Sales point', invoice.salePointName, Icons.location_on),
                  _buildInfoRow('Sales man', invoice.salesManName, Icons.person),
                  _buildInfoRow('Vehicle no', invoice.vehicleNo, Icons.directions_car_filled),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, {Color? valueColor}) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: Text(
                value,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: valueColor ?? Colors.black87),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  //
  // Widget _buildTableHeader(String title) {
  //   return Text(
  //     title,
  //     textAlign: TextAlign.center,
  //     style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
  //   );
  // }
  //
  // Widget _buildSundryRow(dynamic element) {
  //   final amount = double.tryParse(element.amount ?? "0.0") ?? 0.0;
  //   final taxRate = double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0;
  //   final totalWithTax = amount + (amount * taxRate / 100);
  //
  //   return Container(
  //     padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
  //     decoration: BoxDecoration(
  //       border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
  //     ),
  //     child: Row(
  //       children: [
  //         Expanded(flex: 4, child: _buildTableCell(element.sundryType?.accountType ?? "")),
  //         Expanded(
  //           flex: 2,
  //           child: _buildTableCell(
  //             (element.tax?.tax == null || element.tax?.tax == 'NA')
  //                 ? 'NA'
  //                 : '${element.tax?.tax}%',
  //           ),
  //         ),
  //         Expanded(flex: 2, child: _buildTableCell('₹${amount.toStringAsFixed(2)}')),
  //         Expanded(flex: 2, child: _buildTableCell('₹${totalWithTax.toStringAsFixed(2)}')),
  //       ],
  //     ),
  //   );
  // }
  //
  // Widget _buildSundryTotalRow() {
  //   final totalAmount = controller.sundryExpensesList.fold<double>(0.0, (sum, item) {
  //     if (item.sundryType?.sundryType == "SUB") return sum;
  //     return sum + (double.tryParse(item.amount ?? "0.0") ?? 0.0);
  //   });
  //
  //   final totalWithTax = controller.sundryExpensesList.fold<double>(0.0, (sum, element) {
  //     if (element.sundryType?.sundryType == "SUB") return sum;
  //     final amount = double.tryParse(element.amount ?? "0.0") ?? 0.0;
  //     final tax = double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0;
  //     return sum + amount + (amount * tax / 100);
  //   });
  //
  //   return Container(
  //     padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
  //     decoration: BoxDecoration(color: Colors.blue[50]),
  //     child: Row(
  //       children: [
  //         const Expanded(
  //           flex: 4,
  //           child: Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
  //         ),
  //         const Expanded(flex: 2, child: Text('')),
  //         Expanded(
  //           flex: 2,
  //           child: Text(
  //             '₹${totalAmount.toStringAsFixed(2)}',
  //             textAlign: TextAlign.center,
  //             style: const TextStyle(fontWeight: FontWeight.bold),
  //           ),
  //         ),
  //         Expanded(
  //           flex: 2,
  //           child: Text(
  //             '₹${totalWithTax.toStringAsFixed(2)}',
  //             textAlign: TextAlign.center,
  //             style: const TextStyle(fontWeight: FontWeight.bold),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildTableCell(String text) {
  //   return Text(
  //     text,
  //     textAlign: TextAlign.center,
  //     style: const TextStyle(fontSize: 12),
  //     overflow: TextOverflow.ellipsis,
  //   );
  // }

  Widget valueCell(String title, {bool isGrandTotal = false}) {
    return Text(
      title,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontWeight: isGrandTotal ? FontWeight.w700 : FontWeight.w600,
        fontSize: isGrandTotal ? 13 : 12,
        color: isGrandTotal ? AppColors.primaryColor.shade700 : null,
      ),
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    );
  }

  void _editSundry(SundryExpensesModel element) {
    final index = controller.sundryExpensesList.indexOf(element);
    controller.editingSundryIndex.value = index;

    controller.selectedSundryItem.value = element.sundryType;
    controller.amountController.text = element.amount ?? '';
    controller.selectedTax.value = element.tax;
    controller.expenseLedgerController.text = element.expenseLeger ?? '';
    controller.hsnSacCodeController.text = element.hsn_sac ?? '';
    controller.selectedTds.value = element.tds;
    controller.isEditSundry(true);
    controller.tampCostingInvoiceExpensesId = element.costingInvoiceExpensesId ?? 0;
  }

  Future<void> _saveSalesInvoice() async {
    if (!controller.formKey.currentState!.validate()) {
      CustomSnackBarHelper.snackBarErrorMsg(Get.context!, 'Please fill all the required field.', ErrorType.isWarning);
      return;
    }
    if (controller.selectedBillToParty.value == null) {
      CustomSnackBarHelper.snackBarErrorMsg(Get.context!, 'Please select "Bill To" party.', ErrorType.isWarning);
      return;
    }
    if (controller.selectedDeliveredToParty.value == null) {
      CustomSnackBarHelper.snackBarErrorMsg(Get.context!, 'Please select "Delivered To" party.', ErrorType.isWarning);
      return;
    }
    if (controller.salesPointController.text.isEmpty) {
      CustomSnackBarHelper.snackBarErrorMsg(Get.context!, 'Please select "Sales Point".', ErrorType.isWarning);
      return;
    }
    if (controller.cartItems.isEmpty) {
      CustomSnackBarHelper.snackBarErrorMsg(Get.context!, 'Cart is empty. Please add items to save the invoice.', ErrorType.isWarning);
      return;
    }

    await controller.updateSalesInvoice();
    if (mounted) {
      // Get.back();
    }
  }

  Future<void> _addSundry(bool edit, SundryItem? value) async {
    if (!controller.sundryFormKey.currentState!.validate()) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please fill all the required field.', backgroundColor: Colors.red);
      return;
    }
    if (double.parse(controller.amountController.text) <= 0) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Amount must be greater than 0.', backgroundColor: Colors.red);
      return;
    }
    if (edit) {
      controller.sundryExpensesList.removeWhere((element) => element.sundryType == value);
    }
    controller.sundryExpensesList.add(
      SundryExpensesModel(
        costingInvoiceExpensesId: controller.tampCostingInvoiceExpensesId,
        amount: controller.amountController.text,
        expenseLeger: controller.expenseLedgerController.text,
        hsn_sac: controller.hsnSacCodeController.text,
        sundryType: controller.selectedSundryItem.value,
        tax: controller.selectedTax.value,
        tds: controller.selectedTds.value,
        isAdd: !edit,
        isEdit: edit,
      ),
    );
    _cancelSundry();
    _addDiscount();
    controller.tampCostingInvoiceExpensesId = 0;
  }

  Future<void> _cancelSundry() async {
    controller.selectedSundryItem.value = null;
    controller.sundryFormKey.currentState?.reset();
    controller.amountController.clear();
    controller.selectedTax.value = null;
    controller.expenseLedgerController.clear();
    controller.hsnSacCodeController.clear();
    controller.selectedTds.value = null;
    controller.isEditSundry(false);
  }

  void _addDiscount() {
    if (controller.sundryExpensesList.isEmpty) {
      for (var element in controller.cartItems) {
        element.discount = 0.0;
      }
      controller.cartItems.refresh();
      return;
    }

    double totalAmount = controller.cartItems
        .map((element) => element.totalQty * element.salesPrice)
        .fold(0.0, (previousValue, element) => previousValue + element);

    final totalDiscountAmount = controller.sundryExpensesList
        .map((element) {
          if (element.sundryType!.sundryType == "SUB") {
            return double.tryParse(element.amount ?? "0") ?? 0.0;
          }
          return 0.0;
        })
        .fold(0.0, (previousValue, element) => previousValue + (element));
    final discountRatio = totalDiscountAmount / totalAmount;

    for (int i = 0; i < controller.cartItems.length; i++) {
      final element = controller.cartItems[i];
      double applyDiscount = discountRatio * (element.totalQty * element.salesPrice);
      controller.cartItems[i].discount = applyDiscount;
    }

    controller.cartItems.refresh();
  }
}

Widget titleValueCell(String title, {bool isGrandTotal = false}) {
  return Text(
    title,
    textAlign: TextAlign.center,
    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black),
    overflow: TextOverflow.ellipsis,
    maxLines: 1,
  );
}

Widget _buildHeaderCell(String title) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(
      title,
      textAlign: TextAlign.center,
      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Colors.grey[700]),
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:suri_agro_fresh/model/TaxResponse.dart';
import 'package:suri_agro_fresh/model/party_response_model.dart';
import 'package:suri_agro_fresh/model/sundry_response.dart';
import 'package:suri_agro_fresh/model/tds_response.dart';
import 'package:suri_agro_fresh/utils/custom_snackbar.dart';
import 'package:suri_agro_fresh/utils/preference_utils.dart';

import '../controller/sales_invoice_controller.dart';
import '../model/cart_item_model.dart';
import '../model/sundry_expenses_model.dart';
import '../utils/app_color.dart';
import '../utils/custom_appbar.dart';
import '../utils/custom_dropdown.dart';
import '../utils/utils.dart';

class SalesInvoiceScreen2 extends StatefulWidget {
  const SalesInvoiceScreen2({super.key});

  @override
  State<SalesInvoiceScreen2> createState() => _SalesInvoiceScreen2State();
}

class _SalesInvoiceScreen2State extends State<SalesInvoiceScreen2> {
  final controller = Get.put(SalesInvoiceController());

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.initialize2();
    });
    super.initState();
  }

  @override
  void dispose() {
    _cancelSundry();
    Get.delete<SalesInvoiceController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      right: false,
      left: false,
      child: Scaffold(
        appBar: customAppBar(title: 'Sales Invoice', showCart: false),
        body: Stack(
          children: [
            Form(
              key: controller.formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() => _buildHeaderSection()),
                    const SizedBox(height: 20),
                    Obx(() => _buildCartItemsSection()),
                    const SizedBox(height: 20),
                    _buildBillingDetailsSection(),
                    const SizedBox(height: 20),
                    Obx(() => _buildSundryExpenses()),
                    const SizedBox(height: 20),
                    _buildFinalAmountSection(),
                    const SizedBox(height: 20),
                    _buildTaxSection(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            Obx(
              () => controller.isLoading.value
                  ? Container(
                      color: Colors.black.withOpacity(0.5),
                      child: const Center(child: CircularProgressIndicator()),
                    )
                  : Container(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.grey.withAlpha(100), blurRadius: 10)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Basic Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildUnitField(),
            const SizedBox(height: 16),
            _buildPartyFilterDropdown(),
            // if (controller.isTaxableProduct.value)
            //   Row(
            //     children: [
            //       Checkbox(
            //         value: true,
            //         onChanged: (value) {},
            //         activeColor: Color(0xFF7CB342),
            //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            //         materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            //       ),
            //       Text("Taxable", style: TextStyle(color: Colors.black, fontSize: 12)),
            //     ],
            //   ),
            if (controller.cartItems.isNotEmpty)
              Row(
                children: [
                  Checkbox(
                    value: controller.isTaxableProduct.value,
                    onChanged: null,
                    // Read-only
                    activeColor: Color(0xFF7CB342),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  Text(
                    controller.isTaxableProduct.value ? "Taxable Products" : "Non-Taxable Products",
                    style: TextStyle(
                      color: controller.isTaxableProduct.value ? Colors.green[700] : Colors.grey[600],
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  // Widget _buildPartyFilterDropdown() {
  //   return Obx(() {
  //     final list = controller.selectedBillToList;
  //     final seen = <String>{};
  //     final uniqueList = list.where((p) => seen.add(p.partyId)).toList();
  //
  //     if (list.length == 1 && controller.selectedBillToParty.value == null) {
  //       WidgetsBinding.instance.addPostFrameCallback((_) {
  //         controller.setSelectedBillToParty(list.first);
  //       });
  //     }
  //
  //     return SimpleSearchableDropdown<Party>(
  //       labelText: 'Select Party (Bill To) *',
  //       items: uniqueList,
  //       value: controller.selectedBillToParty.value,
  //       displayText: (party) => party.partyName,
  //       onChanged: (party) {
  //         controller.setSelectedBillToParty(party);
  //       },
  //       validator: (value) {
  //         if (value == null) {
  //           return 'Please select a Bill To party';
  //         }
  //         return null;
  //       },
  //     );
  //   });
  // }

  Widget _buildPartyFilterDropdown() {
    return Obx(() {
      final list = controller.selectedBillToList;
      final seen = <String>{};
      // final uniqueList = list.where((p) => seen.add(p.partyId)).toList();

      final uniqueList = list.where((p) {
        final key = '${p.partyId}-${p.partyName}';
        return seen.add(key);
      }).toList();

      if (list.length == 1 && controller.selectedBillToParty.value == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.setSelectedBillToParty(list.first);
        });
      }

      return SimpleSearchableDropdown<Party>(
        labelText: 'Select Party (Bill To) *',
        items: uniqueList,
        value: controller.selectedBillToParty.value,
        displayText: (party) => party.partyName,
        onChanged: (party) {
          _handleBillToPartyChange(party);
        },
        validator: (value) {
          if (value == null) {
            return 'Please select a Bill To party';
          }
          return null;
        },
      );
    });
  }

  void _handleBillToPartyChange(Party? newParty) {
    // If no sundry items, change directly
    if (controller.sundryExpensesList.isEmpty) {
      controller.setSelectedBillToParty(newParty);
      return;
    }

    // If same party selected, do nothing
    if (controller.selectedBillToParty.value?.partyId == newParty?.partyId) {
      return;
    }

    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Change Bill To Party?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('You have added sundry expenses for the current party.'),
              const SizedBox(height: 8),
              Text(
                'Changing the Bill To party will remove all ${controller.sundryExpensesList.length} sundry expense(s).',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Do you want to continue?'),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                controller.setSelectedBillToParty(newParty);
                CustomSnackBarHelper.snackBarErrorMsg(context, 'Bill To party changed. Sundry expenses cleared.', ErrorType.isSuccess);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Change & Clear'),
            ),
          ],
        );
      },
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

  Widget _buildCartItemsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.grey.withAlpha(100), blurRadius: 10)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.shopping_cart_outlined, color: AppColors.primaryColor),
                const SizedBox(width: 8),
                const Text('Cart Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Spacer(),
                if (controller.cartItems.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: getColorWithOpacity(AppColors.primaryColor, 0.1), borderRadius: BorderRadius.circular(4)),
                    child: Text(
                      '${controller.cartItems.length} items',
                      style: TextStyle(color: AppColors.primaryColor, fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (controller.selectedBillToParty.value == null)
              Container(
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.info_outlined, color: Colors.orange[600]),
                      Text('Please select a party to view items', style: TextStyle(color: Colors.orange[700])),
                    ],
                  ),
                ),
              )
            else if (controller.cartItems.isEmpty)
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
                      Text('No items in cart for this party', style: TextStyle(color: Colors.grey[600])),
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
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    width: 200,
                                    child: Text("${item.name}(${item.count})", style: const TextStyle(fontWeight: FontWeight.w600)),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(color: AppColors.primaryColor.shade50, borderRadius: BorderRadius.circular(4)),
                                  child: Text(
                                    item.originName,
                                    style: TextStyle(color: AppColors.primaryColor, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 4),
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
                                Expanded(flex: 3, child: _buildQuantityInput(item)),
                                const SizedBox(width: 8),
                                Expanded(flex: 4, child: _buildPriceInput(item)),
                                const SizedBox(width: 8),
                                Text(
                                  '=',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    children: [
                                      if (item.discount != 0.0)
                                        Text(
                                          "(-₹${item.discount.toStringAsFixed(2)})",
                                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 12),
                                        ),
                                      Text(
                                        '₹${(controller.lineTotalWithTax(item)).toStringAsFixed(2)}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Divider(),
                          ],
                        );
                      }).toList(),
                    );
                  } else {
                    return ConstrainedBox(
                      constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width),
                      child: DataTable(
                        headingRowColor: WidgetStateColor.resolveWith((_) => Colors.grey[100]!),
                        columnSpacing: 12,
                        dataRowHeight: 65,
                        headingRowHeight: 60,
                        columns: const [
                          DataColumn(label: Text('Item')),
                          DataColumn(label: Text('Origin')),
                          DataColumn(label: Text('Count')),
                          DataColumn(label: Text('Qty')),
                          DataColumn(label: Text('Price')),
                          DataColumn(label: Text('UOM')),
                          DataColumn(label: Text('Total')),
                          DataColumn(label: Text('Actions')),
                        ],
                        rows: controller.cartItems.map((item) {
                          return DataRow(
                            cells: [
                              DataCell(Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(4)),
                                  child: Text(item.originName, style: TextStyle(color: Colors.blue[700], fontSize: 10)),
                                ),
                              ),
                              DataCell(SizedBox(width: 80, child: Text(item.count))),
                              DataCell(SizedBox(width: 80, child: _buildQuantityInput(item))),
                              DataCell(ConstrainedBox(constraints: const BoxConstraints(minWidth: 100, maxWidth: 150), child: _buildPriceInput(item))),
                              DataCell(Text(item.uom)),
                              DataCell(
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (item.discount != 0.0)
                                      Text(
                                        "(-₹${item.discount.toStringAsFixed(2)})",
                                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 12),
                                      ),
                                    Text(
                                      '₹${(controller.lineTotalWithTax(item)).toStringAsFixed(2)}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                                    ),
                                  ],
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
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green[200]!),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.wallet_outlined, color: Colors.green[700], size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'Total',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green[700]),
                        ),
                      ],
                    ),
                    Text(
                      'Qty: ${controller.cartItems.fold<int>(0, (sum, item) => controller.cartItems.fold<int>(0, (sum, item) => sum + item.totalQty))}',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green[700]),
                    ),
                    Text(
                      '₹${controller.cartItems.fold<double>(0.0, (sum, item) => sum + controller.lineTotalWithTax(item)).toStringAsFixed(2)}',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green[700]),
                    ),

                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityInput(CartItem item) {
    return TextFormField(
      controller: controller.qtyControllers[item.cartEntryId],
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      maxLength: 5,
      decoration: InputDecoration(
        counterText: "",
        hint: Text(item.uom),
        label: Text(item.uom),
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        isDense: true,
      ),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(7),
      ],
      onChanged: (value) {
        final newQty = int.tryParse(value);
        if (newQty != null) {
          controller.updateCartItemQuantity(item, newQty);
          controller.cartItems.refresh();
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
        counterText: "",
        hint: const Text(" Price"),
        labelText: "Price (₹) • Tax: ${item.tax}%",
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        isDense: true,
        prefixText: '₹',
      ),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
      maxLength: 7,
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

  // void _showDeleteItemConfirmationDialog(BuildContext context, CartItem item) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         title: const Text('Remove Item'),
  //         content: Text('Are you sure you want to remove "${item.name}(${item.count})" from the cart?'),
  //         actions: [
  //           TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
  //           TextButton(
  //             onPressed: () async {
  //               await controller.removeCartItem(item);
  //               if (context.mounted) {
  //                 controller.clearSundryExpenses();
  //                 await controller.addPartyToBillToList();
  //                 if (controller.selectedBillToParty.value != null) {
  //                   controller.setSelectedBillToParty(controller.selectedBillToParty.value);
  //                 } else {
  //                   controller.setSelectedBillToParty(controller.selectedBillToList.first);
  //                 }
  //
  //                 Navigator.of(context).pop();
  //                 CustomSnackBarHelper.snackBarErrorMsg(context, 'Item removed successfully!', ErrorType.isSuccess);
  //               }
  //             },
  //             child: const Text('Remove'),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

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
                final deletedPartyId = item.billToID;

                // Remove the item
                await controller.removeCartItem(item);

                // Clear sundry expenses
                controller.clearSundryExpenses();

                // Rebuild the party list based on remaining cart items
                await controller.addPartyToBillToList();

                if (context.mounted) {
                  Navigator.of(context).pop();

                  // Check if the deleted item's party still has items
                  final partyStillHasItems = controller.selectedBillToList.any((party) => party.partyId == deletedPartyId);

                  if (!partyStillHasItems) {
                    // Party was removed from list, select a new one
                    if (controller.selectedBillToList.isNotEmpty) {
                      controller.setSelectedBillToParty(controller.selectedBillToList.first);
                      CustomSnackBarHelper.snackBarErrorMsg(
                        context,
                        'Item removed. No items left for this party. Switched to ${controller.selectedBillToList.first.partyName}.',
                        ErrorType.isSuccess,
                      );
                    } else {
                      // No parties left in cart
                      controller.selectedBillToParty.value = null;
                      CustomSnackBarHelper.snackBarErrorMsg(context, 'Item removed. Cart is now empty.', ErrorType.isSuccess);
                    }
                  } else {
                    // Party still has items, keep the selection
                    controller.setSelectedBillToParty(controller.selectedBillToList.firstWhere((party) => party.partyId == deletedPartyId));
                    CustomSnackBarHelper.snackBarErrorMsg(context, 'Item removed successfully!', ErrorType.isSuccess);
                  }
                }
              },
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTaxSection() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: controller.isSaving.value ? null : () => _clearForm(),
            icon: const Icon(Icons.clear),
            label: const Text('Clear'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: controller.isSaving.value ? null : () => _saveSalesInvoice(),
            icon: controller.isSaving.value
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.save),
            label: Text(controller.isSaving.value ? 'Saving...' : 'Save'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: const Color(0xFF7CB342),
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBillingDetailsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.grey.withAlpha(100), blurRadius: 10)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Billing Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.grey.withAlpha(100), blurRadius: 10)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sundry Expenses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (controller.cartItems.isEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outlined, color: Colors.orange[600]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('Add cart items to enable sundry expenses', style: TextStyle(color: Colors.orange[700], fontSize: 12)),
                    ),
                  ],
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  return Obx(
                    () => Form(
                      key: controller.sundryFormKey,
                      child: Column(
                        children: [
                          _buildSundryTypeDropdown(),
                          const SizedBox(height: 16),
                          _buildAmountField(
                            controller: controller.amountController,
                            labelText: "Amount *",
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please Enter Amount.";
                              }
                              return null;
                            },
                            readOnly: controller.selectedSundryItem.value?.sundryRateType != "OP",
                          ),
                          const SizedBox(height: 16),
                          if (controller.isTaxableProduct.value && controller.selectedSundryItem.value?.sundryType != "SUB") ...[
                            _buildTaxDropdown(),
                            const SizedBox(height: 16),
                          ],
                          if (controller.isTaxableProduct.value && controller.selectedSundryItem.value?.sundryType != "SUB") ...[
                            _buildHSNField(
                              controller: controller.hsnSacCodeController,
                              labelText: controller.isTaxableProduct.value ? "HSN/SAC Code *" : "HSN/SAC Code",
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
                              Expanded(
                                child: InkWell(
                                  onTap: controller.isSaving.value ? null : () => _cancelSundry(),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: Colors.black),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(10.0),
                                      child: Text(
                                        'Cancel',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    _addSundry(controller.isEditSundry.value ? true : false, controller.selectedSundryItem.value);
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF7CB342),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: Color(0xFF7CB342)),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(10.0),
                                      child: Text(
                                        textAlign: TextAlign.center,
                                        controller.isEditSundry.value ? 'Save Changes' : 'Add',
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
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
      final uniqueList = list.where((p) => seen.add(p.partyId)).toList();

      if (list.length == 1 && controller.selectedBillToParty.value == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.setSelectedBillToParty(list.first);
        });
      }

      return SimpleSearchableDropdown<Party>(
        labelText: 'Bill To *',
        items: uniqueList,
        enabled: false,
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
        displayText: (sundryItem) => sundryItem.tax,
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
        onChanged: (taxItem) {
          controller.setSelectedTds(taxItem);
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

  Widget _buildAmountField({required TextEditingController controller, required String labelText, bool readOnly = false, dynamic validator}) {
    return TextFormField(
      controller: controller,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
      decoration: InputDecoration(labelText: labelText, border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
      readOnly: readOnly,
      keyboardType: TextInputType.number,
      enabled: readOnly ? false : true,
      validator: validator,
    );
  }

  Widget _buildHSNField({required TextEditingController controller, required String labelText, bool readOnly = false, dynamic validator}) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: labelText, border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
      readOnly: readOnly,
      enabled: readOnly ? false : true,
      validator: validator,
    );
  }

  Widget _buildDeliveredToDropdown() {
    return Obx(() {
      final list = controller.deliveredToList;

      if (list.length == 1 && controller.selectedDeliveredToParty.value == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.selectedDeliveredToParty.value = list.first;
        });
      }

      return SimpleSearchableDropdown<Party>(
        labelText: 'Delivered To *',
        items: list,
        value: controller.selectedDeliveredToParty.value,
        displayText: (party) => party.partyName,
        onChanged: (value) {
          controller.selectedDeliveredToParty.value = value;
        },
        validator: (value) {
          if (value == null) {
            return 'Please select a Delivered To party';
          }
          return null;
        },
      );
    });
  }

  Widget _buildSalesPointDropdown() {
    return Obx(() {
      final list = controller.salesPointList;

      if (list.length == 1 && controller.selectedSalesPointId.value == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.selectedSalesPointId.value = list.first.salePointId.toString();
        });
      }

      return SimpleSearchableDropdown<String>(
        labelText: 'Sales Point *',
        items: list.map((item) => item.salePointId.toString()).toList(),
        value: controller.selectedSalesPointId.value,
        displayText: (id) {
          final item = list.firstWhere((e) => e.salePointId.toString() == id);
          return item.salePointName;
        },
        onChanged: (value) => controller.selectedSalesPointId.value = value,
        validator: (value) {
          if (value == null || value.isEmpty) {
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

      return SimpleSearchableDropdown<String>(
        labelText: 'Sales Man *',
        items: uniqueList.map((item) => item.salesManId.toString()).toList(),
        value: controller.selectedSalesManId.value,
        displayText: (id) {
          final item = uniqueList.firstWhere((e) => e.salesManId.toString() == id);
          return item.salesManName;
        },
        onChanged: (value) => controller.selectedSalesManId.value = value,
        validator: (value) {
          if (value == null || value.isEmpty) {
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

      // Create a map for O(1) lookup instead of O(n) firstWhere
      final vehicleMap = {
        for (var item in uniqueList)
          item.vehicleId.toString(): item.vehicleName
      };

      return SimpleSearchableDropdown<String>(
        labelText: 'Vehicle *',
        items: uniqueList.map((item) => item.vehicleId.toString()).toList(),
        value: controller.selectedVehicleId.value,
        displayText: (id) => vehicleMap[id] ?? '', // O(1) lookup instead of O(n)
        onChanged: (value) => controller.selectedVehicleId.value = value,
        validator: (value) {
          if (value == null || value.isEmpty) {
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

  Widget _buildFinalAmountSection() {
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [BoxShadow(color: Colors.grey.withAlpha(100), blurRadius: 10)],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Amount Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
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
                        Expanded(flex: 2, child: _buildHeaderCell('actions')),
                      ],
                    ),
                    Column(
                      children: controller.sundryExpensesList.map((element) {
                        return Container(
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colors.grey[400]!, width: 0.5)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8.0),
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  child: Row(
                                    children: [
                                      Expanded(flex: 4, child: valueCell(element.sundryType?.accountType ?? "")),
                                      Expanded(
                                        flex: 2,
                                        child: valueCell((element.tax?.tax == null || element.tax?.tax == "0") ? "NA" : '${element.tax?.tax}%'),
                                      ),
                                      Expanded(flex: 2, child: valueCell(element.amount ?? "0")),
                                      Expanded(
                                        flex: 2,
                                        child: valueCell(
                                          (((double.tryParse(element.amount ?? "0.0") ?? 0.0) *
                                                      (double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0) /
                                                      100) +
                                                  (double.tryParse(element.amount ?? "0.0") ?? 0.0))
                                              .toStringAsFixed(2),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                _editSundry(element);
                                              },
                                              child: Icon(Icons.edit_outlined, color: Colors.green, size: 20),
                                            ),
                                            SizedBox(width: 5),
                                            GestureDetector(
                                              onTap: () {
                                                _cancelSundry();
                                                controller.sundryExpensesList.removeWhere((item) => item == element);
                                                _addDiscount();
                                              },
                                              child: Icon(Icons.delete_outlined, color: Colors.red, size: 20),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: Colors.grey[400]!, width: 0.5)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(flex: 4, child: titleValueCell("Total:")),
                                  Expanded(flex: 2, child: valueCell(' ')),
                                  Expanded(
                                    flex: 2,
                                    child: titleValueCell(
                                      controller.sundryExpensesList
                                          .fold<double>(0.0, (sum, item) {
                                            if (item.sundryType?.sundryType == "SUB") {
                                              return sum;
                                            } else {
                                              final amount = double.tryParse(item.amount ?? "0.0") ?? 0.0;
                                              return sum + amount;
                                            }
                                          })
                                          .toStringAsFixed(2),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: titleValueCell(
                                      controller.sundryExpensesList
                                          .fold<double>(0.0, (sum, element) {
                                            if (element.sundryType?.sundryType == "SUB") {
                                              return sum;
                                            } else {
                                              final amount = double.tryParse(element.amount ?? "0.0") ?? 0.0;
                                              final tax = double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0;
                                              final totalWithTax = amount + (amount * tax / 100);
                                              return sum + totalWithTax;
                                            }
                                          })
                                          .toStringAsFixed(2),
                                    ),
                                  ),
                                  Expanded(flex: 2, child: valueCell("")),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green[200]!),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Final Amount:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(
                      '₹${(controller.cartItems.fold<double>(0.0, (sum, item) => sum + controller.lineTotalWithTax(item)) + controller.sundryExpensesList.fold<double>(0.0, (sum, element) {
                            if (element.sundryType?.sundryType == "SUB") {
                              return sum;
                            } else {
                              final amount = double.tryParse(element.amount ?? "0.0") ?? 0.0;
                              final tax = double.tryParse(element.tax?.tax ?? "0.0") ?? 0.0;
                              final totalWithTax = amount + (amount * tax / 100);
                              return sum + totalWithTax;
                            }
                          })).toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF7CB342)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String title) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Text(
        textAlign: TextAlign.center,
        title,
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Colors.grey[700]),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
    );
  }

  Widget valueCell(String title, {bool isGrandTotal = false}) {
    return Text(
      textAlign: TextAlign.center,
      title,
      style: TextStyle(
        fontWeight: isGrandTotal ? FontWeight.w700 : FontWeight.w600,
        fontSize: isGrandTotal ? 13 : 12,
        color: isGrandTotal ? Colors.green[700] : null,
      ),
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    );
  }

  Widget titleValueCell(String title, {bool isGrandTotal = false}) {
    return Text(
      textAlign: TextAlign.center,
      title,
      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black),
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    );
  }

  Future<void> _saveSalesInvoice() async {
    if (!controller.formKey.currentState!.validate()) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please fill all the required field.', backgroundColor: Colors.red);
      return;
    } else if (controller.selectedBillToParty.value == null) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please select "Bill To" party.', backgroundColor: Colors.red);
      return;
    } else if (controller.selectedDeliveredToParty.value == null) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please select "Delivered To" party.', backgroundColor: Colors.red);
      return;
    } else if (controller.cartItems.isEmpty) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Cart is empty. Please add items to save the invoice.', backgroundColor: Colors.red);
      return;
    } else {
      if (controller.isSaving.value) return;
      try {
        controller.isSaving.value = true;
        controller.grandAmount =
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

        await controller.saveSalesInvoice(
          controller.selectedBillToParty.value!.partyId,
          controller.billingDateController.text,
          controller.selectedDeliveredToParty.value!.addressesId,
          controller.billingDateController.text,
          controller.remarksController.text,
          controller.grandAmount.toStringAsFixed(2),
        );
      } catch (e) {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Error saving invoice: $e', backgroundColor: Colors.red);
      } finally {
        controller.isSaving.value = false;
      }
    }
  }

  Future<void> _addSundry(bool edit, value) async {
     if (!controller.sundryFormKey.currentState!.validate()) {
      return;
    }

     if (double.parse(controller.amountController.text) <= 0) {
       CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Amount must be greater than 0.', backgroundColor: Colors.red);
       return;
     }

    if (edit) {
      if (controller.editingSundryIndex.value != null && controller.editingSundryIndex.value! < controller.sundryExpensesList.length) {
        controller.sundryExpensesList.removeAt(controller.editingSundryIndex.value!);
      }
    }

    controller.sundryExpensesList.add(
      SundryExpensesModel(
        amount: controller.amountController.text,
        expenseLeger: controller.expenseLedgerController.text,
        hsn_sac: controller.hsnSacCodeController.text,
        sundryType: controller.selectedSundryItem.value,
        tax: controller.selectedTax.value,
        tds: controller.selectedTds.value,
      ),
    );
    _cancelSundry();
    _addDiscount();
    // controller.sundryExpensesList.refresh();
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
    controller.editingSundryIndex.value = null;
  }

  _editSundry(SundryExpensesModel element) {
    int index = controller.sundryExpensesList.indexOf(element);
    controller.editingSundryIndex.value = index;

    controller.selectedSundryItem.value = element.sundryType;
    controller.amountController.text = element.amount!;
    controller.selectedTax.value = element.tax;
    controller.expenseLedgerController.text = element.expenseLeger!;
    controller.hsnSacCodeController.text = element.hsn_sac!;
    controller.selectedTds.value = element.tds;
    controller.isEditSundry(true);
  }

  Future<void> _addDiscount() async {
    print("Sundry List Empty : ${controller.sundryExpensesList.isEmpty}");
    await Future.delayed(const Duration(milliseconds: 50));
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

    var totalDiscountAmount = controller.sundryExpensesList
        .map((element) {
          if (element.sundryType!.sundryType == "SUB") {
            return double.parse(element.amount.toString());
          }
        })
        .fold(0.0, (previousValue, element) => previousValue + (element ?? 0));
    double discountRatio = totalDiscountAmount / totalAmount;

    for (var sundry in controller.sundryExpensesList) {
      if (sundry.sundryType!.sundryType == "SUB") {
        for (int i = 0; i < controller.cartItems.length; i++) {
          var element = controller.cartItems[i];

          double applyDiscount = discountRatio * (element.totalQty * element.salesPrice);
          controller.cartItems[i].discount = applyDiscount;
        }
      }
    }
    if (controller.sundryExpensesList.length == 1 && controller.sundryExpensesList.first.sundryType?.sundryType != "SUB") {
      for (var element in controller.cartItems) {
        element.discount = 0.0;
      }
    }
    controller.cartItems.refresh();
  }

  void _clearForm() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Clear Form'),
          content: const Text('Are you sure you want to clear all data? This will also clear the cart.'),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                controller.clearForm(true);
                Navigator.of(context).pop();
                CustomSnackBarHelper.snackBarErrorMsg(context, 'Form cleared successfully!', ErrorType.isSuccess);
              },
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );
  }
}

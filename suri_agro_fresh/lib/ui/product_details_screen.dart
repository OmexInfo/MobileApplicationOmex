import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:suri_agro_fresh/model/existing_invoice.dart';
import 'package:suri_agro_fresh/model/product_item.dart';
import 'package:suri_agro_fresh/routes/app_routes.dart';
import 'package:suri_agro_fresh/utils/custom_snackbar.dart';

import '../controller/product_controller.dart';
import '../controller/sales_invoice_controller.dart';
import '../helper/cart_database.dart';
import '../model/cart_item_model.dart';
import '../model/party_response_model.dart';
import '../utils/app_color.dart';
import '../utils/custom_appbar.dart';
import '../utils/custom_dropdown.dart';

class ProductDetailsScreen extends StatefulWidget {
  final ProductItem product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final salesInvoicecontroller = Get.put(SalesInvoiceController());
  final ProductController controller = Get.put(ProductController());
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _unitPriceController = TextEditingController();

  final _unitPriceErrorText = RxString("");
  final quantityErrorText = RxString("");
  final _isCountSelected = false.obs;
  final _selectedInvoice = Rx<ExistingInvoice?>(null);

  @override
  void initState() {
    super.initState();
    // _unitPriceController.text = widget.product.guidePrice;
    controller.loadCart();
    if (widget.product.countWiseQty.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        salesInvoicecontroller.loadInitialDataConcurrently();
        final firstCount = widget.product.countWiseQty.first;
        controller.selectedCount.value = firstCount.count;
        controller.selectedStock.value = firstCount.countQty;
        _isCountSelected.value = true;
      });
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _unitPriceController.dispose();
    super.dispose();
  }

  void _clearFieldsAndResetState() {
    _quantityController.clear();
    _unitPriceController.text = "";
    quantityErrorText.value = "";
    _unitPriceErrorText.value = "";
    _isCountSelected.value = false;
    controller.selectedCount.value = "";
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, data) {
        if (didPop) {
          _clearFieldsAndResetState();
        }
      },
      child: SafeArea(
        top: false,
        right: false,
        left: false,
        child: Scaffold(
          backgroundColor: AppColors.bgColor,
          appBar: customAppBar(
            title: widget.product.itemName,
            actions: [
              // Obx(
              //   () => GestureDetector(
              //     onTap: () =>
              //         Get.toNamed(AppRoutes.salesInvoice2)?.then((value) => controller.loadCart()),
              //     child: Padding(
              //       padding: const EdgeInsets.symmetric(horizontal: 25),
              //       child: Stack(
              //         clipBehavior: Clip.none,
              //         children: [
              //           const SizedBox(width: 24, height: 24, child: Icon(Icons.shopping_cart)),
              //           if (controller.cartList.length > 0) // This will update reactively
              //             Positioned(
              //               top: -8,
              //               right: -8,
              //               child: Container(
              //                 padding: const EdgeInsets.all(2),
              //                 decoration: BoxDecoration(
              //                   color: Colors.red,
              //                   borderRadius: BorderRadius.circular(8),
              //                 ),
              //                 constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              //                 child: Text(
              //                   controller.cartList.length.toString(),
              //                   style: const TextStyle(color: Colors.white, fontSize: 10),
              //                   textAlign: TextAlign.center,
              //                 ),
              //               ),
              //             ),
              //         ],
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                _buildProductImage(),
                Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product.itemName,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.black87, height: 1.2),
                      ),
                      const SizedBox(height: 16),
                      _buildStockStatus(),
                      const SizedBox(height: 20),
                      _buildProductInfo(),
                    ],
                  ),
                ),
                _buildSalesInvoiceSection(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBillToDropdown() {
    // for (var party in salesInvoicecontroller.billToList) {
    //   debugPrint(
    //     'PartyId: ${party.partyId}, PartyName: ${party.partyName}, '
    //         'Suspended: ${party.isPartySuspended}, InActive: ${party.isPartyInActive}',
    //   );
    // }
    return Obx(() {
      final list = salesInvoicecontroller.billToList;
      final seen = <String>{};
      // final uniqueList = list.where((p) => seen.add(p.partyId)).toList();
      final uniqueList = list.where((p) {
        final key = '${p.partyId}_${p.partyName}';
        return seen.add(key);
      }).toList();

      if (uniqueList.length == 1 && salesInvoicecontroller.selectedBillToParty.value == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          salesInvoicecontroller.setSelectedBillToParty(list.first);
        });
      }
      return SimpleSearchableDropdown2<Party>(
        labelText: 'Bill To *',
        items: uniqueList,
        value: salesInvoicecontroller.selectedBillToParty.value,
        displayText: (party) => party.partyName,
        onChanged: (party) {
          debugPrint("party.partyName1 ${party!.partyName}");
          if (party.isPartySuspended) {
            CustomSnackBarHelper.snackBarErrorMsg(Get.context!, "Party is Suspended", ErrorType.isWarning, duration: 3);
          } else if (party.isPartyInActive) {
            CustomSnackBarHelper.snackBarErrorMsg(Get.context!, "Party is InActive", ErrorType.isWarning, duration: 3);
          }
          salesInvoicecontroller.setSelectedBillToParty(party);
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

  Widget _buildProductImage() {
    return Container(
      width: double.infinity,
      height: 250,
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
      ),
      child: ClipRRect(
        child: Image.network(
          widget.product.image,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => Container(
            decoration: BoxDecoration(
              color: AppColors.primaryColor.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primaryColor),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset('assets/images/suri_icon.svg', colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.srcIn), height: 100),
                  const SizedBox(height: 8),
                  const Text('Image not available', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildStockStatus() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryColor),
      ),
      child: Row(
        children: [
          Icon(Icons.inventory, color: AppColors.primaryColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                    'Count Wise Available',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.black54),
                ),
                const SizedBox(height: 2),
                Obx(
                  () => Text(
                    '${controller.selectedStock.value} ${widget.product.uom} - ${controller.getStockStatus(widget.product.stockType)}',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: controller.getStockStatusColor(widget.product.stockType)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Product Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 12),
        buildInfoRow("Description", widget.product.description, visible: widget.product.description.isNotEmpty),
        buildInfoRow("Origin", widget.product.originName),
        buildInfoRow("Class", widget.product.condition, visible: widget.product.condition.isNotEmpty),
        buildInfoRow("Brand", widget.product.brandName, visible: widget.product.brandName.isNotEmpty),
        // buildInfoRow("Brand", widget.product.brandName),
        buildInfoRow("Applicable Tax", "${widget.product.tax}%", visible: widget.product.tax != "0"),
      ],
    );
  }

  Widget buildInfoRow(String label, String value, {bool visible = true}) {
    if (!visible) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey[600]),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalesInvoiceSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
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
              const SizedBox(width: 12),
              const Text(
                'Add to Cart',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.black87),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildBillToDropdown(),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _buildQuantityField()),
              const SizedBox(width: 16),
              Expanded(flex: 3, child: _buildPriceField()),
            ],
          ),
          const SizedBox(height: 16),

          // Count Selector
          buildCountSelector(widget.product),
          const SizedBox(height: 24),

          // Action Buttons
          _buildActionButtons(),

          // Low Stock Warning
          if (widget.product.stockType == 'low') ...[const SizedBox(height: 16), _buildLowStockWarning()],
        ],
      ),
    );
  }

  Widget _buildQuantityField() {
    return Obx(
      () => TextFormField(
        controller: _quantityController,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (val) {
          final qty = int.tryParse(val);
          if (val.isEmpty) {
            quantityErrorText.value = "Please enter quantity";
          } else if (qty == null || qty <= 0) {
            quantityErrorText.value = "Enter a valid positive number";
          } else if (qty > controller.selectedStock.value) {
            quantityErrorText.value = "Quantity exceeds available stock";
          } else {
            quantityErrorText.value = "";
          }
        },
        decoration: InputDecoration(
          labelText: 'Quantity',
          labelStyle: TextStyle(color: Colors.grey[600]),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Color(0xFFE5E7EB)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Color(0xFFE5E7EB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primaryColor, width: 2),
          ),
          filled: true,
          fillColor: AppColors.softGrey,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          errorText: quantityErrorText.value.isNotEmpty ? quantityErrorText.value : null,
        ),
      ),
    );
  }

  Widget _buildPriceField() {
    return Obx(
      () => TextFormField(
        controller: _unitPriceController,
        onChanged: (val) {
          if (val.isEmpty) {
            _unitPriceErrorText.value = "Please enter unit price";
          } else if (double.tryParse(val) == null || double.parse(val) <= 0) {
            _unitPriceErrorText.value = "Enter a valid price";
          } else {
            _unitPriceErrorText.value = "";
          }
        },
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')), LengthLimitingTextInputFormatter(7)],
        decoration: InputDecoration(
          labelText: 'Unit Price',
          labelStyle: TextStyle(color: Colors.grey[600]),
          prefixText: '₹ ',
          prefixStyle: const TextStyle(color: AppColors.primaryColor, fontWeight: FontWeight.w600),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primaryColor, width: 2),
          ),
          filled: true,
          fillColor: AppColors.softGrey,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          errorText: _unitPriceErrorText.value.isNotEmpty ? _unitPriceErrorText.value : null,
        ),
      ),
    );
  }

  Widget buildCountSelector(ProductItem product) {
    if (product.countWiseQty.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available Count',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[700]),
          ),
          const SizedBox(height: 8),
          Obx(() {
            return DropdownButtonFormField<String>(
              isExpanded: true,
              value: controller.selectedCount.value.isNotEmpty ? controller.selectedCount.value : null,
              dropdownColor: Colors.white,

              items: product.countWiseQty.map((variant) {
                return DropdownMenuItem<String>(
                  value: variant.count,
                  child: Container(
                    width: double.infinity,
                    child: Text(
                      variant.count == 'nocount' ? 'No Count' : variant.count,
                      style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: Colors.black87, height: 1.2),
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  controller.selectedCount.value = value;
                  final selectedVariant = product.countWiseQty.firstWhere((v) => v.count == value);
                  controller.selectedStock.value = selectedVariant.countQty;
                  _isCountSelected.value = true;
                }
              },
              decoration: InputDecoration(
                labelText: "Select Count",
                labelStyle: TextStyle(color: Colors.grey[600]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primaryColor, width: 2),
                ),
                filled: true,
                fillColor: AppColors.softGrey,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            );
          }),
          Obx(() {
            if (controller.selectedCount.value.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 8, left: 12),
                child: Text('Please select a count', style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12)),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () => _handleAddToCart(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_shopping_cart, size: 20),
                SizedBox(width: 8),
                Text('Add to Cart', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: () => _handleAddToExistingInvoice(),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryColor,
              side: const BorderSide(color: AppColors.primaryColor, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long, size: 20),
                SizedBox(width: 8),
                Text('Add to Existing Invoice', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: _viewAllInvoices,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey[700],
              side: BorderSide(color: Colors.grey[300]!, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.list_alt, size: 20, color: Colors.grey[700]),
                const SizedBox(width: 8),
                Text(
                  'View All Invoices',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLowStockWarning() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_rounded, color: Colors.orange[700], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Low stock alert: Only ${widget.product.totalQty} units remaining.',
              style: TextStyle(color: Colors.orange[700], fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  // ... (rest of the methods remain the same: _validateInputs, _handleAddToCart, etc.)

  bool _validateInputs() {
    final qty = int.tryParse(_quantityController.text);
    bool isValid = true;

    if (salesInvoicecontroller.selectedBillToParty.value == null) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please Select Bill To', backgroundColor: Colors.red);
      isValid = false;
    } else if (_quantityController.text.isEmpty) {
      quantityErrorText.value = "Please enter quantity";
      isValid = false;
    } else if (qty == null || qty <= 0) {
      quantityErrorText.value = "Enter a valid positive number";
      isValid = false;
    } else if (qty > controller.selectedStock.value) {
      quantityErrorText.value = "Quantity exceeds available stock";
      isValid = false;
    } else {
      quantityErrorText.value = "";
    }

    if (_unitPriceController.text.isEmpty) {
      _unitPriceErrorText.value = "Please enter unit price";
      isValid = false;
    } else if (double.tryParse(_unitPriceController.text) == null || double.parse(_unitPriceController.text) <= 0) {
      _unitPriceErrorText.value = "Enter a valid number";
      isValid = false;
    } else {
      _unitPriceErrorText.value = "";
    }

    if (widget.product.countWiseQty.isNotEmpty && controller.selectedCount.value.isEmpty) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please select count and try again.", backgroundColor: Colors.red);
      return false;
    }

    // This is to ensure the UI updates if there's no text field error but count is the issue.
    return isValid;
  }

  Future<void> _handleAddToCart() async {
    if (_validateInputs()) {
      final qty = int.tryParse(_quantityController.text)!;
      final price = double.tryParse(_unitPriceController.text ?? "0")!;

      List<CartItem> cartList = await CartDatabase.instance.getCartItems();

      final isCartEmpty = cartList.isEmpty;

      // If empty, default to false (non-taxable)
      final taxValue = isCartEmpty ? 0 : double.tryParse(cartList[0].tax) ?? 0;
      final isTaxable = taxValue > 0;

      final taxValueProduct = double.tryParse(widget.product.tax) ?? 0;
      final isTaxableProduct = taxValueProduct > 0;

      if (isCartEmpty || isTaxable == isTaxableProduct) {
        if (salesInvoicecontroller.selectedBillToParty.value == null) {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please Select Bill To Party", backgroundColor: Colors.red);
        } else {
          controller.addToCart(
            widget.product.itemId.toString(),
            widget.product.itemName,
            qty,
            price,
            controller.selectedCount.value,
            widget.product,
            salesInvoicecontroller.selectedBillToParty.value,
          );
          controller.loadCart();
        }
      } else {
        CustomSnackBarHelper.snackBarErrorMsg(context, "You cannot add both taxable and non-taxable items in the cart.", ErrorType.isError);
      }
    }
  }

  void _handleAddToExistingInvoice() async {
    if (_validateInputs()) {
      await controller.fetchExistingInvoices(salesInvoicecontroller.selectedBillToParty.value!.partyId.toString());
      Get.dialog(
        Obx(
          () => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Select Existing Invoice'),
            content: controller.isLoading.value
                ? const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()))
                : controller.existingInvoices.isEmpty
                ? const SizedBox(height: 100, child: Center(child: Text('No existing invoices found.')))
                : SizedBox(
                    width: double.maxFinite,
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: controller.existingInvoices.length,
                      itemBuilder: (context, index) {
                        final invoice = controller.existingInvoices[index];
                        return RadioListTile<ExistingInvoice>(
                          title: Text(invoice.costingInvoiceNo),
                          value: invoice,
                          groupValue: _selectedInvoice.value,
                          onChanged: (ExistingInvoice? value) {
                            _selectedInvoice.value = value;
                          },
                        );
                      },
                    ),
                  ),
            actions: <Widget>[
              TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  Get.back();
                  _selectedInvoice.value = null;
                },
              ),
              ElevatedButton(
                onPressed: _selectedInvoice.value == null
                    ? null
                    : () {
                        Get.back();
                        _confirmUpdate();
                      },
                child: const Text('OK'),
              ),
            ],
          ),
        ),
      );
    }
  }

  void _confirmUpdate() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirm Invoice Number !!'),
        content: Text('Are you sure you want to update invoice ${_selectedInvoice.value!.costingInvoiceNo} ?'),
        actions: <Widget>[
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final Map<String, dynamic> salesInvoiceArgs = {
                'updateOrderItems': [
                  {
                    'itemId': widget.product.itemId,
                    'itemName': widget.product.itemName,
                    'originName': widget.product.originName,
                    'originId': int.parse(widget.product.originId),
                    'brandName': widget.product.brandName,
                    'brandId': widget.product.brandId,
                    'condition': widget.product.condition,
                    'conditionId': widget.product.conditionId,
                    'count': controller.selectedCount.value,
                    'uom': widget.product.uom,
                    'totalQty': int.tryParse(_quantityController.text) ?? 0,
                    'salesPrice': _unitPriceController.text ?? "0",
                    'guidePrice': widget.product.guidePrice,
                    'isEdit': false,
                    'isAdd': true,
                    'isDelete': false,
                  },
                ],
              };
              Get.back();

              controller.getAndUpdateItemDetails(context, salesInvoiceArgs, _selectedInvoice.value!.costingInvoiceId);
              _clearFieldsAndResetState();
            },
            child: const Text('Confirm', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _viewAllInvoices() {
    Get.toNamed(AppRoutes.orderHistory);
  }
}

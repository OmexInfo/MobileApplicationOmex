import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:suri_agro_fresh/controller/oder_details_invoice_controller.dart';
import 'package:suri_agro_fresh/model/invoice_response.dart';
import 'package:suri_agro_fresh/ui/order_invoice_details_screen.dart';
import 'package:suri_agro_fresh/utils/custom_snackbar.dart';
import 'package:suri_agro_fresh/utils/utils.dart';

import '../controller/order_controller.dart';
import '../controller/product_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_color.dart';
import '../utils/custom_appbar.dart';
import '../utils/custom_page_nav.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final OrderController controller = Get.put(OrderController());
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final detailsController = Get.put(OderDetailsInvoiceController(), permanent: true);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    _searchController.addListener(() {
      controller.searchOrders(_searchController.text);
    });
    controller.refreshOrders();
    ever(detailsController.isBackResult, (val) {
      if (val == true) {
        log("🔄 isBackResult triggered, refreshing orders...");
        controller.invoiceList.clear();
        controller.isLoading(true);
        controller.refreshOrders();
        detailsController.isBackResult.value = false;
      }
    });
    final productController = Get.put(ProductController());
    print('Cart length on OrderHistoryScreen init: ${productController.cartList.length}');
    productController.loadCart();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent &&
        !controller.isLoadingMore.value &&
        controller.hasMoreProducts.value) {
      controller.loadNextPage();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    controller.invoiceList.clear();
    controller.filteredInvoiceList.clear();
    Get.delete<OrderController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      right: false,
      left: false,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: customAppBar(
          title: 'Invoice History',
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              color: Colors.white,
              onSelected: (value) {
                switch (value) {
                  case 'refresh':
                    controller.refreshOrders();
                    break;
                  case 'clear_filters':
                    controller.clearFilters();
                    _searchController.clear();
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'refresh',
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppColors.primaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.refresh, color: AppColors.primaryColor, size: 18),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Refresh',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ),
                PopupMenuItem(
                  value: 'clear_filters',
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppColors.primaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.clear_all, color: AppColors.primaryColor, size: 18),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Clear Filters',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        body: Obx(
          () => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryColor.shade400, AppColors.primaryColor.shade200],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: TextField(
                  controller: _searchController,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: const Color(0xFF1F2937)),
                  decoration: InputDecoration(
                    hintText: 'Search invoices...',
                    hintStyle: TextStyle(color: const Color(0xFF6B7280), fontSize: 16, fontWeight: FontWeight.w400),
                    prefixIcon: Container(
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppColors.primaryColor, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.search_rounded, color: Colors.white, size: 20),
                    ),
                    suffixIcon: InkWell(
                        onTap: () async {
                        final selected = await showMenu<String>(
                          context: context,
                          position: const RelativeRect.fromLTRB(100, 80, 16, 0),
                          elevation: 8,
                          shadowColor: Colors.black.withValues(alpha: 0.1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          color: Colors.white,
                          surfaceTintColor: Colors.white,
                          items: [
                            _buildPopupItem(
                              value: 'billingdate',
                              icon: Icons.calendar_today_outlined,
                              label: 'Date',
                              isSelected: controller.selectedMenuItem.value == 'billingdate',
                            ),
                            _buildPopupItem(
                              value: 'amount',
                              icon: Icons.currency_rupee_outlined,
                              label: 'Amount',
                              isSelected: controller.selectedMenuItem.value == 'amount',
                            ),
                            _buildPopupItem(
                              value: 'status',
                              icon: Icons.flag_outlined,
                              label: 'Status',
                              isSelected: controller.selectedMenuItem.value == 'status',
                            ),
                            _buildPopupItem(
                              value: 'billedToName',
                              icon: Icons.person_outline,
                              label: 'Name',
                              isSelected: controller.selectedMenuItem.value == 'billedToName',
                            ),
                          ],
                        );
                        if (selected != null) {
                          controller.selectedMenuItem.value = selected;
                          controller.sortOrders(selected);
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.all(12),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black),
                        ),
                        child: const Icon(Icons.tune_rounded, color: AppColors.primaryColor, size: 20),
                      ),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: AppColors.primaryColor.shade400, width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: Colors.white, width: 1),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                ),
              ),
              Expanded(child: buildOrdersList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildOrdersList() {
    if (controller.isLoading.value) {
      // Show shimmer list instead of CircularProgressIndicator
      return ListView.separated(
        padding: const EdgeInsets.all(8),
        itemCount: 6, // number of shimmer placeholders
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) => orderCardShimmer(),
      );
    }

    if (controller.error.value.isNotEmpty && controller.invoiceList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              controller.error.value,
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: controller.refreshOrders,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7CB342)),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    if (controller.filteredInvoiceList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('Order not found.', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
          ],
        ),
      );
    }

    return Obx(
      () => RefreshIndicator(
        onRefresh: controller.refreshOrders,
        color: const Color(0xFF7CB342),
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(8),
          itemCount: controller.filteredInvoiceList.length + (controller.isLoadingMore.value && controller.hasMoreProducts.value ? 1 : 0),
          itemBuilder: (context, index) {
            if (index < controller.filteredInvoiceList.length) {
              final order = controller.filteredInvoiceList[index];
              return _buildOrderCard(order);
            }
            return Padding(padding: const EdgeInsets.all(8.0), child: orderCardShimmer());
          },
        ),
      ),
    );
  }

  Widget _buildOrderCard(InvoiceResponse order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
      ),
      child: InkWell(
        // onTap: () => Get.toNamed(AppRoutes.orderHistoryDetails, arguments: order),
        onTap: () {
          Get.toNamed(AppRoutes.orderHistoryDetails, arguments: order)?.then((value) {
            controller.refreshOrders();
          });
          // NavigationUtils.pushWithFadeSlideTransition(context: context, page: OrderInvoiceDetailsScreen(invoice: order));
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildOrderHeader(order),
              const SizedBox(height: 16),
              _buildStatusAndActions(order),
              const SizedBox(height: 20),
              _buildOrderDetails(order),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderHeader(InvoiceResponse order) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: AppColors.primaryColor, borderRadius: BorderRadius.circular(12)),
          child: Icon(Icons.person_outline, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.billedToName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A), letterSpacing: 0.5),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      '${order.costingInvoicePrefix}${order.invoiceNo}',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[700], fontFamily: 'monospace'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 6),
                      Text(
                        order.invoiceDate,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A)),
                        textAlign: TextAlign.start,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
      ],
    );
  }

  Widget _buildStatusAndActions(InvoiceResponse order) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: Colors.grey, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                controller.getOrderStatusText(order.status),
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey),
              ),
            ],
          ),
        ),

        Row(
          children: [
            if (order.printUrl.isNotEmpty) ...[
              Material(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: () => downloadFile(order.printUrl, order.invoiceNo),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Row(
                      children: [
                        Icon(Icons.save_alt_rounded, color: Colors.blue[700], size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'Invoice',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.blue[800]),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            if (!order.status)
              _buildActionButton(icon: Icons.delete, onPressed: () => _confirmDelete(order), color: Colors.red[500]!, tooltip: 'Delete Order'),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({required IconData icon, required VoidCallback onPressed, required Color color, required String tooltip}) {
    return InkWell(
      onTap: onPressed,
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _buildOrderDetails(InvoiceResponse order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!, width: 1),
      ),
      child: Row(
        children: [
          _buildDetailItem(
            icon: Icons.shopping_bag_outlined,
            label: 'Items',
            value: '${order.invoiceItems.length} item${order.invoiceItems.length != 1 ? 's' : ''}',
            flex: 2,
          ),
          _buildDetailItem(
            icon: Icons.payments_outlined,
            label: 'Total Amount',
            value: controller.getFormattedPrice(order.amount),
            flex: 3,
            isAmount: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({required IconData icon, required String label, required String value, required int flex, bool isAmount = false}) {
    return Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: isAmount ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: isAmount ? MainAxisAlignment.end : MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: isAmount ? 16 : 14,
              fontWeight: isAmount ? FontWeight.w700 : FontWeight.w600,
              color: isAmount ? AppColors.primaryColor : const Color(0xFF1A1A1A),
            ),
            textAlign: isAmount ? TextAlign.end : TextAlign.start,
          ),
        ],
      ),
    );
  }

  Future<void> downloadFile(String url, String fileName) async {
    CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please wait while download invoice...", backgroundColor: AppColors.primaryColor);
    try {
      var tempDir = await getTemporaryDirectory();
      String savePath = '${tempDir.path}/suri_$fileName.pdf';
      Dio dio = Dio();
      await dio.download(url, savePath);
      OpenFilex.open(savePath);
    } catch (e) {
      CustomSnackBarHelper.snackBarErrorMsg(Get.context!, 'Download failed  $e', ErrorType.isError);
      printDebug("Error", e);
    }
  }

  void _confirmDelete(InvoiceResponse order) {
    final TextEditingController remarkController = TextEditingController();
    final RxBool isLoading = false.obs;
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 8,
        child: Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          width: Get.width * 0.9,
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.delete_outline, color: Colors.red.shade600, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Delete Invoice',
                          style: Get.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey.shade800),
                        ),
                        Text('This action cannot be undone', style: Get.textTheme.bodySmall?.copyWith(color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Invoice info card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.receipt_long, color: Colors.grey.shade600, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Invoice Number',
                            style: Get.textTheme.bodySmall?.copyWith(color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            order.costingInvoicePrefix + order.invoiceNo.toString(),
                            style: Get.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey.shade800),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Remark input
              Text(
                'Remark',
                style: Get.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: Colors.grey.shade800),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: remarkController,
                decoration: InputDecoration(
                  hintText: 'Please enter remark here...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Get.theme.primaryColor, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  contentPadding: const EdgeInsets.all(16),
                  prefixIcon: Icon(Icons.edit_note, color: Colors.grey.shade500),
                ),
                maxLines: 3,
                minLines: 2,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(
                      () => ElevatedButton(
                        onPressed: isLoading.value
                            ? null
                            : () {
                                final String remark = remarkController.text.trim();
                                if (remark.isEmpty) {
                                  CustomSnackBarHelper.snackBarErrorMsg(
                                    Get.context!,
                                    "Please provide a reason for deleting this invoice.",
                                    ErrorType.isWarning,
                                  );
                                  return;
                                }

                                isLoading.value = true;
                                Get.back();
                                controller.deleteInvoice(order, remark);
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: isLoading.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor)),
                              )
                            : Text('Delete', style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  PopupMenuItem<String> _buildPopupItem({required String value, required IconData icon, required String label, required bool isSelected}) {
    return PopupMenuItem<String>(
      value: value,
      height: 50,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryColor.withValues(alpha: 0.15) : Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: isSelected ? AppColors.primaryColor.shade600 : Colors.grey.shade600),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? AppColors.primaryColor.shade700 : Colors.grey.shade800,
                ),
              ),
            ),
            if (isSelected)
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(color: AppColors.primaryColor.shade600, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.check, size: 12, color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }

  Widget orderCardShimmer() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade200,
          highlightColor: Colors.grey.shade100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Circle avatar placeholder
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
                  ),
                  const SizedBox(width: 12),
                  // Name and invoice number placeholders
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(height: 18, width: double.infinity, color: Colors.grey.shade200),
                        const SizedBox(height: 6),
                        Container(height: 14, width: 120, color: Colors.grey.shade200),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Status and date row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(width: 100, height: 24, color: Colors.grey.shade200),
                  Container(width: 80, height: 16, color: Colors.grey.shade200),
                  Row(
                    children: [
                      Container(width: 24, height: 24, color: Colors.grey.shade200),
                      const SizedBox(width: 8),
                      Container(width: 24, height: 24, color: Colors.grey.shade200),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Order details container
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    // Items detail placeholder
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(height: 14, width: 80, color: Colors.grey.shade200),
                          const SizedBox(height: 6),
                          Container(height: 16, width: 60, color: Colors.grey.shade200),
                        ],
                      ),
                    ),
                    // Total amount detail placeholder
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(height: 14, width: 100, color: Colors.grey.shade200),
                          const SizedBox(height: 6),
                          Container(height: 18, width: 80, color: Colors.grey.shade200),
                        ],
                      ),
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
}

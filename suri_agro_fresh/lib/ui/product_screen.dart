import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:suri_agro_fresh/model/product_item.dart';
import 'package:suri_agro_fresh/routes/app_routes.dart';
import 'package:suri_agro_fresh/utils/custom_snackbar.dart';

import '../controller/category_controller.dart';
import '../controller/product_controller.dart';
import '../controller/sales_invoice_controller.dart';
import '../helper/cart_database.dart';
import '../model/cart_item_model.dart';
import '../model/party_response_model.dart';
import '../utils/app_color.dart';
import '../utils/custom_appbar.dart';
import '../utils/custom_dropdown.dart';

class ProductScreen extends StatefulWidget {
  int? initialItemTypeId;

  ProductScreen({super.key, this.initialItemTypeId});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final salesInvoicecontroller = Get.put(SalesInvoiceController());
  final ProductController controller = Get.put(ProductController());
  final CategoryController categoryController = Get.put(CategoryController());
  final ScrollController _scrollController = ScrollController();
  final ScrollController _categoryScrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    controller.loadCart();
    categoryController.loadCategories();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      salesInvoicecontroller.loadInitialDataConcurrently();
      if (widget.initialItemTypeId != null) {
        controller.itemTypeId.value = widget.initialItemTypeId!;
        controller.refreshProducts();
      }
    });
  }

  Future<void> _handleSelection(int categoryId) async {
    FocusScope.of(context).unfocus();
    controller.filteredProducts.clear();
    // controller.searchQuery.value = '';
    controller.itemTypeId.value = categoryId;
    // controller.searchController.clear();
    await controller.refreshProducts();
  }

  Future<void> _refreshData() async {
    await categoryController.loadCategories();
    await controller.refreshProducts();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent &&
        !controller.isLoadingMore.value &&
        controller.hasMoreProducts.value) {
      controller.loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      top: false,
      right: false,
      left: false,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: customAppBar(
          title: 'Products',
          actions: [
            // Obx(
            //   () => GestureDetector(
            //     onTap: () => Get.toNamed(AppRoutes.salesInvoice2)?.then((value) => controller.loadCart()),
            //     child: Stack(
            //       clipBehavior: Clip.none,
            //       children: [
            //         const SizedBox(width: 24, height: 24, child: Icon(Icons.shopping_cart)),
            //         if (controller.cartList.length > 0)
            //           Positioned(
            //             top: -8,
            //             right: -8,
            //             child: Container(
            //               padding: const EdgeInsets.all(2),
            //               decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)),
            //               constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            //               child: Text(
            //                 controller.cartList.length.toString(),
            //                 style: const TextStyle(color: Colors.white, fontSize: 10),
            //                 textAlign: TextAlign.center,
            //               ),
            //             ),
            //           ),
            //       ],
            //     ),
            //   ),
            // ),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: Colors.white),
              color: Colors.white,
              onSelected: (value) {
                switch (value) {
                  case 'refresh':
                    _refreshData();
                    break;
                  case 'clear_filters':
                    controller.clearFilters();
                    controller.searchController.clear();
                    categoryController.clearSearch();
                    controller.refreshProducts();
                    break;
                  case 'clear_cart':
                    _showClearCartConfirmationDialog();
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
                PopupMenuItem(
                  value: 'clear_cart',
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppColors.primaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.shopping_cart_outlined, color: AppColors.primaryColor, size: 18),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Clear Cart',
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
            children: [
              // Search Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryColor.shade400, AppColors.primaryColor.shade300],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: TextField(
                  controller: controller.searchController,
                  onChanged: (value) {
                    if (_debounce?.isActive ?? false) _debounce?.cancel();
                    _debounce = Timer(const Duration(milliseconds: 1000), () {
                      controller.searchProducts(value); // This calls loadProducts
                    });
                  },
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: isDark ? Colors.white : const Color(0xFF1F2937)),
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    hintStyle: TextStyle(color: isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280), fontSize: 16, fontWeight: FontWeight.w400),
                    prefixIcon: Container(
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primaryColor.shade400, AppColors.primaryColor.shade300],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.search_rounded, color: Colors.white, size: 20),
                    ),
                    suffixIcon: InkWell(
                      onTap: () async {
                        final selected = await showMenu<String>(
                          context: context,
                          position: const RelativeRect.fromLTRB(100, 100, 0, 0),
                          color: Colors.white,
                          elevation: 8,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          items: [
                            PopupMenuItem(
                              value: 'name',
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Icons.sort_by_alpha, color: AppColors.primaryColor, size: 18),
                                    ),
                                    const SizedBox(width: 12),
                                    const Text(
                                      'Name',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'stock',
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Icons.inventory, color: AppColors.primaryColor, size: 18),
                                    ),
                                    const SizedBox(width: 12),
                                    const Text(
                                      'Stock',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                        if (selected != null) controller.sortProducts(selected);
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
                    fillColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                ),
              ),

              // Category Section
              Container(
                height: 100,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(bottom: BorderSide(color: Colors.grey.shade200, width: 1)),
                ),
                child: _buildCategoryList(),
              ),

              // Products Section
              Expanded(child: _buildProductsList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryList() {
    return Obx(() {
      if (categoryController.isLoading.value) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade200,
          highlightColor: Colors.grey.shade50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: 8,
            itemBuilder: (context, index) {
              return Container(
                width: 80,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(12)),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 12,
                      width: 60,
                      decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(6)),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }

      if (categoryController.error.isNotEmpty) {
        return Center(
          child: Text('Failed to load categories', style: TextStyle(color: Colors.grey[600])),
        );
      }

      if (categoryController.filteredCategories.isEmpty) {
        return Center(
          child: Text('No categories available', style: TextStyle(color: Colors.grey[600])),
        );
      }

      return ListView.builder(
        controller: _categoryScrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: categoryController.filteredCategories.length,
        itemBuilder: (context, index) {
          final category = categoryController.filteredCategories[index];
          final isSelected = controller.itemTypeId.value == category.id;

          return GestureDetector(
            onTap: () async {
              if (!controller.isLoading.value) {
                await _handleSelection(category.id);
              } else {
                CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please wait while the product loads.");
              }
            },
            child: Container(
              width: 80,
              margin: const EdgeInsets.symmetric(horizontal: 6),

              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primaryColor.withOpacity(0.1) : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isSelected ? AppColors.primaryColor : Colors.grey.shade300, width: isSelected ? 2 : 1),
                    ),
                    child: category.image.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              category.image,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Center(
                                child: SvgPicture.asset(
                                  'assets/images/suri_icon.svg',
                                  colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
                                  height: 30,
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: SvgPicture.asset(
                              'assets/images/suri_icon.svg',
                              colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
                              height: 30,
                            ),
                          ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    category.name.length > 10 ? '${category.name.substring(0, 10)}...' : category.name,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? AppColors.primaryColor : Colors.grey.shade700,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildProductsList() {
    if (controller.error.value.isNotEmpty) {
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
              onPressed: controller.refreshProducts,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7CB342), foregroundColor: Colors.white),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    double screenWidth = MediaQuery.of(context).size.width;
    bool isSmallScreen = screenWidth < 600;

    if (controller.filteredProducts.isEmpty && controller.isLoading.value) {
      if (isSmallScreen) {}
      return Shimmer.fromColors(
        baseColor: Colors.grey.shade100,
        highlightColor: Colors.grey.shade50,
        child: ListView.builder(padding: const EdgeInsets.all(16.0), itemCount: 8, itemBuilder: (context, index) => itemShimmer()),
      );
      // else {
      //   int crossAxisCount;
      //   double childAspectRatio;
      //
      //   if (screenWidth < 800) {
      //     crossAxisCount = 3;
      //     childAspectRatio = 0.65;
      //   } else if (screenWidth < 1200) {
      //     crossAxisCount = 4;
      //     childAspectRatio = 0.56;
      //   } else {
      //     crossAxisCount = 5;
      //     childAspectRatio = 0.69;
      //   }
      //
      //   return Shimmer.fromColors(
      //     baseColor: Colors.grey.shade100,
      //     highlightColor: Colors.grey.shade50,
      //     child: Padding(
      //       padding: const EdgeInsets.all(8.0),
      //       child: GridView.builder(
      //         itemCount: 12,
      //         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      //           crossAxisCount: crossAxisCount,
      //           crossAxisSpacing: 5.0,
      //           mainAxisSpacing: 5.0,
      //           childAspectRatio: childAspectRatio,
      //         ),
      //         itemBuilder: (BuildContext context, int index) {
      //           return itemShimmerGrid();
      //         },
      //       ),
      //     ),
      //   );
      // }
    } else if (controller.filteredProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset('assets/images/suri_icon.svg', colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.srcIn), height: 65),
            const SizedBox(height: 16),
            Text('No products found', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await categoryController.loadCategories();
        await controller.refreshProducts();
      },
      color: const Color(0xFF7CB342),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        itemCount: controller.filteredProducts.length + (controller.isLoadingMore.value ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < controller.filteredProducts.length) {
            final product = controller.filteredProducts[index];
            return _buildProductListItem(product);
          } else {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7CB342)))),
            );
          }
        },
      ),
    );

    // if (isSmallScreen) {
    //   // ListView for small screens
    //
    // }
    // else {
    //   // GridView for larger screens
    //   int crossAxisCount;
    //   double childAspectRatio;
    //
    //   if (screenWidth < 800) {
    //     crossAxisCount = 3;
    //     childAspectRatio = 0.65;
    //   } else if (screenWidth < 1200) {
    //     crossAxisCount = 4;
    //     childAspectRatio = 0.56;
    //   } else {
    //     crossAxisCount = 5;
    //     childAspectRatio = 0.69;
    //   }
    //
    //   return RefreshIndicator(
    //     onRefresh: () async {
    //       await controller.refreshProducts();
    //       await categoryController.loadCategories();
    //     },
    //     color: const Color(0xFF7CB342),
    //     child: GridView.builder(
    //       controller: _scrollController,
    //       padding: const EdgeInsets.all(8.0),
    //       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    //         crossAxisCount: crossAxisCount,
    //         crossAxisSpacing: 5.0,
    //         mainAxisSpacing: 5.0,
    //         childAspectRatio: childAspectRatio,
    //       ),
    //       itemCount: controller.filteredProducts.length + (controller.isLoadingMore.value ? 1 : 0),
    //       itemBuilder: (context, index) {
    //         if (index < controller.filteredProducts.length) {
    //           final product = controller.filteredProducts[index];
    //           return _buildProductGridItem(product);
    //         } else {
    //           return const Padding(
    //             padding: EdgeInsets.symmetric(vertical: 24),
    //             child: Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7CB342)))),
    //           );
    //         }
    //       },
    //     ),
    //   );
    // }
  }

  Widget itemShimmer() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image placeholder
            Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(width: 12),

            // Content placeholders
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(
                      height: 16,
                      width: double.infinity,
                      decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(
                      height: 14,
                      width: 120,
                      decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < 3; i++) ...[
                    Shimmer.fromColors(
                      baseColor: Colors.grey.shade300,
                      highlightColor: Colors.grey.shade100,
                      child: Container(
                        height: 12,
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget itemShimmerGrid() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image placeholder
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(width: double.infinity, color: Colors.grey.shade300),
                ),
              ),
            ),
          ),

          // Text placeholders
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product name placeholder
                  Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(
                      height: 16,
                      width: double.infinity,
                      decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Guide price placeholder
                  Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(
                      height: 14,
                      width: 120,
                      decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Info rows placeholders (3 rows)
                  for (int i = 0; i < 3; i++) ...[
                    Shimmer.fromColors(
                      baseColor: Colors.grey.shade300,
                      highlightColor: Colors.grey.shade100,
                      child: Container(
                        height: 14,
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductListItem(ProductItem product) {
    double currentPrice = double.tryParse(product.guidePrice.replaceAll(',', '')) ?? 0.0;
    bool hasValidPrice = currentPrice > 0;
    String dummyOriginalPrice = hasValidPrice ? (currentPrice * 1.2).toStringAsFixed(0) : '';
    String dummyDiscountPercentage = '20';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Get.toNamed(AppRoutes.productDetails, arguments: product)?.then((value) => controller.loadCart()),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Image Section
                    Column(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [Colors.grey[50]!, Colors.grey[100]!], begin: Alignment.topLeft, end: Alignment.bottomRight),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade200, width: 1.5),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
                          ),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14.5),
                                child: product.image.isNotEmpty
                                    ? Image.network(
                                        product.image,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                        errorBuilder: (context, error, stackTrace) => Center(
                                          child: SvgPicture.asset(
                                            'assets/images/suri_icon.svg',
                                            colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
                                            height: 50,
                                          ),
                                        ),
                                      )
                                    : Center(
                                        child: SvgPicture.asset(
                                          'assets/images/suri_icon.svg',
                                          colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
                                          height: 50,
                                        ),
                                      ),
                              ),
                              // Stock Status Badge
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: controller.getStockStatusColor(product.stockType),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.white, width: 2),
                                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 6, offset: const Offset(0, 2))],
                                  ),
                                  child: Text(
                                    controller.getStockStatus(product.stockType),
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 0.3),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Quick Add Cart Button
                      ],
                    ),
                    const SizedBox(width: 16),
                    // Product Details Section
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Product Name
                          Text(
                            product.itemName,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Left column
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildCompactDetail("Origin", product.originName),
                                    _buildCompactDetail("Brand", product.brandName),
                                    _buildCompactDetail("Class", product.condition),
                                  ],
                                ),
                              ),
                              // Right column
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [_buildCompactDetail("Count", product.count.replaceAll('~|~', ', ')), _buildCompactDetail("UoM", product.uom)],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),

                          // Bottom - Available Qty highlight
                        ],
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, size: 14, color: AppColors.primaryColor),
                          const SizedBox(width: 6),
                          Text(
                            "Available: ${product.totalQty}",
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryColor),
                          ),
                        ],
                      ),
                    ),
                    Spacer(),
                    Material(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: AppColors.primaryColor, width: 1.5),
                      ),
                      child: InkWell(
                        onTap: () async {
                          _showQuickAddBottomSheet(product);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          // The border is now on the Material widget's shape
                          // If you still need decoration here, be careful not to override the border visually.
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_shopping_cart_rounded, size: 18, color: AppColors.primaryColor),
                              const SizedBox(width: 6),
                              Text(
                                "Add",
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryColor),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 6),
          Text(
            "$label: ",
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[700]),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'N/A' : value,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey[800]),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  // Add this method to your _ProductScreenState class

  // USAGE: In _buildProductListItem method, replace the InkWell's onTap with:
  // onTap: () => _showQuickAddBottomSheet(product),

  // Add this method to your _ProductScreenState class

  // Add this method to your _ProductScreenState class

  void _showQuickAddBottomSheet(ProductItem product) {
    final TextEditingController quantityController = TextEditingController();
    final TextEditingController unitPriceController = TextEditingController();
    final RxString quantityError = RxString("");
    final RxString priceError = RxString("");
    final RxString selectedCount = RxString("");
    final RxInt selectedStock = RxInt(int.tryParse(product.totalQty) ?? 0);
    final RxBool isCountSelected = RxBool(false);

    // Initialize count if available
    if (product.countWiseQty.isNotEmpty) {
      final firstCount = product.countWiseQty.first;
      selectedCount.value = firstCount.count;
      selectedStock.value = firstCount.countQty;
      isCountSelected.value = true;
    }

    Get.bottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.white,
      ignoreSafeArea: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      SafeArea(
        bottom: true,
        top: false,
        right: false,
        left: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.itemName,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(onPressed: () => Get.back(), icon: const Icon(Icons.close), padding: EdgeInsets.zero, constraints: const BoxConstraints()),
                  ],
                ),
                const SizedBox(height: 16),
                // Stock Status
                Obx(
                  () => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primaryColor),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.inventory, color: AppColors.primaryColor, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'Count Wise Available: ${selectedStock.value} ${product.uom}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: controller.getStockStatusColor(product.stockType), borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            controller.getStockStatus(product.stockType),
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildBillToDropdown(),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Obx(
                        () => TextFormField(
                          controller: quantityController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          onChanged: (val) {
                            final qty = int.tryParse(val);
                            if (val.isEmpty) {
                              quantityError.value = "Required";
                            } else if (qty == null || qty <= 0) {
                              quantityError.value = "Invalid";
                            } else if (qty > selectedStock.value) {
                              quantityError.value = "Exceeds stock";
                            } else {
                              quantityError.value = "";
                            }
                          },
                          decoration: InputDecoration(
                            labelText: 'Quantity',
                            labelStyle: TextStyle(color: Colors.grey[600]),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.primaryColor, width: 2),
                            ),
                            filled: true,
                            fillColor: AppColors.softGrey,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            errorText: quantityError.value.isNotEmpty ? quantityError.value : null,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: Obx(
                        () => TextFormField(
                          controller: unitPriceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')), LengthLimitingTextInputFormatter(7)],
                          onChanged: (val) {
                            if (val.isEmpty) {
                              priceError.value = "Required";
                            } else if (double.tryParse(val) == null || double.parse(val) <= 0) {
                              priceError.value = "Invalid price";
                            } else {
                              priceError.value = "";
                            }
                          },
                          decoration: InputDecoration(
                            labelText: 'Unit Price',
                            labelStyle: TextStyle(color: Colors.grey[600]),
                            prefixText: '₹ ',
                            prefixStyle: const TextStyle(color: AppColors.primaryColor, fontWeight: FontWeight.w600),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.primaryColor, width: 2),
                            ),
                            filled: true,
                            fillColor: AppColors.softGrey,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            errorText: priceError.value.isNotEmpty ? priceError.value : null,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (product.countWiseQty.isNotEmpty) ...[
                  Obx(() {
                    return DropdownButtonFormField2<String>(
                      isExpanded: true,
                      value: selectedCount.value.isNotEmpty ? selectedCount.value : null,
                      items: product.countWiseQty.map((variant) {
                        return DropdownMenuItem<String>(
                          value: variant.count,
                          child: Text(
                            variant.count == 'nocount' ? 'No Count' : variant.count,
                            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: Colors.black87),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          selectedCount.value = value;
                          final selectedVariant = product.countWiseQty.firstWhere((v) => v.count == value);
                          selectedStock.value = selectedVariant.countQty;
                          isCountSelected.value = true;
                          quantityError.value = "";
                        }
                      },
                      decoration: InputDecoration(
                        labelText: "Available Count",
                        labelStyle: TextStyle(color: Colors.grey[600]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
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
                  const SizedBox(height: 16),
                ],
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      // Validate inputs
                      bool isValid = true;
                      final qty = int.tryParse(quantityController.text);
                      final price = double.tryParse(unitPriceController.text);

                      if (quantityController.text.isEmpty) {
                        quantityError.value = "Required";
                        isValid = false;
                      } else if (qty == null || qty <= 0) {
                        quantityError.value = "Invalid";
                        isValid = false;
                      } else if (qty > selectedStock.value) {
                        quantityError.value = "Exceeds stock";
                        isValid = false;
                      }

                      if (unitPriceController.text.isEmpty) {
                        priceError.value = "Required";
                        isValid = false;
                      } else if (price == null || price <= 0) {
                        priceError.value = "Invalid";
                        isValid = false;
                      }

                      if (product.countWiseQty.isNotEmpty && selectedCount.value.isEmpty) {
                        CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please select count", backgroundColor: Colors.red);
                        return;
                      }

                      if (!isValid) return;

                      List<CartItem> cartList = await CartDatabase.instance.getCartItems();
                      final isCartEmpty = cartList.isEmpty;
                      final taxValue = isCartEmpty ? 0 : double.tryParse(cartList[0].tax) ?? 0;
                      final isTaxable = taxValue > 0;
                      final taxValueProduct = double.tryParse(product.tax) ?? 0;
                      final isTaxableProduct = taxValueProduct > 0;

                      if (isCartEmpty || isTaxable == isTaxableProduct) {
                        if (salesInvoicecontroller.selectedBillToParty.value == null) {
                          CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please Select Bill To Party", backgroundColor: Colors.red);
                        } else {
                          controller.addToCart(
                            product.itemId.toString(),
                            product.itemName,
                            qty!,
                            price!,
                            selectedCount.value,
                            product,
                            salesInvoicecontroller.selectedBillToParty.value,
                          );
                          controller.loadCart();
                        }
                      } else {
                        CustomSnackBarHelper.showGetXCustomSnackBar(
                          message: "Cannot add taxable and non-taxable items together",
                          backgroundColor: Colors.red,
                        );
                      }
                    },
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
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    ).then((_) {
      quantityController.dispose();
      unitPriceController.dispose();
    });
  }

  Widget _buildBillToDropdown() {
    for (var party in salesInvoicecontroller.billToList) {
      debugPrint(
        'PartyId: ${party.partyId}, PartyName: ${party.partyName}, '
        'Suspended: ${party.isPartySuspended}, InActive: ${party.isPartyInActive}',
      );
    }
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
          debugPrint("party!.partyName ${party!.partyName}");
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

  Widget _buildCompactInfoRow(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              '$label:',
              style: TextStyle(fontSize: 11, color: Colors.grey[700], fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 11, color: Colors.black87, fontWeight: FontWeight.w500),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              "$title :",
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 10),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(value, overflow: TextOverflow.ellipsis, maxLines: 1, textAlign: TextAlign.end, style: const TextStyle(fontSize: 10)),
          ),
        ],
      ),
    );
  }

  Widget _buildProductGridItem(ProductItem product) {
    double currentPrice = double.tryParse(product.guidePrice.replaceAll(',', '')) ?? 0.0;
    String dummyOriginalPrice = (currentPrice * 1.2).toStringAsFixed(0);
    String dummyDiscountPercentage = '20';

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
      ),
      child: InkWell(
        onTap: () => Get.toNamed(AppRoutes.productDetails, arguments: product)?.then((value) => controller.loadCart()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.0),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12.0)),
                    child: Stack(
                      children: [
                        product.image.isNotEmpty
                            ? Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12.0),
                                  border: Border.all(color: Colors.grey.shade300),
                                  color: Colors.white,
                                ),
                                child: Image.network(
                                  product.image,
                                  fit: BoxFit.contain,
                                  width: double.infinity,
                                  height: double.infinity,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12.0),
                                      border: Border.all(color: Colors.grey.shade300),
                                      color: Colors.white,
                                    ),
                                    child: const Center(child: Icon(Icons.image_not_supported, color: Colors.grey, size: 40)),
                                  ),
                                ),
                              )
                            : Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12.0),
                                  border: Border.all(color: Colors.grey.shade300),
                                  color: Colors.white,
                                ),
                                child: const Center(child: Icon(Icons.inventory_2, color: Colors.grey, size: 40)),
                              ),

                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: controller.getStockStatusColor(product.stockType),
                              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(12), topRight: Radius.circular(12)),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Text(
                              controller.getStockStatus(product.stockType),
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      product.itemName,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        const Text(
                          'Guide Price ₹ ',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        Text(
                          product.guidePrice,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        const SizedBox(width: 6),
                        if (currentPrice > 0)
                          Text(
                            ' ₹$dummyOriginalPrice',
                            style: TextStyle(color: Colors.grey[600], fontSize: 10, decoration: TextDecoration.lineThrough),
                          ),
                        const SizedBox(width: 6),
                        if (currentPrice > 0)
                          Text(
                            '$dummyDiscountPercentage% off',
                            style: const TextStyle(color: AppColors.primaryColor, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _buildInfoRow("Origin", product.originName),
                    _buildInfoRow("Brand", product.brandName),
                    _buildInfoRow("Class", product.condition),
                    _buildInfoRow("Count", product.count.replaceAll('~|~', ', ')),
                    _buildInfoRow("UoM", product.uom),
                    _buildInfoRow("Total Qty", product.totalQty),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showClearCartConfirmationDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text('Are you sure you want to clear your cart?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              CartDatabase.instance.clearCart();
              controller.loadCart();
              Get.back();
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Future<void> dispose() async {
    _scrollController.dispose();
    _debounce?.cancel();
    _categoryScrollController.dispose();
    if (Get.isRegistered<ProductController>()) {
      Get.delete<ProductController>();
    }
    if (Get.isRegistered<CategoryController>()) {
      Get.delete<CategoryController>();
    }
    super.dispose();
  }

  Widget _buildCompactDetail(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 10, color: Colors.grey[500], fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 11, color: Colors.black87, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suri_agro_fresh/controller/home_controller.dart';
import 'package:suri_agro_fresh/routes/app_routes.dart';
import 'package:suri_agro_fresh/ui/category_screen.dart';
import 'package:suri_agro_fresh/ui/order_history_screen.dart';
import 'package:suri_agro_fresh/ui/product_screen.dart';
import 'package:suri_agro_fresh/ui/sales_invoice_screen2.dart';
import 'package:suri_agro_fresh/utils/app_color.dart';
import 'package:suri_agro_fresh/utils/preference_utils.dart';

import '../controller/product_controller.dart';
import '../controller/sales_invoice_controller.dart';
import '../helper/cart_database.dart';
import '../utils/custom_appbar.dart';
import '../utils/custom_page_nav.dart';
import '../utils/custom_snackbar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final HomeController unitsController = Get.put(HomeController());
  final ProductController controller = Get.put(ProductController());
  final salesInvoicecontroller = Get.put(SalesInvoiceController());
  late AnimationController animationController;

  @override
  void initState() {
    super.initState();
    controller.loadCart();
    animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    animationController.forward();
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      right: false,
      left: false,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: customAppBar(
          leading: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(onTap: () => showUnitChangeDialog(), child: Icon(Icons.swap_horiz, size: 25)),
              Text(
                PreferenceUtils.getUnitName(),
                style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                // Optional: Center the text content itself
                overflow: TextOverflow.visible,
                softWrap: false,
                maxLines: 1,
              )
            ],
          ),
          actions: [
            PopupMenuButton<String>(
              color: Colors.white,
              icon: const Icon(Icons.person),
              offset: const Offset(0, 45),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 8,
              shadowColor: Colors.black26,
              onSelected: (value) {
                if (value == 'logout') {
                  handleLogout(context);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  enabled: false,
                  height: 48,
                  child: Container(
                    width: 280,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.primaryColor,
                          child: const Icon(Icons.person, size: 18, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                PreferenceUtils.getLoginUserName(),
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${PreferenceUtils.getUnitName()} Unit',
                                style: TextStyle(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w400),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const PopupMenuDivider(height: 1),
                PopupMenuItem<String>(
                  value: 'logout',
                  height: 48,
                  child: SizedBox(
                    width: 280,
                    child: Row(
                      children: [
                        Icon(Icons.logout_rounded, size: 18, color: Colors.red[600]),
                        const SizedBox(width: 12),
                        Text(
                          'Logout',
                          style: TextStyle(color: Colors.red[600], fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  animatedFeatureCard(
                    'Product Catalog',
                    Icons.category_rounded,
                    Colors.green,
                    'Browse the catalog and add desired products to cart.',
                    ProductScreen(),
                    0,
                  ),
                  animatedFeatureCard(
                    'Generate Invoice',
                    Icons.receipt_long_rounded,
                    Colors.brown,
                    'View cart items and generate invoices easily.',
                    const SalesInvoiceScreen2(),
                    1,
                  ),
                  animatedFeatureCard(
                    'Invoice History',
                    Icons.list_alt_rounded,
                    Colors.blue,
                    'Track and manage your orders, history, and invoices easily.',
                    const OrderHistoryScreen(),
                    2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget animatedFeatureCard(String title, IconData icon, Color color, String subtitle, Widget nextScreen, int index) {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(
        CurvedAnimation(
          parent: animationController,
          curve: Interval(index * 0.2, 0.6 + (index * 0.2), curve: Curves.easeOutCubic),
        ),
      ),
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: animationController,
          curve: Interval(index * 0.2, 0.6 + (index * 0.2), curve: Curves.easeIn),
        ),
        child: Padding(padding: const EdgeInsets.only(bottom: 16), child: featureCard(title, icon, color, subtitle, nextScreen)),
      ),
    );
  }

  Widget featureCard(String title, IconData icon, Color color, String subtitle, Widget nextScreen) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.of(context)
              .push(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: Offset(0.2, 0),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                        child: child,
                      ),
                    );
                  },
                  transitionDuration: Duration(milliseconds: 400),
                ),
              )
              .then((value) => controller.loadCart());
          // NavigationUtils.pushWithFadeSlideTransition(context: context, page: nextScreen);
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            // gradient: LinearGradient(
            //   colors: [Colors.white, color.withOpacity(0.05)],
            //   begin: Alignment.topLeft,
            //   end: Alignment.bottomRight,
            // ),
            border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
            // boxShadow: [
            //   BoxShadow(
            //     color: color.withOpacity(0.15),
            //     blurRadius: 15,
            //     offset: const Offset(0, 5),
            //   ),
            // ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [color.withValues(alpha: 0.8), color], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 4))],
                ),
                child: Icon(icon, size: 32, color: Colors.white),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.3)),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Icon(Icons.arrow_forward_ios_rounded, size: 20, color: color.withValues(alpha: 0.6)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showUnitChangeDialog() {
    Get.bottomSheet(
      Obx(
        () => Container(
          padding: const EdgeInsets.all(20.0),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 20),
              const Text('Change Unit', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: unitsController.unitList.length,
                  itemBuilder: (context, index) {
                    var unit = unitsController.unitList[index];
                    bool isSelected =  PreferenceUtils.getUnitName() == unit.unitName;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryColor.withValues(alpha: 0.1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isSelected ? AppColors.primaryColor : Colors.grey.withValues(alpha: 0.2), width: isSelected ? 2 : 1),
                      ),
                      child: ListTile(
                        title: Text(
                          unit.unitName,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            color: isSelected ? AppColors.primaryColor : Colors.black87,
                          ),
                        ),
                        trailing: isSelected ? Icon(Icons.check_circle, color: AppColors.primaryColor) : null,
                        onTap: () {
                          unitsController.selectUnit(unit);
                          controller.loadCart();
                          salesInvoicecontroller.selectedBillToParty.value = null;
                          Get.back();
                          CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Switched to ${unit.unitName}', backgroundColor: Colors.green);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> handleLogout(BuildContext context) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: const Icon(Icons.logout_rounded, size: 32, color: Colors.red),
            ),
            const SizedBox(height: 16),
            const Text('Logout', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Are you sure you want to logout?',
              style: TextStyle(fontSize: 14, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Logout', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await PreferenceUtils.clearAllPreferences();
      await CartDatabase.instance.clearCart();
      Get.offAllNamed(AppRoutes.initial);
    }
  }
}

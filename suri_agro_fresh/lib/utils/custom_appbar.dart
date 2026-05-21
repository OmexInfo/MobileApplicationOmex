import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suri_agro_fresh/controller/product_controller.dart';
import 'package:suri_agro_fresh/routes/app_routes.dart';
import 'package:suri_agro_fresh/utils/app_color.dart';

PreferredSizeWidget customAppBar({String? title, Widget? leading, List<Widget>? actions, bool showCart = true}) {
  List<Widget> defaultActions = [];

  if (showCart) {
    // Only put controller if cart is needed
    final ProductController controller = Get.put(ProductController());
    defaultActions.add(
      Obx(
        () => _CartBadgeButton(
          itemCount: controller.cartList.length,
          onTap: () => Get.toNamed(AppRoutes.salesInvoice2)?.then((value) => controller.loadCart()),
        ),
      ),
    );
  }

  if (actions != null) {
    defaultActions.addAll(actions);
  }

  return AppBar(
    elevation: 4,
    centerTitle: true,
    leadingWidth: 100,
    leading: leading,
    actions: defaultActions.isNotEmpty
        ? [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Row(mainAxisSize: MainAxisSize.min, children: defaultActions),
            ),
          ]
        : null,
    backgroundColor: Colors.transparent,
    flexibleSpace: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryColor.shade400, AppColors.primaryColor.shade600],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ),
      ),
    ),
    title: _buildTitle(title),
  );
}

Widget _buildTitle(String? title) {
  if (title != null && title.isNotEmpty) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/images/splash_logo.png', height: 32, fit: BoxFit.contain),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            title,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 18, letterSpacing: 0.5),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  return Image.asset('assets/images/splash_logo.png', height: 36, fit: BoxFit.contain);
}

class _CartBadgeButton extends StatelessWidget {
  final int itemCount;
  final VoidCallback onTap;

  const _CartBadgeButton({required this.itemCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.shopping_cart, color: Colors.white, size: 26),
              if (itemCount > 0)
                Positioned(
                  top: -6,
                  right: -6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red.shade600,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2))],
                    ),
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Text(
                      itemCount > 99 ? '99+' : itemCount.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

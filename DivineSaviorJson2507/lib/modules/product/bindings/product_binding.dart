import 'package:get/get.dart';
import '../controllers/fullscreen_product_view_controller.dart';
import '../../../data/repositories/product_repository.dart';

class ProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductRepository>(() => ProductRepository());
    Get.lazyPut<FullscreenProductViewController>(() => FullscreenProductViewController(productRepository: Get.find()));
  }
}

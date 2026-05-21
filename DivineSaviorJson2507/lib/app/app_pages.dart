import 'package:divine_savior_2507/modules/home/views/home_view.dart';
import 'package:get/get.dart';

import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/change_password_view.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/dashboard/bindings/dashboard_binding.dart';
import '../modules/dashboard/views/dashboard_view.dart';
import '../modules/doctor/bindings/doctor_binding.dart';
import '../modules/doctor/views/add_doctor_view.dart';
import '../modules/doctor/views/edit_doctor_view.dart';
import '../modules/notification/bindings/notification_binding.dart';
import '../modules/notification/views/notification_view1.dart';
import '../modules/product/bindings/product_binding.dart';
import '../modules/product/views/fullscreen_product_view.dart';
import '../modules/product/views/product_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import 'app_routes.dart';

abstract class AppPages {
  static final routes = [
    GetPage(name: AppRoutes.splash, page: () => const SplashView(), binding: SplashBinding()),
    GetPage(name: AppRoutes.login, page: () => LoginView(), binding: AuthBinding()),
    GetPage(
      name: AppRoutes.changePassword,
      page: () => const ChangePasswordView(),
      binding: AuthBinding(),
    ),
    GetPage(name: AppRoutes.dashboard, page: () => DashboardView(), binding: DashboardBinding()),
    GetPage(name: AppRoutes.addDoctor, page: () => const AddDoctorView(), binding: DoctorBinding()),
    GetPage(
      name: AppRoutes.editDoctor,
      page: () => EditDoctorView(doctor: Get.arguments),
      binding: DoctorBinding(),
    ),
    GetPage(
      name: AppRoutes.notification,
      page: () => NotificationView1(),
      binding: NotificationBinding(),
    ),
    GetPage(name: AppRoutes.visual, page: () => ProductView(), binding: ProductBinding()),
    GetPage(
      name: AppRoutes.fullScreenProductView,
      page: () => FullscreenProductView(doctorDetails: Get.arguments),
      binding: ProductBinding(),
    ),
    GetPage(name: AppRoutes.profile, page: () => ProfileView(), binding: ProfileBinding()),
    GetPage(name: AppRoutes.home, page: () => HomeView(), binding: ProfileBinding()),
  ];
}

import 'package:get/get.dart';
import 'package:seabird_cargo_terminals/app/modules/gp_confirmation/bindings/gp_confirmation_binding.dart';
import 'package:seabird_cargo_terminals/app/modules/gp_confirmation/views/gp_confirmation_view.dart';
import 'package:seabird_cargo_terminals/app/modules/gp_download/bindings/gp_download_binding.dart';
import 'package:seabird_cargo_terminals/app/modules/gp_download/views/gp_download_view.dart';
import 'package:seabird_cargo_terminals/app/modules/login/login_binding.dart';
import 'package:seabird_cargo_terminals/app/modules/login/login_view.dart';
import 'package:seabird_cargo_terminals/app/modules/splash/views/splash_view.dart';
import '../modules/home/home_view.dart';
import '../modules/home/home_binding.dart';
import 'app_routes.dart';

class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => SplashScreenView(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => LoginViewScreen(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.gpConfirmation,
      page: () => GPConfirmationView(),
      binding: GPConfirmationBinding(),
    ),
 GetPage(
      name: AppRoutes.gpDownload,
      page: () => GpDownloadView(),
      binding: GPCDownloadBinding(),
    ),
  ];
}

import 'package:flutter/material.dart';
import 'package:prosis_pro/routes/route_args.dart';
import 'package:prosis_pro/ui/engine_article/engine_article_screen.dart';
import 'package:prosis_pro/ui/shop_tools/shop_tools_screen.dart';
import '../ui/bulletin/bulletin_search_screen.dart';
import '../ui/dashboard/dashboard_screen.dart';
import '../ui/engine_spec/engine_spec_details_screen.dart';
import '../ui/engine_spec/engine_spec_screen.dart';
import '../ui/login/login_screen.dart';
import '../ui/shop_counter/customers_details_screen.dart';
import '../ui/shop_counter/job_detail_screen.dart';
import '../ui/shop_counter/shop_counter_screen.dart';
import '../ui/shop_tools/work_sheet_details_screen.dart';
import '../ui/splash_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String enginespec = '/enginespec';
  static const String enginespecdetails = '/enginespecdetails';
  static const String bulletinsearch = '/bulletinsearch';
  static const String shopcounter = '/shopcounter';
  static const String customersdetails = '/customersdetails';
  static const String jobdetail = '/jobdetail';
  static const String shoptools = '/shoptools';
  static const String enginearticle = '/enginearticle';
  static const String worksheetsdetails = '/worksheetsdetails';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case initial:
        return MaterialPageRoute(builder: (_) => SplashScreen());

      case login:
        return MaterialPageRoute(builder: (_) => LoginScreen());

      case dashboard:
        return MaterialPageRoute(builder: (_) => DashboardScreen());

      case enginespec:
        return MaterialPageRoute(
          builder: (_) => EngineSpecScreen(
            args: EngineSpecSearchArgs.fromSettings(settings.arguments),
          ),
        );

      case enginespecdetails:
        return MaterialPageRoute(
          builder: (_) => EngineSpecDetailsScreen(
            args: EngineSpecDetailsArgs.fromSettings(settings.arguments),
          ),
        );

      case bulletinsearch:
        return MaterialPageRoute(builder: (_) => BulletinSearchScreen());

      case shopcounter:
        return MaterialPageRoute(builder: (_) => ShopCounterScreen());

      case customersdetails:
        return MaterialPageRoute(
          builder: (_) => CustomersDetailsScreen(
            args: CustomersDetailsArgs.fromSettings(settings.arguments),
          ),
        );

      case jobdetail:
        return MaterialPageRoute(
          builder: (_) => JobDetailScreen(
            args: JobDetailArgs.fromSettings(settings.arguments),
          ),
        );

      case shoptools:
        return MaterialPageRoute(builder: (_) => ShopToolsScreen());

      case enginearticle:
        return MaterialPageRoute(builder: (_) => EngineArticleScreen());

      case worksheetsdetails:
        return MaterialPageRoute(
          builder: (_) => WorkSheetsDetailsScreen(
            args: WorkSheetsDetailsArgs.fromSettings(settings.arguments),
          ),
        );

      default:
        return _errorRoute('Error: Unknown route: ${settings.name}');
    }
  }

  static Route<dynamic> _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (_) {
        return Scaffold(
          appBar: AppBar(title: const Text('Error')),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),
            ),
          ),
        );
      },
    );
  }
}

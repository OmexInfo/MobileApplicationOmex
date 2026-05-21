import 'package:flutter/foundation.dart';
import 'package:prosis_pro/core/app_config.dart';
import 'package:prosis_pro/core/app_navigator.dart';
import 'package:prosis_pro/data/auth/auth_repository.dart';
import 'package:prosis_pro/data/auth/auth_token_store.dart';
import 'package:prosis_pro/data/articles/articles_repository.dart';
import 'package:prosis_pro/data/bulletin/bulletin_repository.dart';
import 'package:prosis_pro/data/dashboard/dashboard_repository.dart';
import 'package:prosis_pro/data/engine/engine_repository.dart';
import 'package:prosis_pro/data/network/api_client.dart';
import 'package:prosis_pro/data/shop_counter/customers_repository.dart';
import 'package:prosis_pro/data/shop_tools/shop_tools_repository.dart';
import 'package:prosis_pro/routes/app_routes.dart';

/// Application-wide services. Call [initialize] from `main` before `runApp`.
abstract final class AppServices {
  static late final AuthTokenStore authTokenStore;
  static late final ApiClient? apiClient;
  static late final AuthRepository authRepository;
  static late final DashboardRepository dashboardRepository;
  static late final BulletinRepository bulletinRepository;
  static late final EngineRepository engineRepository;
  static late final ArticlesRepository articlesRepository;
  static late final CustomersRepository customersRepository;
  static late final ShopToolsRepository shopToolsRepository;

  static var _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    authTokenStore = AuthTokenStore();
    if (AppConfig.hasBackend) {
      apiClient = ApiClient(
        readAccessToken: () => authTokenStore.readAccessToken(),
        onUnauthorized: () async {
          await authTokenStore.clear();
          final nav = appNavigatorKey.currentState;
          if (nav != null && nav.mounted) {
            nav.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
          }
        },
      );
    } else {
      apiClient = null;
    }
    authRepository = AuthRepository(tokenStore: authTokenStore, apiClient: apiClient);
    dashboardRepository = DashboardRepository(apiClient: apiClient);
    bulletinRepository = BulletinRepository(apiClient: apiClient);
    engineRepository = EngineRepository(apiClient: apiClient);
    articlesRepository = ArticlesRepository(apiClient: apiClient);
    customersRepository = CustomersRepository(apiClient: apiClient);
    shopToolsRepository = ShopToolsRepository(apiClient: apiClient);
    if (kDebugMode && !AppConfig.hasBackend) {
      debugPrint(
        'Auth API: set API_BASE_URL for ProsisPro login/forgot-password, e.g.\n'
        '  flutter run --dart-define=API_BASE_URL=http://192.168.0.27/ProsisPro_API',
      );
    }
    _initialized = true;
  }
}

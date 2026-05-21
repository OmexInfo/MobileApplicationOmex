import 'package:flutter/material.dart';
import 'package:suri_agro_fresh/model/invoice_response.dart';
import 'package:suri_agro_fresh/model/product_item.dart';
import 'package:suri_agro_fresh/ui/category_screen.dart';
import 'package:suri_agro_fresh/ui/home_screen.dart';
import 'package:suri_agro_fresh/ui/invoice_details_screen.dart';
import 'package:suri_agro_fresh/ui/login_screen.dart';
import 'package:suri_agro_fresh/ui/order_history_screen.dart';
import 'package:suri_agro_fresh/ui/order_invoice_details_screen.dart';
import 'package:suri_agro_fresh/ui/product_details_screen.dart';
import 'package:suri_agro_fresh/ui/product_screen.dart';
import 'package:suri_agro_fresh/ui/sales_invoice_screen2.dart';
import 'package:suri_agro_fresh/ui/select_invoice_screen.dart';
import 'package:suri_agro_fresh/ui/splash_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String login = '/login';
  static const String home = '/home';
  static const String category = '/category';
  static const String products = '/products';
  static const String productDetails = '/product-details';
  static const String orderHistory = '/order-history';
  static const String orderHistoryDetails = '/order-history-details';
  static const String salesInvoice2 = '/sales-invoice2';
  static const String invoiceDetails = '/invoice-details';
  static const String selectInvoiceScreen = '/selectInvoiceScreen';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      case initial:
        return MaterialPageRoute(builder: (_) => SplashScreen());

      case login:
        return MaterialPageRoute(builder: (_) => LoginScreen());

      case home:
        return MaterialPageRoute(builder: (_) => HomeScreen());

      case products:
        if (args is int) {
          return MaterialPageRoute(builder: (_) => ProductScreen());
        }
        return _errorRoute('Error: ProductItem arguments missing or invalid for ItemID');

      case category:
        return MaterialPageRoute(builder: (_) => CategoryScreen());

      case productDetails:
        if (args is ProductItem) {
          return MaterialPageRoute(builder: (_) => ProductDetailsScreen(product: args));
        }
        return _errorRoute(
          'Error: ProductItem arguments missing or invalid for ProductDetailsScreen',
        );

      case orderHistory:
        return MaterialPageRoute(builder: (_) => OrderHistoryScreen());

      case orderHistoryDetails:
        if (args is InvoiceResponse) {
          return MaterialPageRoute(builder: (_) => OrderInvoiceDetailsScreen(invoice: args));
        }
        return _errorRoute('Error: Invalid arguments for orderHistoryDetails');
      case salesInvoice2:
        return MaterialPageRoute(builder: (_) => SalesInvoiceScreen2());

      case selectInvoiceScreen:
        if (args is List<String>) {
          return MaterialPageRoute(builder: (_) => SelectInvoiceScreen(argList: args));
        }
        return _errorRoute('Error: Invoice arguments missing or invalid for SelectInvoiceScreen');

      case invoiceDetails:
        if (args is InvoiceResponse) {
          return MaterialPageRoute(builder: (_) => InvoiceDetailsScreen(invoice: args));
        }
        return _errorRoute('Error: Invoice arguments missing or invalid for InvoiceDetailsScreen');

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

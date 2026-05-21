import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:prosis_pro/core/app_navigator.dart';
import 'package:prosis_pro/core/screen_capture_feedback.dart';
import 'package:prosis_pro/core/locale_controller.dart';
import 'package:prosis_pro/l10n/app_localizations.dart';
import 'package:prosis_pro/l10n/locale_resolution.dart';
import 'package:prosis_pro/routes/app_routes.dart';
import 'package:prosis_pro/theme/app_theme.dart';
import 'package:screen_protector/screen_protector.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MyApp());
  unawaited(LocaleController.instance.load());
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(_setupScreenProtection());
  });
}

Future<void> _setupScreenProtection() async {
  if (kIsWeb) return;
  await Future<void>.delayed(const Duration(milliseconds: 1200));
  await installScreenCaptureFeedback();
  await ScreenProtector.preventScreenshotOff();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return GetMaterialApp(
          navigatorKey: appNavigatorKey,
          onGenerateTitle: (context) =>
              AppLocalizations.of(context)?.dashToolBarTitle ?? 'Prosis Pro',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
          locale: LocaleController.instance.localeOverride,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          localeListResolutionCallback: appLocaleListResolution,
          onGenerateRoute: AppRoutes.generateRoute,
          initialRoute: AppRoutes.initial,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(1.0),
                platformBrightness: Brightness.light,
              ),
              child: child!,
            );
          },
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

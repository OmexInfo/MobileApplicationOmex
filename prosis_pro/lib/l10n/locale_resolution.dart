import 'package:flutter/material.dart';

import 'package:prosis_pro/l10n/app_localizations.dart';

/// Use as [WidgetsApp.localeListResolutionCallback] when [supportedLocales]
/// is [AppLocalizations.supportedLocales].
Locale? appLocaleListResolution(List<Locale>? locales, Iterable<Locale> supported) {
  if (locales == null || locales.isEmpty) {
    return supported.first;
  }
  for (final device in locales) {
    for (final s in supported) {
      if (s.languageCode == device.languageCode) {
        return s;
      }
    }
  }
  return const Locale('en');
}

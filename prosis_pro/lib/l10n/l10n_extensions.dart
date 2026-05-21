import 'package:flutter/widgets.dart';

import 'package:prosis_pro/l10n/app_localizations.dart';

extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

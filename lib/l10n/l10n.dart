import 'package:flutter/widgets.dart';
import 'package:field_sync/l10n/app_localizations.dart';
import 'package:field_sync/l10n/app_localizations_en.dart';

export 'package:field_sync/l10n/app_localizations.dart';

extension LocalizedContext on BuildContext {
  /// The app's text in the current language.
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      AppLocalizationsEn();
}

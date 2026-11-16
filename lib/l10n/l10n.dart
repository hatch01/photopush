import 'package:flutter/widgets.dart';

import '../models/models.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension PinColorL10n on PinColor {
  String label(AppLocalizations l10n) => switch (this) {
    PinColor.black => l10n.pinColorBlack,
    PinColor.white => l10n.pinColorWhite,
    PinColor.green => l10n.pinColorGreen,
    PinColor.yellow => l10n.pinColorYellow,
    PinColor.blue => l10n.pinColorBlue,
    PinColor.purple => l10n.pinColorPurple,
  };
}

String formatBytes(AppLocalizations l10n, int bytes) {
  if (bytes < 1024) return l10n.sizeBytes('${bytes < 0 ? 0 : bytes}');
  if (bytes < 1024 * 1024) {
    return l10n.sizeKilobytes((bytes / 1024).toStringAsFixed(1));
  }
  return l10n.sizeMegabytes((bytes / (1024 * 1024)).toStringAsFixed(1));
}

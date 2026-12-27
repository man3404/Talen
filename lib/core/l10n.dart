import 'package:flutter/widgets.dart';

import '../data/models.dart';
import 'app_state.dart';
import 'strings.dart';
import 'strings_auth.dart';
import 'strings_extra.dart';
import 'strings_safety.dart';
import 'strings_verify.dart';

/// ترجمة بسيطة: context.t('key') — تدعم العربية والإنجليزية والفرنسية
extension L10nX on BuildContext {
  AppState get app => AppScope.of(this);

  String t(String key, [Map<String, Object>? args]) {
    final lang = AppScope.of(this).lang;
    final entry = kStrings[key] ?? kStringsExtra[key] ?? kStringsVerify[key] ?? kStringsAuth[key] ?? kStringsSafety[key];
    var text = entry == null ? key : entry[lang == 'en' ? 1 : (lang == 'fr' ? 2 : 0)];
    if (args != null) {
      args.forEach((k, v) => text = text.replaceAll('{$k}', '$v'));
    }
    return text;
  }

  /// "14 سنة" / "14 yrs" / "14 ans"
  String years(int n) => t('age_years', {'n': n});

  String playerCity(Player p) => '${t(p.cityKey)}, ${t(p.countryKey)}';

  String videoTitle(PlayerVideo v) => v.customTitle ?? t(v.titleKey);

  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}

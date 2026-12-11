import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_waifu_playground/presentation/providers/storage_provider.dart';

/// Idiomas soportados por la app.
const List<Locale> supportedLocales = [
  Locale('en'),
  Locale('es'),
  Locale('fr'),
  Locale('it'),
  Locale('zh'),
];

/// Nombre nativo de cada idioma (autónimo, invariante entre idiomas).
const Map<String, String> languageNames = {
  'en': 'English',
  'es': 'Español',
  'fr': 'Français',
  'it': 'Italiano',
  'zh': '简体中文',
};

const String _prefsKey = 'app_locale_code';

/// Idioma actual de la app, persistido en SharedPreferences.
final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final code = ref.watch(sharedPrefsProvider).getString(_prefsKey);
    if (code != null && supportedLocales.any((l) => l.languageCode == code)) {
      return Locale(code);
    }
    return const Locale('en');
  }

  Future<void> setLocale(Locale locale) async {
    if (!supportedLocales.any((l) => l.languageCode == locale.languageCode)) {
      return;
    }
    state = Locale(locale.languageCode);
    await ref
        .read(sharedPrefsProvider)
        .setString(_prefsKey, locale.languageCode);
  }
}

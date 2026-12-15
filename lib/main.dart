import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_waifu_playground/app/router.dart';
import 'package:my_waifu_playground/app/theme.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';
import 'package:my_waifu_playground/core/services/notification_service.dart';
import 'package:my_waifu_playground/core/services/sound_service.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/providers/locale_provider.dart';
import 'package:my_waifu_playground/presentation/providers/storage_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  AppHaptics.enabled = prefs.getBool('haptics_enabled') ?? true;

  runApp(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const MyApp(),
    ),
  );

  // Notificaciones locales en SEGUNDO PLANO: la app nunca espera a que
  // el plugin responda (un fallo o cuelgue ahí dejaba la app en el
  // splash nativo para siempre). Init tiene timeout interno y todo va
  // envuelto en try/catch dentro del servicio.
  final notifications = NotificationService(prefs);
  unawaited(() async {
    final launchRoute = await notifications.init(
      onTap: (route) => appRouter.push(route),
    );
    final savedLocale = prefs.getString('app_locale_code') ?? 'en';
    if (notifications.enabled) {
      await notifications.scheduleAll(localeCode: savedLocale);
    }
    final pending = launchRoute ?? notifications.consumeLaunchPayload();
    if (pending != null) {
      appRouter.push(pending);
    }
  }());
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Eagerly create the music service so BGM starts as soon as the app opens.
    ref.read(musicProvider);
    final locale = ref.watch(localeProvider);
    return MaterialApp.router(
      title: 'My Waifu Playground',
      theme: AppTheme.dark,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}

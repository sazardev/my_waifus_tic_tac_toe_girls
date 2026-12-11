import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/app/theme.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/domain/entities/store_item_model.dart';
import 'package:my_waifu_playground/presentation/providers/storage_provider.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/l10n/app_localizations_es.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';
import 'package:my_waifu_playground/presentation/screens/game/gift_box_screen.dart';
import 'package:my_waifu_playground/presentation/screens/settings/settings_screen.dart';
import 'package:my_waifu_playground/presentation/screens/waifu/waifu_profile_screen.dart';
import 'package:my_waifu_playground/presentation/widgets/app_surface.dart';
import 'package:my_waifu_playground/presentation/widgets/coin_display.dart';
import 'package:my_waifu_playground/presentation/widgets/kawaii_button.dart';
import 'package:my_waifu_playground/presentation/widgets/menu_row.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('AppTheme es plano: sin elevación en botones ni tarjetas', (
    tester,
  ) async {
    final theme = AppTheme.dark;
    expect(theme.cardTheme.elevation, 0);
    expect(
      theme.elevatedButtonTheme.style?.elevation?.resolve(<WidgetState>{}),
      0,
    );
    expect(theme.scaffoldBackgroundColor.toARGB32(), 0xFF171118);
  });

  testWidgets('CoinDisplay muestra el saldo y KawaiiButton respeta onTap', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Column(
            children: [
              const CoinDisplay(coins: 42),
              KawaiiButton(label: 'Play', onTap: () => taps++),
              const KawaiiButton(label: 'Disabled'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('42'), findsOneWidget);
    await tester.tap(find.text('Play'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(taps, 1);

    // El botón deshabilitado no responde.
    await tester.tap(find.text('Disabled'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(taps, 1);
  });

  testWidgets('MenuRow y PillTag se renderizan sin overflow', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: Column(
            children: [
              MenuRow(
                icon: Icons.storefront_outlined,
                title: 'Store',
                subtitle: 'Gallery & items',
              ),
              PillTag(label: 'Lv. 3'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Store'), findsOneWidget);
    expect(find.text('Lv. 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('La cajita: 5 toques abren la imagen', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const item = GalleryItem(
      assetPath: 'assets/images/waifus/sakura/nope.png',
      waifuId: 0,
      purchaseKey: 'test_item',
    );

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: GiftBoxScreen(item: item, waifu: allWaifus.first),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('A Gift for You'), findsOneWidget);
    expect(find.text('Tap the box to open'), findsOneWidget);
    expect(find.bySemanticsLabel('Open gift box'), findsOneWidget);

    // Cinco toques sobre la caja.
    final box = find.bySemanticsLabel('Open gift box');
    for (var i = 0; i < 5; i++) {
      await tester.tap(box);
      await tester.pump(const Duration(milliseconds: 400));
    }

    // Desaparición de la caja (420 ms) + partículas y reveal.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('New image unlocked'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('el perfil se renderiza en español sin overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final es = AppLocalizationsEs();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const WaifuProfileScreen(waifuId: 2),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 800));

    // Tagline de Hana en español, visible en la cabecera.
    expect(find.text(es.bio2Tagline), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(es.likesAndDislikes),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(es.likesAndDislikes), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ajustes: toggles y vibración persistida', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    AppHaptics.enabled = true;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Music'), findsOneWidget);
    expect(find.text('Sound effects'), findsOneWidget);
    expect(find.text('Vibration'), findsOneWidget);

    // El tercer switch es el de vibración: apagarlo persiste el gate.
    final vibrationSwitch = find.byType(Switch).at(2);
    await tester.tap(vibrationSwitch);
    await tester.pump(const Duration(milliseconds: 200));
    expect(AppHaptics.enabled, isFalse);
    expect(prefs.getBool('haptics_enabled'), isFalse);

    await tester.tap(vibrationSwitch);
    await tester.pump(const Duration(milliseconds: 200));
    expect(AppHaptics.enabled, isTrue);
    expect(prefs.getBool('haptics_enabled'), isTrue);
    expect(tester.takeException(), isNull);
  });
}

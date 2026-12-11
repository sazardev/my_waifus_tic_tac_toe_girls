import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/minigame_config.dart';
import 'package:my_waifu_playground/domain/entities/play_result.dart';
import 'package:my_waifu_playground/presentation/screens/game/game_config_screen.dart';
import 'package:my_waifu_playground/presentation/screens/game/game_result_screen.dart';
import 'package:my_waifu_playground/presentation/screens/game/game_screen.dart';
import 'package:my_waifu_playground/presentation/screens/game/free_mode_screen.dart';
import 'package:my_waifu_playground/presentation/screens/game/gift_box_screen.dart';
import 'package:my_waifu_playground/presentation/screens/game/waifu_select_screen.dart';
import 'package:my_waifu_playground/presentation/screens/history/history_screen.dart';
import 'package:my_waifu_playground/presentation/screens/waifu/waifu_profile_screen.dart';
import 'package:my_waifu_playground/presentation/screens/waifus/waifus_screen.dart';
import 'package:my_waifu_playground/presentation/screens/map/level_map_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/minigame_screen.dart';
import 'package:my_waifu_playground/presentation/screens/progress/progress_screen.dart';
import 'package:my_waifu_playground/presentation/screens/settings/language_screen.dart';
import 'package:my_waifu_playground/presentation/screens/settings/settings_screen.dart';
import 'package:my_waifu_playground/presentation/screens/splash/splash_screen.dart';
import 'package:my_waifu_playground/presentation/screens/store/store_screen.dart';

/// Transición de página del sistema: fundido suave con un leve
/// desplazamiento vertical (220ms). Sin dirección (no asume
/// adelante/atrás): funciona igual con `go` y con `push`.
CustomTransitionPage<void> _fadePage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.025),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      pageBuilder: (_, state) =>
          _fadePage(state: state, child: const SplashScreen()),
    ),
    // '/menu' now shows the Duolingo-style level map
    GoRoute(
      path: '/menu',
      pageBuilder: (_, state) =>
          _fadePage(state: state, child: const LevelMapScreen()),
    ),
    GoRoute(
      path: '/game/select',
      pageBuilder: (_, state) =>
          _fadePage(state: state, child: const FreeModeScreen()),
    ),
    GoRoute(
      path: '/game/config',
      pageBuilder: (context, state) {
        final setup = state.extra as GameSetupConfig?;
        return _fadePage(
          state: state,
          child: setup == null
              ? const WaifuSelectScreen()
              : GameConfigScreen(setup: setup),
        );
      },
    ),
    GoRoute(
      path: '/game/play',
      pageBuilder: (context, state) {
        final config = state.extra as GameConfig?;
        return _fadePage(
          state: state,
          child: GameScreen(config: config),
        );
      },
    ),
    GoRoute(
      path: '/game/minigame',
      pageBuilder: (context, state) {
        final config = state.extra as MiniGameConfig?;
        return _fadePage(
          state: state,
          child: config == null
              ? const LevelMapScreen()
              : MiniGameScreen(config: config),
        );
      },
    ),
    GoRoute(
      path: '/game/result',
      pageBuilder: (context, state) {
        final result = state.extra as PlayResult?;
        return _fadePage(
          state: state,
          child: result == null
              ? const LevelMapScreen()
              : GameResultScreen(result: result),
        );
      },
    ),
    GoRoute(
      path: '/game/gift',
      pageBuilder: (context, state) {
        final data = state.extra as GiftRouteData?;
        return _fadePage(
          state: state,
          child: data == null
              ? const LevelMapScreen()
              : GiftBoxScreen(item: data.item, waifu: data.waifu),
        );
      },
    ),
    GoRoute(
      path: '/store',
      pageBuilder: (_, state) =>
          _fadePage(state: state, child: const StoreScreen()),
    ),
    GoRoute(
      path: '/waifus',
      pageBuilder: (_, state) =>
          _fadePage(state: state, child: const WaifusScreen()),
    ),
    GoRoute(
      path: '/waifu/:id',
      pageBuilder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
        return _fadePage(
          state: state,
          child: WaifuProfileScreen(waifuId: id),
        );
      },
    ),
    GoRoute(
      path: '/progress',
      pageBuilder: (_, state) =>
          _fadePage(state: state, child: const ProgressScreen()),
    ),
    GoRoute(
      path: '/history',
      pageBuilder: (_, state) =>
          _fadePage(state: state, child: const HistoryScreen()),
    ),
    GoRoute(
      path: '/language',
      pageBuilder: (_, state) =>
          _fadePage(state: state, child: const LanguageScreen()),
    ),
    GoRoute(
      path: '/settings',
      pageBuilder: (_, state) =>
          _fadePage(state: state, child: const SettingsScreen()),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text(
        'Page not found: ${state.error}',
        style: const TextStyle(color: Colors.white70),
      ),
    ),
  ),
);

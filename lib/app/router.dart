import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_config.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_state.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/screens/game/game_config_screen.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/screens/game/game_result_screen.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/screens/game/game_screen.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/screens/game/waifu_select_screen.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/screens/history/history_screen.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/screens/menu/menu_screen.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/screens/progress/progress_screen.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/screens/splash/splash_screen.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/screens/store/store_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (_, __) => const SplashScreen(),
    ),
    GoRoute(
      path: '/menu',
      builder: (_, __) => const MenuScreen(),
    ),
    GoRoute(
      path: '/game/select',
      builder: (_, __) => const WaifuSelectScreen(),
    ),
    GoRoute(
      path: '/game/config',
      builder: (context, state) {
        final setup = state.extra as GameSetupConfig?;
        if (setup == null) {
          return const WaifuSelectScreen();
        }
        return GameConfigScreen(setup: setup);
      },
    ),
    GoRoute(
      path: '/game/play',
      builder: (context, state) {
        final config = state.extra as GameConfig?;
        return GameScreen(config: config);
      },
    ),
    GoRoute(
      path: '/game/result',
      builder: (context, state) {
        final result = state.extra as GameState?;
        if (result == null) {
          return const MenuScreen();
        }
        return GameResultScreen(result: result);
      },
    ),
    GoRoute(
      path: '/store',
      builder: (_, __) => const StoreScreen(),
    ),
    GoRoute(
      path: '/progress',
      builder: (_, __) => const ProgressScreen(),
    ),
    GoRoute(
      path: '/history',
      builder: (_, __) => const HistoryScreen(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text('Ruta no encontrada: ${state.error}',
          style: const TextStyle(color: Colors.white70)),
    ),
  ),
);

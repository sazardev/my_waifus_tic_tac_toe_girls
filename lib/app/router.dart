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
import 'package:my_waifu_playground/presentation/screens/waifu/waifu_chat_screen.dart';
import 'package:my_waifu_playground/presentation/screens/waifus/waifus_screen.dart';
import 'package:my_waifu_playground/presentation/screens/map/level_map_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/minigame_screen.dart';
import 'package:my_waifu_playground/presentation/screens/progress/progress_screen.dart';
import 'package:my_waifu_playground/presentation/screens/splash/splash_screen.dart';
import 'package:my_waifu_playground/presentation/screens/store/store_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    // '/menu' now shows the Duolingo-style level map
    GoRoute(path: '/menu', builder: (_, __) => const LevelMapScreen()),
    GoRoute(path: '/game/select', builder: (_, __) => const FreeModeScreen()),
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
      path: '/game/minigame',
      builder: (context, state) {
        final config = state.extra as MiniGameConfig?;
        if (config == null) return const LevelMapScreen();
        return MiniGameScreen(config: config);
      },
    ),
    GoRoute(
      path: '/game/result',
      builder: (context, state) {
        final result = state.extra as PlayResult?;
        if (result == null) {
          return const LevelMapScreen();
        }
        return GameResultScreen(result: result);
      },
    ),
    GoRoute(
      path: '/game/gift',
      builder: (context, state) {
        final data = state.extra as GiftRouteData?;
        if (data == null) return const LevelMapScreen();
        return GiftBoxScreen(item: data.item, waifu: data.waifu);
      },
    ),
    GoRoute(path: '/store', builder: (_, __) => const StoreScreen()),
    GoRoute(path: '/waifus', builder: (_, __) => const WaifusScreen()),
    GoRoute(
      path: '/waifu/:id',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
        return WaifuProfileScreen(waifuId: id);
      },
    ),
    GoRoute(
      path: '/waifu/:id/chat',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
        return WaifuChatScreen(waifuId: id);
      },
    ),
    GoRoute(path: '/progress', builder: (_, __) => const ProgressScreen()),
    GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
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

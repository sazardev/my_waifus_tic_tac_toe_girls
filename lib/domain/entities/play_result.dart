import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_config.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_state.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

/// Unified result passed to GameResultScreen — works for both tic-tac-toe
/// games and mini-games so the result screen never needs to know the source.
class PlayResult {
  final bool playerWon;
  final bool isDraw;
  final WaifuModel primaryWaifu;
  final WaifuModel? secondaryWaifu;
  final int coinsEarned;
  final int winStreak;
  final List<String> dialogueLog;

  /// Non-null for tic-tac-toe results (used to rebuild a replay config)
  final GameConfig? gameConfig;

  /// Non-null for tic-tac-toe results (used for share screenshot etc.)
  final GameState? gameState;

  const PlayResult({
    required this.playerWon,
    required this.isDraw,
    required this.primaryWaifu,
    this.secondaryWaifu,
    required this.coinsEarned,
    this.winStreak = 0,
    this.dialogueLog = const [],
    this.gameConfig,
    this.gameState,
  });

  // ── Factories ─────────────────────────────────────────────────────────────

  factory PlayResult.fromGameState(GameState s) {
    final playerWon = s.phase == GamePhase.playerWon;
    final isDraw = s.phase == GamePhase.draw;
    final baseCoins = playerWon
        ? 10
        : isDraw
        ? 5
        : 2;
    final multiplier = playerWon
        ? (s.winStreak >= 3
              ? 2.0
              : s.winStreak == 2
              ? 1.5
              : 1.0)
        : 1.0;
    final coinsEarned = (baseCoins * multiplier).round();

    return PlayResult(
      playerWon: playerWon,
      isDraw: isDraw,
      primaryWaifu: s.primaryWaifu,
      secondaryWaifu: s.secondaryWaifu,
      coinsEarned: coinsEarned,
      winStreak: s.winStreak,
      dialogueLog: s.dialogueLog,
      gameConfig: GameConfig(
        waifuId: s.primaryWaifu.id,
        secondWaifuId: s.secondaryWaifu?.id,
        gridSize: s.gridSize,
        difficulty: s.difficulty,
        mode: s.mode,
      ),
      gameState: s,
    );
  }

  factory PlayResult.fromMiniGame({
    required bool won,
    required WaifuModel waifu,
    required int coinsEarned,
    List<String> dialogueLog = const [],
  }) {
    return PlayResult(
      playerWon: won,
      isDraw: false,
      primaryWaifu: waifu,
      coinsEarned: coinsEarned,
      dialogueLog: dialogueLog,
    );
  }
}

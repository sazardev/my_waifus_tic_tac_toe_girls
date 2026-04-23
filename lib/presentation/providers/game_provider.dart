import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/waifus.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_config.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_session_data.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_state.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/services/game_engine.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/progress_provider.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/storage_provider.dart';

final gameProvider = NotifierProvider<GameNotifier, GameState?>(
  GameNotifier.new,
);

class GameNotifier extends Notifier<GameState?> {
  final Random _rng = Random();
  static const _trickProbability = 0.20;

  @override
  GameState? build() => null;

  // ── Init / Reset ───────────────────────────────────────────────────────────

  void initGame(GameConfig config) {
    final dialogue = ref.read(dialogueServiceProvider);
    dialogue.reset();

    final primaryWaifu = getWaifuById(config.waifuId);
    final secondaryWaifu = config.secondWaifuId != null
        ? getWaifuById(config.secondWaifuId!)
        : null;
    final gridSize = config.gridSize;
    final winLength = GameState.winLengthForGrid(gridSize);
    final storage = ref.read(storageProvider);
    final sessionId = storage.getNextSessionId();

    final startLine = dialogue.getDialogue(
      primaryWaifu,
      DialogueTrigger.onGameStart,
    );

    state = GameState(
      gridSize: gridSize,
      winLength: winLength,
      board: GameState.emptyBoard(gridSize),
      isPlayerTurn: true,
      phase: GamePhase.playing,
      primaryWaifu: primaryWaifu,
      secondaryWaifu: secondaryWaifu,
      mode: config.mode,
      difficulty: config.difficulty,
      currentDialogue: startLine,
      activeWaifuId: primaryWaifu.id,
      dialogueLog: [startLine],
      sessionId: sessionId,
    );

    _saveCurrentGame();
  }

  // ── Player Move ────────────────────────────────────────────────────────────

  Future<void> playerMove(int row, int col) async {
    final s = state;
    if (s == null || !s.isPlayerTurn || s.phase != GamePhase.playing) return;
    if (s.board[row][col] != null) return;

    // Reward if player followed the waifu's trick suggestion
    if (s.trickRow == row && s.trickCol == col) {
      ref.read(progressProvider.notifier).awardCoins(3);
    }

    final dialogue = ref.read(dialogueServiceProvider);
    final newBoard = GameEngine.copyBoard(s.board);
    newBoard[row][col] = GameEngine.player;

    final winCells = GameEngine.checkWin(newBoard, s.gridSize, s.winLength);
    final isDraw = winCells == null && GameEngine.isDraw(newBoard, s.gridSize);

    if (winCells != null) {
      final line = dialogue.getDialogue(
        s.primaryWaifu,
        DialogueTrigger.onPlayerWin,
      );
      state = s.copyWith(
        board: newBoard,
        isPlayerTurn: false,
        phase: GamePhase.playerWon,
        winningCells: winCells,
        currentDialogue: line,
        dialogueLog: [...s.dialogueLog, line],
        clearTrick: true,
      );
      _finishGame(won: false);
      return;
    }

    if (isDraw) {
      final line = dialogue.getDialogue(s.primaryWaifu, DialogueTrigger.onDraw);
      state = s.copyWith(
        board: newBoard,
        isPlayerTurn: false,
        phase: GamePhase.draw,
        currentDialogue: line,
        dialogueLog: [...s.dialogueLog, line],
        clearTrick: true,
      );
      _finishGame(won: false, draw: true);
      return;
    }

    // Game continues — show player-turn dialogue while transitioning to AI
    final turnLine = dialogue.getDialogue(
      s.primaryWaifu,
      DialogueTrigger.onPlayerTurn,
    );
    state = s.copyWith(
      board: newBoard,
      isPlayerTurn: false,
      phase: GamePhase.aiThinking,
      currentDialogue: turnLine,
      dialogueLog: [...s.dialogueLog, turnLine],
      clearTrick: true,
    );
    _saveCurrentGame();

    await Future.delayed(const Duration(milliseconds: 700));
    await _doAIMove();
  }

  // ── AI Move ────────────────────────────────────────────────────────────────

  Future<void> _doAIMove() async {
    final s = state;
    if (s == null || s.phase != GamePhase.aiThinking) return;

    final dialogue = ref.read(dialogueServiceProvider);

    // Determine which waifu is "active" in duo mode
    final activeWaifu = (s.mode == GameMode.duo && s.secondaryWaifu != null)
        ? (s.activeWaifuId == s.primaryWaifu.id
              ? s.secondaryWaifu!
              : s.primaryWaifu)
        : s.primaryWaifu;

    final (row, col) = GameEngine.getBestMove(
      s.board,
      s.gridSize,
      s.winLength,
      s.difficulty,
      _rng,
    );

    final newBoard = GameEngine.copyBoard(s.board);
    newBoard[row][col] = GameEngine.ai;

    final winCells = GameEngine.checkWin(newBoard, s.gridSize, s.winLength);
    final isDraw = winCells == null && GameEngine.isDraw(newBoard, s.gridSize);

    if (winCells != null) {
      final line = dialogue.getDialogue(activeWaifu, DialogueTrigger.onAIWin);
      state = s.copyWith(
        board: newBoard,
        phase: GamePhase.aiWon,
        winningCells: winCells,
        currentDialogue: line,
        activeWaifuId: activeWaifu.id,
        dialogueLog: [...s.dialogueLog, line],
      );
      _finishGame(won: false, aiWon: true);
      return;
    }

    if (isDraw) {
      final line = dialogue.getDialogue(activeWaifu, DialogueTrigger.onDraw);
      state = s.copyWith(
        board: newBoard,
        phase: GamePhase.draw,
        currentDialogue: line,
        activeWaifuId: activeWaifu.id,
        dialogueLog: [...s.dialogueLog, line],
      );
      _finishGame(won: false, draw: true);
      return;
    }

    // Maybe trigger trick mechanic
    int? trickRow, trickCol;
    bool shouldTrick =
        s.difficulty != Difficulty.easy &&
        _rng.nextDouble() < _trickProbability;
    if (shouldTrick) {
      final trick = GameEngine.getTrickMove(
        newBoard,
        s.gridSize,
        s.winLength,
        _rng,
      );
      if (trick != null) {
        trickRow = trick.$1;
        trickCol = trick.$2;
      }
    }

    final String line;
    if (trickRow != null) {
      line = dialogue.getDialogue(activeWaifu, DialogueTrigger.onTrick);
    } else {
      line = dialogue.getDialogue(activeWaifu, DialogueTrigger.onAITurn);
    }

    final nextActiveId = (s.mode == GameMode.duo && s.secondaryWaifu != null)
        ? (activeWaifu.id == s.primaryWaifu.id
              ? s.secondaryWaifu!.id
              : s.primaryWaifu.id)
        : s.primaryWaifu.id;

    state = s.copyWith(
      board: newBoard,
      isPlayerTurn: true,
      phase: GamePhase.playing,
      trickRow: trickRow,
      trickCol: trickCol,
      currentDialogue: line,
      activeWaifuId: nextActiveId,
      dialogueLog: [...s.dialogueLog, line],
    );
    _saveCurrentGame();
  }

  // ── Idle Dialogue ──────────────────────────────────────────────────────────

  void triggerIdleDialogue() {
    final s = state;
    if (s == null || !s.isPlayerTurn || s.phase != GamePhase.playing) return;
    final dialogue = ref.read(dialogueServiceProvider);
    final line = dialogue.getDialogue(s.primaryWaifu, DialogueTrigger.onIdle);
    state = s.copyWith(
      currentDialogue: line,
      dialogueLog: [...s.dialogueLog, line],
    );
  }

  // ── Game Persistence ───────────────────────────────────────────────────────

  void _saveCurrentGame() {
    final s = state;
    if (s == null) return;
    final storage = ref.read(storageProvider);
    storage.saveCurrentGame({
      'waifuId': s.primaryWaifu.id,
      'secondWaifuId': s.secondaryWaifu?.id,
      'gridSize': s.gridSize,
      'difficulty': s.difficulty.name,
      'mode': s.mode.name,
      'playerScore': s.playerScore,
      'aiScore': s.aiScore,
      'drawScore': s.drawScore,
      'currentRound': s.currentRound,
      'sessionId': s.sessionId,
    });
  }

  void _finishGame({required bool won, bool draw = false, bool aiWon = false}) {
    final s = state;
    if (s == null) return;
    final storage = ref.read(storageProvider);
    storage.clearCurrentGame();

    final coins = won ? 10 : (draw ? 5 : 2);
    final progressNotifier = ref.read(progressProvider.notifier);

    // Record stats for both waifus in duo mode
    if (won) {
      progressNotifier.recordWin(s.primaryWaifu.id);
    } else if (draw) {
      progressNotifier.recordDraw(s.primaryWaifu.id);
    } else if (aiWon) {
      progressNotifier.recordLoss(s.primaryWaifu.id);
    }
    if (s.secondaryWaifu != null) {
      if (won) {
        progressNotifier.recordWin(s.secondaryWaifu!.id);
      } else if (draw) {
        progressNotifier.recordDraw(s.secondaryWaifu!.id);
      } else if (aiWon) {
        progressNotifier.recordLoss(s.secondaryWaifu!.id);
      }
    }

    progressNotifier.awardCoins(coins);

    // Save session to history
    final session = GameSessionData(
      id: s.sessionId,
      waifuId: s.primaryWaifu.id,
      secondWaifuId: s.secondaryWaifu?.id,
      gridSize: s.gridSize,
      difficulty: s.difficulty.name,
      playerWon: won,
      draw: draw,
      timestamp: DateTime.now(),
      coinsEarned: coins,
      dialogueLog: s.dialogueLog,
    );
    storage.addGameSession(session);
  }

  void clearGame() => state = null;

  bool hasCurrentGame() {
    final storage = ref.read(storageProvider);
    return storage.hasCurrentGame();
  }

  void resumeFromSaved() {
    final storage = ref.read(storageProvider);
    final saved = storage.getCurrentGame();
    if (saved == null) return;
    initGame(
      GameConfig(
        waifuId: saved['waifuId'] as int,
        secondWaifuId: saved['secondWaifuId'] as int?,
        gridSize: saved['gridSize'] as int,
        difficulty: Difficulty.values.firstWhere(
          (d) => d.name == saved['difficulty'],
          orElse: () => Difficulty.normal,
        ),
        mode: GameMode.values.firstWhere(
          (m) => m.name == saved['mode'],
          orElse: () => GameMode.solo,
        ),
      ),
    );
  }
}

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/game_session_data.dart';
import 'package:my_waifu_playground/domain/entities/game_state.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/domain/services/game_engine.dart';
import 'package:my_waifu_playground/presentation/providers/locale_provider.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';
import 'package:my_waifu_playground/presentation/providers/storage_provider.dart';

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

    final langCode = ref.read(localeProvider).languageCode;
    final primaryWaifu = getWaifuById(config.waifuId, langCode);
    final secondaryWaifu = config.secondWaifuId != null
        ? getWaifuById(config.secondWaifuId!, langCode)
        : null;
    final gridSize = config.gridSize;
    final winLength = GameState.winLengthForGrid(gridSize);
    final storage = ref.read(storageProvider);
    final sessionId = storage.getNextSessionId();

    // Preserve win streak across games in the same session
    final prevStreak = state?.winStreak ?? 0;

    final startLine = dialogue.getDialogue(
      primaryWaifu,
      DialogueTrigger.onGameStart,
    );

    final powerCells = GameEngine.generatePowerCells(
      gridSize,
      config.difficulty,
      _rng,
    );
    final hasLockedCells = powerCells.values.contains(PowerCellType.locked);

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
      powerCells: powerCells,
      lockedCellCountdown: hasLockedCells ? 3 : 0,
      timerMode: config.timerMode,
      winStreak: prevStreak,
    );

    _saveCurrentGame();
  }

  // ── Player Move ────────────────────────────────────────────────────────────

  Future<void> playerMove(int row, int col) async {
    final s = state;
    if (s == null || !s.isPlayerTurn || s.phase != GamePhase.playing) return;
    if (s.board[row][col] != null) return;
    if (s.isLockedCell(row, col)) return;

    // Swap mode: route to selectSwapCell instead
    if (s.swapModeActive) {
      selectSwapCell(row, col);
      return;
    }

    // Reward if player followed trick suggestion
    if (s.trickRow == row && s.trickCol == col) {
      ref.read(progressProvider.notifier).awardCoins(3);
    }

    final dialogue = ref.read(dialogueServiceProvider);

    // Save snapshot for undo
    final prevBoard = GameEngine.copyBoard(s.board);

    var newBoard = GameEngine.copyBoard(s.board);
    newBoard[row][col] = GameEngine.player;

    // Apply power cell effects
    final cellKey = '${row}_$col';
    var newPowerCells = Map<String, PowerCellType>.from(s.powerCells);
    bool aiGetsExtraTurn = false;

    if (newPowerCells.containsKey(cellKey)) {
      final type = newPowerCells.remove(cellKey)!;
      switch (type) {
        case PowerCellType.bomb:
          newBoard = GameEngine.applyBombEffect(
            newBoard,
            row,
            col,
            s.gridSize,
            GameEngine.player,
          );
        case PowerCellType.star:
          ref.read(progressProvider.notifier).awardCoins(5);
        case PowerCellType.waifuFavor:
          ref.read(progressProvider.notifier).awardCoins(3);
          aiGetsExtraTurn = true;
        case PowerCellType.locked:
          break; // unreachable — blocked above
      }
    }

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
        powerCells: newPowerCells,
        previousBoard: prevBoard,
      );
      _finishGame(playerWon: true);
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
        powerCells: newPowerCells,
        previousBoard: prevBoard,
      );
      _finishGame(draw: true);
      return;
    }

    // Double play: player moves again without AI turn
    if (s.doublePlayActive) {
      state = s.copyWith(
        board: newBoard,
        isPlayerTurn: true,
        phase: GamePhase.playing,
        doublePlayActive: false,
        clearTrick: true,
        clearOracle: true,
        clearPeek: true,
        powerCells: newPowerCells,
        previousBoard: prevBoard,
      );
      _saveCurrentGame();
      return;
    }

    // Normal: hand off to AI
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
      clearOracle: true,
      clearPeek: true,
      powerCells: newPowerCells,
      previousBoard: prevBoard,
    );
    _saveCurrentGame();

    await Future.delayed(const Duration(milliseconds: 700));
    await _doAIMove(extraTurn: aiGetsExtraTurn);
  }

  // ── Swap Cell Selection ────────────────────────────────────────────────────

  void selectSwapCell(int row, int col) {
    final s = state;
    if (s == null || !s.swapModeActive) return;

    if (s.swapFirstCell == null) {
      state = s.copyWith(swapFirstCell: [row, col]);
      return;
    }

    final r1 = s.swapFirstCell![0];
    final c1 = s.swapFirstCell![1];

    // Same cell tapped again — deselect
    if (r1 == row && c1 == col) {
      state = s.copyWith(clearSwapFirstCell: true);
      return;
    }

    final newBoard = GameEngine.copyBoard(s.board);
    final temp = newBoard[r1][c1];
    newBoard[r1][c1] = newBoard[row][col];
    newBoard[row][col] = temp;

    final dialogue = ref.read(dialogueServiceProvider);
    final winCells = GameEngine.checkWin(newBoard, s.gridSize, s.winLength);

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
        swapModeActive: false,
        clearSwapFirstCell: true,
      );
      _finishGame(playerWon: true);
      return;
    }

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
      swapModeActive: false,
      clearSwapFirstCell: true,
    );
    _saveCurrentGame();
    Future.delayed(const Duration(milliseconds: 700), () => _doAIMove());
  }

  // ── AI Move ────────────────────────────────────────────────────────────────

  Future<void> _doAIMove({bool extraTurn = false}) async {
    final s = state;
    if (s == null || s.phase != GamePhase.aiThinking) return;

    final dialogue = ref.read(dialogueServiceProvider);

    // Yuki freeze: AI skips its turn
    if (s.aiSkipNextTurn) {
      state = s.copyWith(
        isPlayerTurn: true,
        phase: GamePhase.playing,
        aiSkipNextTurn: false,
      );
      return;
    }

    // Determine which waifu is speaking (duo mode alternates)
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

    var newBoard = GameEngine.copyBoard(s.board);
    newBoard[row][col] = GameEngine.ai;

    // Apply power cell effects for AI
    final cellKey = '${row}_$col';
    var newPowerCells = Map<String, PowerCellType>.from(s.powerCells);

    if (newPowerCells.containsKey(cellKey)) {
      final type = newPowerCells.remove(cellKey)!;
      switch (type) {
        case PowerCellType.bomb:
          newBoard = GameEngine.applyBombEffect(
            newBoard,
            row,
            col,
            s.gridSize,
            GameEngine.ai,
          );
        case PowerCellType.waifuFavor:
          // AI claimed waifuFavor → player gets bonus coins
          ref.read(progressProvider.notifier).awardCoins(3);
        case PowerCellType.star:
        case PowerCellType.locked:
          break;
      }
    }

    // Decrement locked cell countdown
    var newLockedCountdown = s.lockedCellCountdown;
    if (s.lockedCellCountdown > 0) {
      newLockedCountdown--;
      if (newLockedCountdown == 0) {
        newPowerCells.removeWhere((_, v) => v == PowerCellType.locked);
      }
    }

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
        powerCells: newPowerCells,
        lockedCellCountdown: newLockedCountdown,
      );
      _finishGame(aiWon: true);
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
        powerCells: newPowerCells,
        lockedCellCountdown: newLockedCountdown,
      );
      _finishGame(draw: true);
      return;
    }

    // Detect immediate threats for reactive dialogue
    final aiHasThreat = GameEngine.hasImmediateThreat(
      newBoard,
      s.gridSize,
      s.winLength,
      GameEngine.ai,
    );
    final playerHasThreat = GameEngine.hasImmediateThreat(
      newBoard,
      s.gridSize,
      s.winLength,
      GameEngine.player,
    );

    // Maybe show trick suggestion (skip when a threat is active)
    int? trickRow, trickCol;
    if (!aiHasThreat && !playerHasThreat) {
      final shouldTrick =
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
    }

    // Board fill ratio — used for mid-game commentary
    final filledCells = newBoard
        .expand((row) => row)
        .where((c) => c != null)
        .length;
    final fillRatio = filledCells / (s.gridSize * s.gridSize);

    final String line;
    if (aiHasThreat) {
      line = dialogue.getDialogue(activeWaifu, DialogueTrigger.onAIThreat);
    } else if (playerHasThreat) {
      line = dialogue.getDialogue(activeWaifu, DialogueTrigger.onPlayerThreat);
    } else if (trickRow != null) {
      line = dialogue.getDialogue(activeWaifu, DialogueTrigger.onTrick);
    } else if (fillRatio >= 0.4 && _rng.nextDouble() < 0.30) {
      line = dialogue.getDialogue(activeWaifu, DialogueTrigger.onMidGame);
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
      isPlayerTurn: !extraTurn,
      phase: extraTurn ? GamePhase.aiThinking : GamePhase.playing,
      trickRow: trickRow,
      trickCol: trickCol,
      currentDialogue: line,
      activeWaifuId: nextActiveId,
      dialogueLog: [...s.dialogueLog, line],
      powerCells: newPowerCells,
      lockedCellCountdown: newLockedCountdown,
    );
    _saveCurrentGame();

    if (extraTurn) {
      await Future.delayed(const Duration(milliseconds: 700));
      await _doAIMove();
    }
  }

  // ── Waifu Special Power ───────────────────────────────────────────────────

  void activatePower() {
    final s = state;
    if (s == null || s.powerUsed || !s.isPlayerTurn || s.isGameOver) return;

    final dialogue = ref.read(dialogueServiceProvider);
    final line = dialogue.getDialogue(
      s.primaryWaifu,
      DialogueTrigger.onPowerActivate,
    );

    switch (s.primaryWaifu.id) {
      case 0: // Sakura — Peek: show AI's planned next move
        final (r, c) = GameEngine.getBestMove(
          GameEngine.copyBoard(s.board),
          s.gridSize,
          s.winLength,
          s.difficulty,
          _rng,
        );
        state = s.copyWith(
          powerUsed: true,
          peekRow: r,
          peekCol: c,
          currentDialogue: line,
          dialogueLog: [...s.dialogueLog, line],
        );

      case 1: // Yuki — Freeze: AI skips next turn
        state = s.copyWith(
          powerUsed: true,
          aiSkipNextTurn: true,
          currentDialogue: line,
          dialogueLog: [...s.dialogueLog, line],
        );

      case 2: // Hana — Swap: enter swap mode
        state = s.copyWith(
          powerUsed: true,
          swapModeActive: true,
          currentDialogue: line,
          dialogueLog: [...s.dialogueLog, line],
        );

      case 3: // Miku — Double Play: player gets two consecutive moves
        state = s.copyWith(
          powerUsed: true,
          doublePlayActive: true,
          currentDialogue: line,
          dialogueLog: [...s.dialogueLog, line],
        );

      case 4: // Rei — Oracle: show player's best move
        final (r, c) = GameEngine.getBestPlayerMove(
          GameEngine.copyBoard(s.board),
          s.gridSize,
          s.winLength,
          _rng,
        );
        state = s.copyWith(
          powerUsed: true,
          oracleRow: r,
          oracleCol: c,
          currentDialogue: line,
          dialogueLog: [...s.dialogueLog, line],
        );

      default:
        state = s.copyWith(
          powerUsed: true,
          currentDialogue: line,
          dialogueLog: [...s.dialogueLog, line],
        );
    }
  }

  // ── Undo Move ──────────────────────────────────────────────────────────────

  Future<void> undoMove() async {
    final s = state;
    if (s == null ||
        s.undoUsed ||
        s.previousBoard == null ||
        !s.isPlayerTurn ||
        s.phase != GamePhase.playing) {
      return;
    }

    final spent = await ref.read(progressProvider.notifier).spendCoins(5);
    if (!spent) return;

    state = s.copyWith(
      board: GameEngine.copyBoard(s.previousBoard!),
      undoUsed: true,
      clearPreviousBoard: true,
      clearTrick: true,
      clearOracle: true,
      clearPeek: true,
    );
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
      'winStreak': s.winStreak,
      'timerMode': s.timerMode,
      'storyLevelId': ref.read(currentStoryLevelProvider),
    });
  }

  void _finishGame({
    bool playerWon = false,
    bool draw = false,
    bool aiWon = false,
  }) {
    final s = state;
    if (s == null) return;
    final storage = ref.read(storageProvider);
    storage.clearCurrentGame();

    final progressNotifier = ref.read(progressProvider.notifier);

    // Update win streak
    final newStreak = playerWon
        ? s.winStreak + 1
        : (draw ? s.winStreak : 0); // draw preserves streak, loss resets

    // Apply streak multiplier to coins
    final baseCoins = playerWon ? 10 : (draw ? 5 : 2);
    double multiplier = 1.0;
    if (playerWon && newStreak >= 3) {
      multiplier = 2.0;
    } else if (playerWon && newStreak == 2) {
      multiplier = 1.5;
    }
    final finalCoins = (baseCoins * multiplier).round();

    // Persist updated streak into state so result screen can read it
    if (newStreak != s.winStreak) {
      state = state?.copyWith(winStreak: newStreak);
    }

    // Record stats
    if (playerWon) {
      progressNotifier.recordWin(s.primaryWaifu.id);
    } else if (draw) {
      progressNotifier.recordDraw(s.primaryWaifu.id);
    } else if (aiWon) {
      progressNotifier.recordLoss(s.primaryWaifu.id);
    }
    if (s.secondaryWaifu != null) {
      if (playerWon) {
        progressNotifier.recordWin(s.secondaryWaifu!.id);
      } else if (draw) {
        progressNotifier.recordDraw(s.secondaryWaifu!.id);
      } else if (aiWon) {
        progressNotifier.recordLoss(s.secondaryWaifu!.id);
      }
    }

    progressNotifier.awardCoins(finalCoins);

    // Save session to history
    final session = GameSessionData(
      id: s.sessionId,
      waifuId: s.primaryWaifu.id,
      secondWaifuId: s.secondaryWaifu?.id,
      gridSize: s.gridSize,
      difficulty: s.difficulty.name,
      playerWon: playerWon,
      draw: draw,
      timestamp: DateTime.now(),
      coinsEarned: finalCoins,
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
        timerMode: saved['timerMode'] as bool? ?? false,
      ),
    );
    // Restore win streak from before the app was killed
    final savedStreak = saved['winStreak'] as int? ?? 0;
    if (savedStreak > 0 && state != null) {
      state = state!.copyWith(winStreak: savedStreak);
    }
    // Restore story level so completeLevel() fires correctly on win
    final storyLevelId = saved['storyLevelId'] as int?;
    if (storyLevelId != null) {
      ref.read(currentStoryLevelProvider.notifier).set(storyLevelId);
    }
  }
}

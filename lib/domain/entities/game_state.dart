import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_config.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

class GameState {
  final int gridSize;
  final int winLength;
  final List<List<int?>> board;
  final bool isPlayerTurn;
  final GamePhase phase;
  final WaifuModel primaryWaifu;
  final WaifuModel? secondaryWaifu;
  final GameMode mode;
  final Difficulty difficulty;
  final int playerScore;
  final int aiScore;
  final int drawScore;
  final int currentRound;
  final int totalRounds;
  final List<List<int>>? winningCells;
  final bool isAIThinking;
  final int? trickRow;
  final int? trickCol;
  final String currentDialogue;
  final int activeWaifuId;
  final List<String> dialogueLog;
  final int sessionId;

  // ── New mechanics fields ───────────────────────────────────────────────────
  /// Power cells on the board: key = "${row}_${col}"
  final Map<String, PowerCellType> powerCells;

  /// Whether the waifu special power has been used this game
  final bool powerUsed;

  /// Hana: swap mode waiting for two taps
  final bool swapModeActive;

  /// Hana: first selected cell for swap [row, col]
  final List<int>? swapFirstCell;

  /// Miku: player gets a second consecutive turn
  final bool doublePlayActive;

  /// Yuki: AI must skip its next turn
  final bool aiSkipNextTurn;

  /// Sakura peek: highlight the AI's intended next move
  final int? peekRow;
  final int? peekCol;

  /// Rei oracle: highlight the player's best move
  final int? oracleRow;
  final int? oracleCol;

  /// Whether undo has been used this game
  final bool undoUsed;

  /// Board snapshot before last player move (for undo)
  final List<List<int?>>? previousBoard;

  /// Whether the 20-second turn timer is active
  final bool timerMode;

  /// Consecutive-win counter (resets on loss, preserved across rounds)
  final int winStreak;

  /// Turns remaining until locked cells unlock (0 = no locked cells)
  final int lockedCellCountdown;

  const GameState({
    required this.gridSize,
    required this.winLength,
    required this.board,
    required this.isPlayerTurn,
    required this.phase,
    required this.primaryWaifu,
    this.secondaryWaifu,
    required this.mode,
    required this.difficulty,
    this.playerScore = 0,
    this.aiScore = 0,
    this.drawScore = 0,
    this.currentRound = 1,
    this.totalRounds = 3,
    this.winningCells,
    this.isAIThinking = false,
    this.trickRow,
    this.trickCol,
    this.currentDialogue = '',
    this.activeWaifuId = 0,
    this.dialogueLog = const [],
    this.sessionId = 0,
    this.powerCells = const {},
    this.powerUsed = false,
    this.swapModeActive = false,
    this.swapFirstCell,
    this.doublePlayActive = false,
    this.aiSkipNextTurn = false,
    this.peekRow,
    this.peekCol,
    this.oracleRow,
    this.oracleCol,
    this.undoUsed = false,
    this.previousBoard,
    this.timerMode = false,
    this.winStreak = 0,
    this.lockedCellCountdown = 0,
  });

  GameState copyWith({
    List<List<int?>>? board,
    bool? isPlayerTurn,
    GamePhase? phase,
    int? playerScore,
    int? aiScore,
    int? drawScore,
    int? currentRound,
    List<List<int>>? winningCells,
    bool clearWinningCells = false,
    bool? isAIThinking,
    int? trickRow,
    int? trickCol,
    bool clearTrick = false,
    String? currentDialogue,
    int? activeWaifuId,
    List<String>? dialogueLog,
    Map<String, PowerCellType>? powerCells,
    bool? powerUsed,
    bool? swapModeActive,
    List<int>? swapFirstCell,
    bool clearSwapFirstCell = false,
    bool? doublePlayActive,
    bool? aiSkipNextTurn,
    int? peekRow,
    int? peekCol,
    bool clearPeek = false,
    int? oracleRow,
    int? oracleCol,
    bool clearOracle = false,
    bool? undoUsed,
    List<List<int?>>? previousBoard,
    bool clearPreviousBoard = false,
    bool? timerMode,
    int? winStreak,
    int? lockedCellCountdown,
  }) {
    return GameState(
      gridSize: gridSize,
      winLength: winLength,
      board: board ?? this.board,
      isPlayerTurn: isPlayerTurn ?? this.isPlayerTurn,
      phase: phase ?? this.phase,
      primaryWaifu: primaryWaifu,
      secondaryWaifu: secondaryWaifu,
      mode: mode,
      difficulty: difficulty,
      playerScore: playerScore ?? this.playerScore,
      aiScore: aiScore ?? this.aiScore,
      drawScore: drawScore ?? this.drawScore,
      currentRound: currentRound ?? this.currentRound,
      totalRounds: totalRounds,
      winningCells: clearWinningCells
          ? null
          : (winningCells ?? this.winningCells),
      isAIThinking: isAIThinking ?? this.isAIThinking,
      trickRow: clearTrick ? null : (trickRow ?? this.trickRow),
      trickCol: clearTrick ? null : (trickCol ?? this.trickCol),
      currentDialogue: currentDialogue ?? this.currentDialogue,
      activeWaifuId: activeWaifuId ?? this.activeWaifuId,
      dialogueLog: dialogueLog ?? this.dialogueLog,
      sessionId: sessionId,
      powerCells: powerCells ?? this.powerCells,
      powerUsed: powerUsed ?? this.powerUsed,
      swapModeActive: swapModeActive ?? this.swapModeActive,
      swapFirstCell: clearSwapFirstCell
          ? null
          : (swapFirstCell ?? this.swapFirstCell),
      doublePlayActive: doublePlayActive ?? this.doublePlayActive,
      aiSkipNextTurn: aiSkipNextTurn ?? this.aiSkipNextTurn,
      peekRow: clearPeek ? null : (peekRow ?? this.peekRow),
      peekCol: clearPeek ? null : (peekCol ?? this.peekCol),
      oracleRow: clearOracle ? null : (oracleRow ?? this.oracleRow),
      oracleCol: clearOracle ? null : (oracleCol ?? this.oracleCol),
      undoUsed: undoUsed ?? this.undoUsed,
      previousBoard: clearPreviousBoard
          ? null
          : (previousBoard ?? this.previousBoard),
      timerMode: timerMode ?? this.timerMode,
      winStreak: winStreak ?? this.winStreak,
      lockedCellCountdown: lockedCellCountdown ?? this.lockedCellCountdown,
    );
  }

  static List<List<int?>> emptyBoard(int size) =>
      List.generate(size, (_) => List.filled(size, null));

  static int winLengthForGrid(int gridSize) {
    switch (gridSize) {
      case 3:
        return 3;
      case 4:
        return 4;
      case 5:
        return 4;
      case 6:
        return 5;
      default:
        return 3;
    }
  }

  bool get isGameOver =>
      phase == GamePhase.playerWon ||
      phase == GamePhase.aiWon ||
      phase == GamePhase.draw;

  bool get hasTrickActive => trickRow != null && trickCol != null;

  bool isLockedCell(int row, int col) =>
      powerCells['${row}_$col'] == PowerCellType.locked;
}

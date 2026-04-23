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
      winningCells: clearWinningCells ? null : (winningCells ?? this.winningCells),
      isAIThinking: isAIThinking ?? this.isAIThinking,
      trickRow: clearTrick ? null : (trickRow ?? this.trickRow),
      trickCol: clearTrick ? null : (trickCol ?? this.trickCol),
      currentDialogue: currentDialogue ?? this.currentDialogue,
      activeWaifuId: activeWaifuId ?? this.activeWaifuId,
      dialogueLog: dialogueLog ?? this.dialogueLog,
      sessionId: sessionId,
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
}


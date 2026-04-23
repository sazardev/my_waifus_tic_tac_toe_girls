enum PowerCellType { bomb, star, locked, waifuFavor }

enum Difficulty { easy, normal, hard }

enum GameMode { solo, duo }

enum GamePhase { playing, aiThinking, playerWon, aiWon, draw }

class GameConfig {
  final int waifuId;
  final int? secondWaifuId;
  final int gridSize;
  final Difficulty difficulty;
  final GameMode mode;
  final bool timerMode;

  const GameConfig({
    required this.waifuId,
    this.secondWaifuId,
    required this.gridSize,
    required this.difficulty,
    required this.mode,
    this.timerMode = false,
  });
}

class GameSetupConfig {
  final int waifuId;
  final int? secondWaifuId;

  const GameSetupConfig({required this.waifuId, this.secondWaifuId});
}

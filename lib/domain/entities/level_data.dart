import 'package:my_waifus_tic_tac_toe_girls/core/constants/waifus.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_config.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/minigame_config.dart';

enum LevelGameType { ticTacToe, miniGame }

class LevelData {
  final int id;
  final int waifuId;
  final int gridSize;
  final Difficulty difficulty;
  final String title;
  final String description;
  final int coinsReward;
  final LevelGameType gameType;

  const LevelData({
    required this.id,
    required this.waifuId,
    required this.gridSize,
    required this.difficulty,
    required this.title,
    required this.description,
    required this.coinsReward,
    this.gameType = LevelGameType.ticTacToe,
  });

  /// Which waifu section this level belongs to (0–4)
  int get section => (id - 1) ~/ 5;

  /// Position in its section (0–4)
  int get positionInSection => (id - 1) % 5;

  /// Whether this level is a mini-game
  bool get isMiniGame => gameType == LevelGameType.miniGame;

  /// Build a GameConfig from this level (always solo mode)
  GameConfig toGameConfig() => GameConfig(
    waifuId: waifuId,
    gridSize: gridSize,
    difficulty: difficulty,
    mode: GameMode.solo,
  );

  /// Build a MiniGameConfig — only valid when [isMiniGame] is true
  MiniGameConfig toMiniGameConfig() {
    assert(isMiniGame, 'toMiniGameConfig() called on a tic-tac-toe level');
    final miniGameTypes = [
      MiniGameType.memoryMatch, // waifuId 0 → Sakura
      MiniGameType.simonSays, // waifuId 1 → Yuki
      MiniGameType.heartCatch, // waifuId 2 → Hana
      MiniGameType.tapRush, // waifuId 3 → Miku
      MiniGameType.patternMirror, // waifuId 4 → Rei
    ];
    return MiniGameConfig(
      type: miniGameTypes[waifuId],
      waifu: allWaifus[waifuId],
      difficulty: difficulty,
      levelId: id,
    );
  }
}

const List<LevelData> allLevels = [
  // ── Section 0: Sakura (unlocked from start) ───────────────────────────────
  LevelData(
    id: 1,
    waifuId: 0,
    gridSize: 3,
    difficulty: Difficulty.easy,
    title: 'First Steps',
    description: 'Meet Sakura and learn the ropes.',
    coinsReward: 10,
  ),
  LevelData(
    id: 2,
    waifuId: 0,
    gridSize: 3,
    difficulty: Difficulty.easy,
    title: 'Blossoming',
    description: "She's warming up to you…",
    coinsReward: 10,
  ),
  LevelData(
    id: 3,
    waifuId: 0,
    gridSize: 3,
    difficulty: Difficulty.normal,
    title: 'Cherry Rivalry',
    description: "Don't underestimate her shy smile.",
    coinsReward: 15,
    gameType: LevelGameType.miniGame,
  ),
  LevelData(
    id: 4,
    waifuId: 0,
    gridSize: 3,
    difficulty: Difficulty.normal,
    title: 'Petal Storm',
    description: "She's getting serious now.",
    coinsReward: 15,
  ),
  LevelData(
    id: 5,
    waifuId: 0,
    gridSize: 4,
    difficulty: Difficulty.normal,
    title: "Sakura's Finale",
    description: 'Can you conquer her heart?',
    coinsReward: 20,
  ),

  // ── Section 1: Yuki (unlocks after level 5) ───────────────────────────────
  LevelData(
    id: 6,
    waifuId: 1,
    gridSize: 3,
    difficulty: Difficulty.normal,
    title: 'Cold Front',
    description: 'Yuki is not impressed.',
    coinsReward: 15,
  ),
  LevelData(
    id: 7,
    waifuId: 1,
    gridSize: 3,
    difficulty: Difficulty.normal,
    title: 'Ice Breaker',
    description: 'Getting through her cold shell.',
    coinsReward: 15,
  ),
  LevelData(
    id: 8,
    waifuId: 1,
    gridSize: 4,
    difficulty: Difficulty.normal,
    title: 'Snowstorm',
    description: "She's really trying now.",
    coinsReward: 20,
    gameType: LevelGameType.miniGame,
  ),
  LevelData(
    id: 9,
    waifuId: 1,
    gridSize: 4,
    difficulty: Difficulty.hard,
    title: 'Blizzard',
    description: 'Absolutely no mercy.',
    coinsReward: 25,
  ),
  LevelData(
    id: 10,
    waifuId: 1,
    gridSize: 4,
    difficulty: Difficulty.hard,
    title: "Yuki's Finale",
    description: 'The final freeze.',
    coinsReward: 30,
  ),

  // ── Section 2: Hana (unlocks after level 10) ──────────────────────────────
  LevelData(
    id: 11,
    waifuId: 2,
    gridSize: 4,
    difficulty: Difficulty.normal,
    title: 'First Bloom',
    description: "Hana is flirting… and winning.",
    coinsReward: 20,
  ),
  LevelData(
    id: 12,
    waifuId: 2,
    gridSize: 4,
    difficulty: Difficulty.hard,
    title: 'Heated Match',
    description: "She's turned up the heat.",
    coinsReward: 25,
  ),
  LevelData(
    id: 13,
    waifuId: 2,
    gridSize: 4,
    difficulty: Difficulty.hard,
    title: 'Wildfire',
    description: 'No holding back.',
    coinsReward: 25,
    gameType: LevelGameType.miniGame,
  ),
  LevelData(
    id: 14,
    waifuId: 2,
    gridSize: 5,
    difficulty: Difficulty.hard,
    title: 'Inferno',
    description: 'Can you handle her?',
    coinsReward: 30,
  ),
  LevelData(
    id: 15,
    waifuId: 2,
    gridSize: 5,
    difficulty: Difficulty.hard,
    title: "Hana's Finale",
    description: 'The ultimate charmer.',
    coinsReward: 35,
  ),

  // ── Section 3: Miku (unlocks after level 15) ──────────────────────────────
  LevelData(
    id: 16,
    waifuId: 3,
    gridSize: 4,
    difficulty: Difficulty.hard,
    title: 'Burst of Energy',
    description: 'Miku is unstoppable.',
    coinsReward: 25,
  ),
  LevelData(
    id: 17,
    waifuId: 3,
    gridSize: 5,
    difficulty: Difficulty.hard,
    title: 'Full Sprint',
    description: 'She never gets tired.',
    coinsReward: 30,
  ),
  LevelData(
    id: 18,
    waifuId: 3,
    gridSize: 5,
    difficulty: Difficulty.hard,
    title: 'Hyper Mode',
    description: 'Pure chaos.',
    coinsReward: 30,
    gameType: LevelGameType.miniGame,
  ),
  LevelData(
    id: 19,
    waifuId: 3,
    gridSize: 5,
    difficulty: Difficulty.hard,
    title: 'Overdrive',
    description: 'Maximum energy.',
    coinsReward: 35,
  ),
  LevelData(
    id: 20,
    waifuId: 3,
    gridSize: 6,
    difficulty: Difficulty.hard,
    title: "Miku's Finale",
    description: 'The grand slam.',
    coinsReward: 40,
  ),

  // ── Section 4: Rei (unlocks after level 20) ───────────────────────────────
  LevelData(
    id: 21,
    waifuId: 4,
    gridSize: 5,
    difficulty: Difficulty.hard,
    title: 'The Void',
    description: 'Rei enters the picture.',
    coinsReward: 30,
  ),
  LevelData(
    id: 22,
    waifuId: 4,
    gridSize: 5,
    difficulty: Difficulty.hard,
    title: 'Cryptic',
    description: 'Nothing is as it seems.',
    coinsReward: 35,
  ),
  LevelData(
    id: 23,
    waifuId: 4,
    gridSize: 6,
    difficulty: Difficulty.hard,
    title: 'Eclipse',
    description: 'Darkness descends.',
    coinsReward: 40,
    gameType: LevelGameType.miniGame,
  ),
  LevelData(
    id: 24,
    waifuId: 4,
    gridSize: 6,
    difficulty: Difficulty.hard,
    title: 'Shadow Play',
    description: 'The final mystery.',
    coinsReward: 45,
  ),
  LevelData(
    id: 25,
    waifuId: 4,
    gridSize: 6,
    difficulty: Difficulty.hard,
    title: "Rei's Finale",
    description: 'Can you solve the riddle?',
    coinsReward: 50,
  ),
];

/// Returns the first level ID of a waifu's section.
int sectionStartLevel(int waifuId) => waifuId * 5 + 1;

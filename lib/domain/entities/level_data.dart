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

  /// For mini-game levels: which game to play.
  final MiniGameType? miniGameType;

  const LevelData({
    required this.id,
    required this.waifuId,
    required this.gridSize,
    required this.difficulty,
    required this.title,
    required this.description,
    required this.coinsReward,
    this.gameType = LevelGameType.ticTacToe,
    this.miniGameType,
  });

  /// Which waifu section this level belongs to (0–4)
  int get section => (id - 1) ~/ 5;

  /// Position in its section (0–4)
  int get positionInSection => (id - 1) % 5;

  /// Whether this level is a mini-game
  bool get isMiniGame => gameType == LevelGameType.miniGame;

  /// Build a GameConfig from this level (always solo, 3×3)
  GameConfig toGameConfig() => GameConfig(
    waifuId: waifuId,
    gridSize: 3,
    difficulty: difficulty,
    mode: GameMode.solo,
  );

  /// Build a MiniGameConfig — only valid when [isMiniGame] is true
  MiniGameConfig toMiniGameConfig() {
    assert(isMiniGame, 'toMiniGameConfig() called on a tic-tac-toe level');
    assert(miniGameType != null, 'miniGameType must be set for mini-game levels');
    return MiniGameConfig(
      type: miniGameType!,
      waifu: allWaifus[waifuId],
      difficulty: difficulty,
      levelId: id,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 25 story levels — 5 chapters × 5 levels
// Each chapter: L1 = TicTacToe intro, L2/3/4 = varied mini-games, L5 = TicTacToe boss
// All TicTacToe levels are strictly 3×3.
// ─────────────────────────────────────────────────────────────────────────────
const List<LevelData> allLevels = [

  // ── Chapter 0: Sakura 🌸 (easy) ───────────────────────────────────────────
  LevelData(
    id: 1, waifuId: 0, gridSize: 3, difficulty: Difficulty.easy,
    title: 'First Steps',
    description: 'Meet Sakura and learn the ropes.',
    coinsReward: 10,
  ),
  LevelData(
    id: 2, waifuId: 0, gridSize: 3, difficulty: Difficulty.easy,
    title: 'Memory Petals 🃏',
    description: 'Can you remember all her flowers?',
    coinsReward: 12,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.memoryMatch,
  ),
  LevelData(
    id: 3, waifuId: 0, gridSize: 3, difficulty: Difficulty.easy,
    title: 'Scrambled Blossoms 🔤',
    description: 'Unscramble the hidden kawaii words.',
    coinsReward: 12,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.wordScramble,
  ),
  LevelData(
    id: 4, waifuId: 0, gridSize: 3, difficulty: Difficulty.easy,
    title: 'Petal Sequence 😺',
    description: 'What emojis did she show you?',
    coinsReward: 14,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.emojiSequence,
  ),
  LevelData(
    id: 5, waifuId: 0, gridSize: 3, difficulty: Difficulty.normal,
    title: "Sakura's Finale",
    description: 'Conquer her blush and her board.',
    coinsReward: 20,
  ),

  // ── Chapter 1: Yuki ❄️ (normal) ──────────────────────────────────────────
  LevelData(
    id: 6, waifuId: 1, gridSize: 3, difficulty: Difficulty.normal,
    title: 'Cold Front',
    description: 'Yuki is not impressed.',
    coinsReward: 15,
  ),
  LevelData(
    id: 7, waifuId: 1, gridSize: 3, difficulty: Difficulty.normal,
    title: 'Ice Sequence 🎵',
    description: 'Repeat her icy colour pattern.',
    coinsReward: 18,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.simonSays,
  ),
  LevelData(
    id: 8, waifuId: 1, gridSize: 3, difficulty: Difficulty.normal,
    title: 'Frozen Chain 🎨',
    description: 'Memorise and mirror her colour sequence.',
    coinsReward: 18,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.colorChain,
  ),
  LevelData(
    id: 9, waifuId: 1, gridSize: 3, difficulty: Difficulty.normal,
    title: 'Cold Logic 🔮',
    description: 'Recreate the pattern hidden by the snow.',
    coinsReward: 20,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.patternMirror,
  ),
  LevelData(
    id: 10, waifuId: 1, gridSize: 3, difficulty: Difficulty.hard,
    title: "Yuki's Finale",
    description: 'Break through the final freeze.',
    coinsReward: 30,
  ),

  // ── Chapter 2: Hana 🌺 (hard) ─────────────────────────────────────────────
  LevelData(
    id: 11, waifuId: 2, gridSize: 3, difficulty: Difficulty.normal,
    title: 'First Bloom',
    description: "Hana is flirting… and winning.",
    coinsReward: 20,
  ),
  LevelData(
    id: 12, waifuId: 2, gridSize: 3, difficulty: Difficulty.hard,
    title: 'Heart Shower ♥',
    description: 'Catch every heart she throws at you.',
    coinsReward: 25,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.heartCatch,
  ),
  LevelData(
    id: 13, waifuId: 2, gridSize: 3, difficulty: Difficulty.hard,
    title: 'Pop Those Balloons 🎈',
    description: 'Burst them before they escape!',
    coinsReward: 25,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.balloonPop,
  ),
  LevelData(
    id: 14, waifuId: 2, gridSize: 3, difficulty: Difficulty.hard,
    title: 'Tap Rush ⚡',
    description: 'Her energy is contagious — keep up!',
    coinsReward: 28,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.tapRush,
  ),
  LevelData(
    id: 15, waifuId: 2, gridSize: 3, difficulty: Difficulty.hard,
    title: "Hana's Finale",
    description: 'The ultimate charmer waits.',
    coinsReward: 35,
  ),

  // ── Chapter 3: Miku ⚡ (hard) ─────────────────────────────────────────────
  LevelData(
    id: 16, waifuId: 3, gridSize: 3, difficulty: Difficulty.hard,
    title: 'Burst of Energy',
    description: 'Miku is unstoppable.',
    coinsReward: 25,
  ),
  LevelData(
    id: 17, waifuId: 3, gridSize: 3, difficulty: Difficulty.hard,
    title: 'Speed Circles ⚡',
    description: 'Tap the circles before they fade!',
    coinsReward: 28,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.tapRush,
  ),
  LevelData(
    id: 18, waifuId: 3, gridSize: 3, difficulty: Difficulty.hard,
    title: 'Rhythm & Sequence 🎵',
    description: 'Miku loves music — follow the beat!',
    coinsReward: 28,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.simonSays,
  ),
  LevelData(
    id: 19, waifuId: 3, gridSize: 3, difficulty: Difficulty.hard,
    title: 'Balloon Frenzy 🎈',
    description: 'Pop them all before time runs out!',
    coinsReward: 30,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.balloonPop,
  ),
  LevelData(
    id: 20, waifuId: 3, gridSize: 3, difficulty: Difficulty.hard,
    title: "Miku's Finale",
    description: 'The grand slam — her final burst.',
    coinsReward: 40,
  ),

  // ── Chapter 4: Rei 🌙 (hardest) ──────────────────────────────────────────
  LevelData(
    id: 21, waifuId: 4, gridSize: 3, difficulty: Difficulty.hard,
    title: 'The Void',
    description: 'Rei enters the picture.',
    coinsReward: 30,
  ),
  LevelData(
    id: 22, waifuId: 4, gridSize: 3, difficulty: Difficulty.hard,
    title: 'Mirror of Fate 🔮',
    description: 'The pattern shifts. Can you follow?',
    coinsReward: 35,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.patternMirror,
  ),
  LevelData(
    id: 23, waifuId: 4, gridSize: 3, difficulty: Difficulty.hard,
    title: 'Shadow Sequence 😺',
    description: 'What lurks between the emoji?',
    coinsReward: 35,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.emojiSequence,
  ),
  LevelData(
    id: 24, waifuId: 4, gridSize: 3, difficulty: Difficulty.hard,
    title: 'Arcane Math 🔢',
    description: 'Numbers never lie — can you solve them?',
    coinsReward: 38,
    gameType: LevelGameType.miniGame,
    miniGameType: MiniGameType.mathSprint,
  ),
  LevelData(
    id: 25, waifuId: 4, gridSize: 3, difficulty: Difficulty.hard,
    title: "Rei's Finale",
    description: 'Can you solve the final riddle?',
    coinsReward: 50,
  ),
];

/// Returns the first level ID of a waifu's section.
int sectionStartLevel(int waifuId) => waifuId * 5 + 1;


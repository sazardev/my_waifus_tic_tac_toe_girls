import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_config.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

/// The type of mini-game assigned to a level
enum MiniGameType {
  memoryMatch, // Sakura  – flip cards and find pairs
  simonSays, // Yuki    – repeat her colour sequence
  heartCatch, // Hana    – tap falling hearts
  tapRush, // Miku    – tap glowing circles
  patternMirror, // Rei     – recreate a hidden pattern
}

extension MiniGameTypeLabel on MiniGameType {
  String get label => switch (this) {
    MiniGameType.memoryMatch => 'Memory Match',
    MiniGameType.simonSays => 'Simon Says',
    MiniGameType.heartCatch => 'Heart Catch',
    MiniGameType.tapRush => 'Tap Rush',
    MiniGameType.patternMirror => 'Pattern Mirror',
  };

  String get emoji => switch (this) {
    MiniGameType.memoryMatch => '🃏',
    MiniGameType.simonSays => '🎵',
    MiniGameType.heartCatch => '♥',
    MiniGameType.tapRush => '⚡',
    MiniGameType.patternMirror => '🔮',
  };
}

class MiniGameConfig {
  final MiniGameType type;
  final WaifuModel waifu;
  final Difficulty difficulty;
  final int levelId;

  const MiniGameConfig({
    required this.type,
    required this.waifu,
    required this.difficulty,
    required this.levelId,
  });
}

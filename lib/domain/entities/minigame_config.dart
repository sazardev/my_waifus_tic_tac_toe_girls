import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_config.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

/// The type of mini-game assigned to a level
enum MiniGameType {
  memoryMatch, // flip cards and find pairs
  simonSays, // repeat a colour sequence
  heartCatch, // tap falling hearts
  tapRush, // tap glowing expanding circles
  patternMirror, // recreate a hidden grid pattern
  wordScramble, // unscramble kawaii letters
  balloonPop, // pop numbered balloons in order
  colorChain, // see & reproduce simultaneous color sequence
  mathSprint, // answer quick kawaii math questions
  emojiSequence, // remember which emojis were shown
}

extension MiniGameTypeLabel on MiniGameType {
  String get label => switch (this) {
    MiniGameType.memoryMatch => 'Memory Match',
    MiniGameType.simonSays => 'Simon Says',
    MiniGameType.heartCatch => 'Heart Catch',
    MiniGameType.tapRush => 'Tap Rush',
    MiniGameType.patternMirror => 'Pattern Mirror',
    MiniGameType.wordScramble => 'Word Scramble',
    MiniGameType.balloonPop => 'Balloon Pop',
    MiniGameType.colorChain => 'Color Chain',
    MiniGameType.mathSprint => 'Math Sprint',
    MiniGameType.emojiSequence => 'Emoji Sequence',
  };

  String get emoji => switch (this) {
    MiniGameType.memoryMatch => '🃏',
    MiniGameType.simonSays => '🎵',
    MiniGameType.heartCatch => '♥',
    MiniGameType.tapRush => '⚡',
    MiniGameType.patternMirror => '🔮',
    MiniGameType.wordScramble => '🔤',
    MiniGameType.balloonPop => '🎈',
    MiniGameType.colorChain => '🎨',
    MiniGameType.mathSprint => '🔢',
    MiniGameType.emojiSequence => '😺',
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

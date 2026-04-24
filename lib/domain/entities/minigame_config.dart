import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// The type of mini-game assigned to a level
enum MiniGameType {
  // ── Original 10 ──────────────────────────────────────────────────────────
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
  // ── New 10 ───────────────────────────────────────────────────────────────
  drawTrace, // trace kawaii waypoints with your finger in order
  puzzleSlide, // slide tiles into the correct order (8-puzzle)
  spotDiff, // find 3 differences between two emoji panels
  rhythmTap, // tap the circle at the perfect moment (beat window)
  shadowMatch, // match the blurred emoji to its correct option
  heartConnect, // connect matching-color heart pairs
  colorPaint, // paint zones with the correct color
  starTrace, // connect numbered star dots in constellation order
  waifuPuzzle, // drag 6 jigsaw tiles to their correct slots
  bubbleFloat, // tap floating numbered bubbles in ascending order
  // ── Vs-Machine 6 ──────────────────────────────────────────────────────────
  reactionDuel, // tap faster than the waifu when 'GO!' appears
  colorTerritory, // claim cells on a grid before the waifu claims them all
  cardBattle, // pick the highest-value card to win rounds vs waifu
  numberDuel, // tap the target number before the waifu does
  whackBattle, // whack more hearts than the waifu
  tileRace, // tap tiles 1→8 before the waifu finishes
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
    MiniGameType.drawTrace => 'Draw Trace',
    MiniGameType.puzzleSlide => 'Puzzle Slide',
    MiniGameType.spotDiff => 'Spot the Diff',
    MiniGameType.rhythmTap => 'Rhythm Tap',
    MiniGameType.shadowMatch => 'Shadow Match',
    MiniGameType.heartConnect => 'Heart Connect',
    MiniGameType.colorPaint => 'Color Paint',
    MiniGameType.starTrace => 'Star Trace',
    MiniGameType.waifuPuzzle => 'Waifu Puzzle',
    MiniGameType.bubbleFloat => 'Bubble Float',
    MiniGameType.reactionDuel => 'Reaction Duel',
    MiniGameType.colorTerritory => 'Color Territory',
    MiniGameType.cardBattle => 'Card Battle',
    MiniGameType.numberDuel => 'Number Duel',
    MiniGameType.whackBattle => 'Whack Battle',
    MiniGameType.tileRace => 'Tile Race',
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
    MiniGameType.drawTrace => '✏️',
    MiniGameType.puzzleSlide => '🧩',
    MiniGameType.spotDiff => '🔍',
    MiniGameType.rhythmTap => '🥁',
    MiniGameType.shadowMatch => '🌑',
    MiniGameType.heartConnect => '💕',
    MiniGameType.colorPaint => '🖌️',
    MiniGameType.starTrace => '⭐',
    MiniGameType.waifuPuzzle => '🖼️',
    MiniGameType.bubbleFloat => '🪷',
    MiniGameType.reactionDuel => '⚔️',
    MiniGameType.colorTerritory => '🗺️',
    MiniGameType.cardBattle => '🃏',
    MiniGameType.numberDuel => '🔢',
    MiniGameType.whackBattle => '🐹',
    MiniGameType.tileRace => '🏁',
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

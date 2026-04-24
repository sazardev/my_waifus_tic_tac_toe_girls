import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/services/sound_service.dart';
import 'package:my_waifu_playground/domain/entities/minigame_config.dart';
import 'package:my_waifu_playground/domain/entities/play_result.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/balloon_pop_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/color_chain_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/emoji_sequence_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/heart_catch_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/math_sprint_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/memory_match_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/pattern_mirror_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/simon_says_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/tap_rush_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/word_scramble_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/draw_trace_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/puzzle_slide_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/spot_diff_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/rhythm_tap_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/shadow_match_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/heart_connect_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/color_paint_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/star_trace_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/waifu_puzzle_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/bubble_float_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/reaction_duel_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/color_territory_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/card_battle_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/number_duel_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/whack_battle_screen.dart';
import 'package:my_waifu_playground/presentation/screens/minigames/tile_race_screen.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/presentation/widgets/dialogue_bubble.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

/// Shell wrapper for all mini-game levels.
/// Renders: waifu strip + dialogue + themed game child.
/// When the child calls [onGameEnd], navigates to /game/result.
class MiniGameScreen extends ConsumerStatefulWidget {
  final MiniGameConfig config;

  const MiniGameScreen({super.key, required this.config});

  @override
  ConsumerState<MiniGameScreen> createState() => _MiniGameScreenState();
}

class _MiniGameScreenState extends ConsumerState<MiniGameScreen> {
  String _dialogue = '';
  final List<String> _dialogueLog = [];
  bool _gameStarted = false;
  bool _gameEnded = false;

  MiniGameConfig get config => widget.config;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _triggerDialogue(DialogueTrigger.onMiniGameStart);
      setState(() => _gameStarted = true);
    });
  }

  void _triggerDialogue(DialogueTrigger trigger) {
    final lines = config.waifu.dialogues[trigger];
    if (lines == null || lines.isEmpty) return;
    final line =
        lines[(lines.length * DateTime.now().millisecond ~/ 1000).clamp(
          0,
          lines.length - 1,
        )];
    setState(() => _dialogue = line);
    _dialogueLog.add(line);
  }

  Future<void> _onGameEnd(bool won) async {
    if (_gameEnded) return;
    _gameEnded = true;

    _triggerDialogue(
      won ? DialogueTrigger.onMiniGameWin : DialogueTrigger.onMiniGameLose,
    );
    await ref
        .read(soundProvider)
        .play(won ? SoundEffect.win : SoundEffect.lose);

    // Record progress
    final levelId = config.levelId;
    if (won) {
      await ref.read(progressProvider.notifier).completeLevel(levelId);
      await ref
          .read(progressProvider.notifier)
          .awardCoins(config.waifu.id * 5 + 20);
      ref.read(progressProvider.notifier).recordWin(config.waifu.id);
    } else {
      ref.read(progressProvider.notifier).recordLoss(config.waifu.id);
    }

    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    final result = PlayResult.fromMiniGame(
      won: won,
      waifu: config.waifu,
      coinsEarned: won ? (config.waifu.id * 5 + 20) : 2,
      dialogueLog: List.unmodifiable(_dialogueLog),
    );

    context.go('/game/result', extra: result);
  }

  Widget _buildGame() {
    switch (config.type) {
      case MiniGameType.memoryMatch:
        return MemoryMatchGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.simonSays:
        return SimonSaysGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.heartCatch:
        return HeartCatchGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.tapRush:
        return TapRushGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.patternMirror:
        return PatternMirrorGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.wordScramble:
        return WordScrambleGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.balloonPop:
        return BalloonPopGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.colorChain:
        return ColorChainGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.mathSprint:
        return MathSprintGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.emojiSequence:
        return EmojiSequenceGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.drawTrace:
        return DrawTraceGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.puzzleSlide:
        return PuzzleSlideGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.spotDiff:
        return SpotDiffGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.rhythmTap:
        return RhythmTapGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.shadowMatch:
        return ShadowMatchGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.heartConnect:
        return HeartConnectGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.colorPaint:
        return ColorPaintGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.starTrace:
        return StarTraceGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.waifuPuzzle:
        return WaifuPuzzleGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.bubbleFloat:
        return BubbleFloatGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.reactionDuel:
        return ReactionDuelGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.colorTerritory:
        return ColorTerritoryGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.cardBattle:
        return CardBattleGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.numberDuel:
        return NumberDuelGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.whackBattle:
        return WhackBattleGame(waifu: config.waifu, onGameEnd: _onGameEnd);
      case MiniGameType.tileRace:
        return TileRaceGame(waifu: config.waifu, onGameEnd: _onGameEnd);
    }
  }

  @override
  Widget build(BuildContext context) {
    final waifu = config.waifu;

    return Scaffold(
      body: AnimatedBackground(
        waifu: waifu,
        child: SafeArea(
          child: Column(
            children: [
              // ── Top bar ───────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        ref.read(soundProvider).play(SoundEffect.navigate);
                        context.go('/menu');
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white70,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            config.type.emoji + ' ' + config.type.label,
                            style: GoogleFonts.pacifico(
                              color: waifu.primaryColor,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            'Level ${config.levelId} · ${waifu.name}',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    WaifuPortrait(waifu: waifu, size: 44, glowing: false),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms),

              // ── Dialogue bubble ───────────────────────────────────────────
              if (_dialogue.isNotEmpty)
                Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: DialogueBubble(
                        waifu: waifu,
                        text: _dialogue,
                        onCharTyped: () => ref
                            .read(soundProvider)
                            .play(SoundEffect.typingTick),
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: -0.1, end: 0),

              // ── Game area ─────────────────────────────────────────────────
              Expanded(
                child: _gameStarted
                    ? _buildGame()
                    : Center(
                        child: CircularProgressIndicator(
                          color: waifu.primaryColor,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

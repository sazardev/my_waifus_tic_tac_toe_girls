import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/services/sound_service.dart';
import 'package:my_waifu_playground/domain/entities/minigame_config.dart';
import 'package:my_waifu_playground/domain/entities/play_result.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/providers/locale_provider.dart';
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

/// Nombre localizado del tipo de minijuego para la cabecera del shell.
String _localizedTypeLabel(AppLocalizations l10n, MiniGameType type) =>
    switch (type) {
      MiniGameType.memoryMatch => l10n.freeMemoryMatch,
      MiniGameType.simonSays => l10n.freeSimonSays,
      MiniGameType.heartCatch => l10n.freeHeartCatch,
      MiniGameType.tapRush => l10n.freeTapRush,
      MiniGameType.patternMirror => l10n.freePatternMirror,
      MiniGameType.wordScramble => l10n.freeWordScramble,
      MiniGameType.balloonPop => l10n.freeBalloonPop,
      MiniGameType.colorChain => l10n.freeColorChain,
      MiniGameType.mathSprint => l10n.freeMathSprint,
      MiniGameType.emojiSequence => l10n.freeEmojiSequence,
      MiniGameType.drawTrace => l10n.shell_typeDrawTrace,
      MiniGameType.puzzleSlide => l10n.shell_typePuzzleSlide,
      MiniGameType.spotDiff => l10n.shell_typeSpotDiff,
      MiniGameType.rhythmTap => l10n.shell_typeRhythmTap,
      MiniGameType.shadowMatch => l10n.shell_typeShadowMatch,
      MiniGameType.heartConnect => l10n.shell_typeHeartConnect,
      MiniGameType.colorPaint => l10n.shell_typeColorPaint,
      MiniGameType.starTrace => l10n.shell_typeStarTrace,
      MiniGameType.waifuPuzzle => l10n.shell_typeWaifuPuzzle,
      MiniGameType.bubbleFloat => l10n.shell_typeBubbleFloat,
      MiniGameType.reactionDuel => l10n.shell_typeReactionDuel,
      MiniGameType.colorTerritory => l10n.shell_typeColorTerritory,
      MiniGameType.cardBattle => l10n.shell_typeCardBattle,
      MiniGameType.numberDuel => l10n.shell_typeNumberDuel,
      MiniGameType.whackBattle => l10n.shell_typeWhackBattle,
      MiniGameType.tileRace => l10n.shell_typeTileRace,
    };

class _MiniGameScreenState extends ConsumerState<MiniGameScreen> {
  String _dialogue = '';
  final List<String> _dialogueLog = [];
  bool _gameStarted = false;
  bool _gameEnded = false;
  DateTime? _lastReactionAt;
  DateTime? _lastDialogueAt;
  Timer? _idleTimer;
  int _idleFlip = 0;
  final Random _rng = Random();

  MiniGameConfig get config => widget.config;

  /// Waifu localizada en el idioma actual (diálogos traducidos).
  WaifuModel get _waifu =>
      getWaifuById(config.waifu.id, ref.read(localeProvider).languageCode);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _triggerDialogue(DialogueTrigger.onMiniGameStart);
      setState(() => _gameStarted = true);
    });
    // Charla idle: si la partida no ha dado motivos de reacción, la
    // waifu dice algo cada ~14s para que acompañe en silencio.
    _idleTimer = Timer.periodic(const Duration(seconds: 14), (_) {
      _maybeIdleChatter();
    });
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    super.dispose();
  }

  void _maybeIdleChatter() {
    if (_gameEnded || !mounted || !_gameStarted) return;
    final last = _lastDialogueAt;
    if (last != null &&
        DateTime.now().difference(last) < const Duration(seconds: 12)) {
      return;
    }
    final trigger = (_idleFlip++ % 2 == 0)
        ? DialogueTrigger.onMiniGameIdle
        : DialogueTrigger.onIdle;
    final dialogues = _waifu.dialogues;
    final lines =
        dialogues[trigger] ??
        dialogues[DialogueTrigger.onMiniGameIdle] ??
        dialogues[DialogueTrigger.onIdle];
    if (lines == null || lines.isEmpty) return;
    final line = lines[_rng.nextInt(lines.length)];
    _lastDialogueAt = DateTime.now();
    setState(() => _dialogue = line);
    _dialogueLog.add(line);
  }

  void _triggerDialogue(DialogueTrigger trigger) {
    final lines = _waifu.dialogues[trigger];
    if (lines == null || lines.isEmpty) return;
    final line =
        lines[(lines.length * DateTime.now().millisecond ~/ 1000).clamp(
          0,
          lines.length - 1,
        )];
    setState(() => _dialogue = line);
    _dialogueLog.add(line);
    _lastDialogueAt = DateTime.now();
  }

  /// Reacciones en mitad de la partida: el juego avisa de un momento
  /// (racha, fallo, rival gana una ronda…) y la waifu dice una línea
  /// acorde a su personalidad. Con throttle para no solapar bocadillos
  /// ni tapar el diálogo de fin de partida.
  void _onGameDialogue(DialogueTrigger trigger) {
    if (_gameEnded || !mounted) return;
    final now = DateTime.now();
    if (_lastReactionAt != null &&
        now.difference(_lastReactionAt!) < const Duration(seconds: 4)) {
      return;
    }
    final dialogues = _waifu.dialogues;
    final lines =
        dialogues[trigger] ??
        dialogues[DialogueTrigger.onMiniGameIdle] ??
        dialogues[DialogueTrigger.onIdle];
    if (lines == null || lines.isEmpty) return;
    _lastReactionAt = now;
    _lastDialogueAt = now;
    final line = lines[_rng.nextInt(lines.length)];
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
      waifu: _waifu,
      coinsEarned: won ? (config.waifu.id * 5 + 20) : 2,
      dialogueLog: List.unmodifiable(_dialogueLog),
    );

    context.go('/game/result', extra: result);
  }

  Widget _buildGame() {
    switch (config.type) {
      case MiniGameType.memoryMatch:
        return MemoryMatchGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.simonSays:
        return SimonSaysGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.heartCatch:
        return HeartCatchGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.tapRush:
        return TapRushGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.patternMirror:
        return PatternMirrorGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.wordScramble:
        return WordScrambleGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.balloonPop:
        return BalloonPopGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.colorChain:
        return ColorChainGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.mathSprint:
        return MathSprintGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.emojiSequence:
        return EmojiSequenceGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.drawTrace:
        return DrawTraceGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.puzzleSlide:
        return PuzzleSlideGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.spotDiff:
        return SpotDiffGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.rhythmTap:
        return RhythmTapGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.shadowMatch:
        return ShadowMatchGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.heartConnect:
        return HeartConnectGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.colorPaint:
        return ColorPaintGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.starTrace:
        return StarTraceGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.waifuPuzzle:
        return WaifuPuzzleGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.bubbleFloat:
        return BubbleFloatGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.reactionDuel:
        return ReactionDuelGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.colorTerritory:
        return ColorTerritoryGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.cardBattle:
        return CardBattleGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.numberDuel:
        return NumberDuelGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.whackBattle:
        return WhackBattleGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
      case MiniGameType.tileRace:
        return TileRaceGame(
          waifu: _waifu,
          difficulty: config.difficulty,
          onGameEnd: _onGameEnd,
          onDialogue: _onGameDialogue,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final waifu = _waifu;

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
                          color: AppColors.surfaceRaised,
                          borderRadius: BorderRadius.circular(
                            AppColors.radiusMd,
                          ),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${config.type.emoji} ${_localizedTypeLabel(l10n, config.type)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textOnDark,
                              fontSize: 17,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            l10n.levelOf(config.levelId, waifu.name),
                            style: GoogleFonts.plusJakartaSans(
                              color: AppColors.textLight,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    WaifuPortrait(waifu: waifu, size: 44),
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

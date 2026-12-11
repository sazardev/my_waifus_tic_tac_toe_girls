import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vibration/vibration.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';
import 'package:my_waifu_playground/core/services/sound_service.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/game_state.dart';
import 'package:my_waifu_playground/domain/entities/play_result.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/providers/game_provider.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/presentation/widgets/coin_display.dart';
import 'package:my_waifu_playground/presentation/widgets/dialogue_bubble.dart';
import 'package:my_waifu_playground/presentation/widgets/game_board.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

class GameScreen extends ConsumerStatefulWidget {
  final GameConfig? config;

  const GameScreen({super.key, this.config});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  Timer? _idleTimer;
  bool _dialogueTyping = false;
  int _trickRewardCoins = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final config = widget.config;
      if (config != null) {
        ref.read(gameProvider.notifier).initGame(config);
      }
      _resetIdleTimer();
    });
  }

  void _resetIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(const Duration(seconds: 8), () {
      ref.read(gameProvider.notifier).triggerIdleDialogue();
      _resetIdleTimer();
    });
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    super.dispose();
  }

  Future<void> _onCellTap(int row, int col) async {
    // Play place sound
    ref.read(soundProvider).play(SoundEffect.place);

    // Detect trick cell BEFORE the move clears it
    final gs = ref.read(gameProvider);
    if (gs?.trickRow == row && gs?.trickCol == col) {
      setState(() => _trickRewardCoins = 3);
    }

    final hasVibration =
        AppHaptics.enabled && (await Vibration.hasVibrator()) == true;
    if (hasVibration) {
      Vibration.vibrate(duration: 30, amplitude: 80);
    }
    _resetIdleTimer();
    await ref.read(gameProvider.notifier).playerMove(row, col);

    // Re-read state after playerMove (includes _finishGame streak update)
    final s = ref.read(gameProvider);
    if (s != null && s.isGameOver) {
      if (hasVibration) {
        if (s.phase == GamePhase.playerWon) {
          Vibration.vibrate(pattern: [0, 100, 50, 200]);
        } else if (s.phase == GamePhase.aiWon) {
          Vibration.vibrate(duration: 400, amplitude: 200);
        }
      }
      await Future.delayed(const Duration(milliseconds: 1600));
      final finalState = ref.read(gameProvider);
      if (mounted && finalState != null) {
        context.go('/game/result', extra: PlayResult.fromGameState(finalState));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gameState = ref.watch(gameProvider);
    final progressAsync = ref.watch(progressProvider);
    final coins = progressAsync.value?.coins ?? 0;

    // Block input while dialogue is typing
    ref.listen<GameState?>(gameProvider, (prev, next) {
      if (next == null) return;
      final sound = ref.read(soundProvider);

      // Dialogue changed → pop sound + start typing block
      if (prev?.currentDialogue != next.currentDialogue &&
          next.currentDialogue.isNotEmpty) {
        sound.play(SoundEffect.dialoguePop);
        if (mounted) setState(() => _dialogueTyping = true);
      }

      // AI just placed (thinking ended, game still running)
      if (prev?.isAIThinking == true &&
          next.isAIThinking == false &&
          !next.isGameOver) {
        sound.play(SoundEffect.aiPlace);
      }

      // Game just ended
      if ((prev?.isGameOver ?? false) == false && next.isGameOver) {
        if (next.phase == GamePhase.playerWon) {
          sound.play(SoundEffect.win);
        } else if (next.phase == GamePhase.aiWon) {
          sound.play(SoundEffect.lose);
        } else {
          sound.play(SoundEffect.draw);
        }
      }
    });

    if (gameState == null) {
      return const Scaffold(
        backgroundColor: AppColors.bgDark,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Scaffold(
      body: AnimatedBackground(
        waifu: gameState.primaryWaifu,
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  // ── Top bar ────────────────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: l10n.close,
                          onPressed: () {
                            ref.read(soundProvider).play(SoundEffect.navigate);
                            ref.read(gameProvider.notifier).clearGame();
                            context.go('/menu');
                          },
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.textOnDark,
                          ),
                        ),
                        // Undo button
                        if (!gameState.isGameOver &&
                            gameState.previousBoard != null &&
                            !gameState.undoUsed &&
                            gameState.isPlayerTurn)
                          IconButton(
                            tooltip: l10n.undoMoveTooltip,
                            onPressed: () {
                              ref.read(soundProvider).play(SoundEffect.tap);
                              ref.read(gameProvider.notifier).undoMove();
                            },
                            icon: const Icon(
                              Icons.undo_rounded,
                              color: AppColors.textOnDark,
                              size: 22,
                            ),
                          ),
                        Expanded(
                          child: _ScoreBoard(l10n: l10n, gameState: gameState),
                        ),
                        // Streak badge
                        if (gameState.winStreak >= 2)
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFFFF6B35,
                              ).withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  '🔥',
                                  style: TextStyle(fontSize: 12),
                                ),
                                Text(
                                  '×${gameState.winStreak}',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: const Color(0xFFFF6B35),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        CoinDisplay(coins: coins),
                      ],
                    ),
                  ),

                  // ── Waifu portrait + thinking indicator ────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        WaifuPortrait(
                          waifu: gameState.primaryWaifu,
                          size: 72,

                          speaking: !gameState.isAIThinking,
                        ),
                        if (gameState.secondaryWaifu != null) ...[
                          const SizedBox(width: 12),
                          WaifuPortrait(
                            waifu: gameState.secondaryWaifu!,
                            size: 56,
                          ),
                        ],
                        const SizedBox(width: 16),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _TurnBadge(l10n: l10n, gameState: gameState),
                              if (gameState.isAIThinking)
                                _ThinkingDots().animate().fadeIn(
                                  duration: const Duration(milliseconds: 200),
                                ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        // Power button
                        if (!gameState.isGameOver)
                          Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: _PowerButton(
                              l10n: l10n,
                              waifu: gameState.primaryWaifu,
                              used: gameState.powerUsed,
                              active:
                                  gameState.isPlayerTurn &&
                                  !gameState.isAIThinking &&
                                  !_dialogueTyping,
                              onTap: () {
                                ref.read(soundProvider).play(SoundEffect.tap);
                                ref.read(gameProvider.notifier).activatePower();
                              },
                            ),
                          ),
                      ],
                    ),
                  ),

                  // ── Turn timer ─────────────────────────────────────────────
                  if (gameState.timerMode && !gameState.isGameOver)
                    _TurnTimer(
                      l10n: l10n,
                      key: ValueKey(gameState.isPlayerTurn),
                      seconds: 20,
                      color: gameState.primaryWaifu.primaryColor,
                      active: gameState.isPlayerTurn && !gameState.isAIThinking,
                      onTimeUp: () {
                        final gs = ref.read(gameProvider);
                        if (gs == null || !gs.isPlayerTurn || gs.isGameOver) {
                          return;
                        }
                        final empty = <(int, int)>[];
                        for (int r = 0; r < gs.gridSize; r++) {
                          for (int c = 0; c < gs.gridSize; c++) {
                            if (gs.board[r][c] == null &&
                                !gs.isLockedCell(r, c)) {
                              empty.add((r, c));
                            }
                          }
                        }
                        if (empty.isEmpty) return;
                        final pick =
                            empty[DateTime.now().millisecondsSinceEpoch %
                                empty.length];
                        _onCellTap(pick.$1, pick.$2);
                      },
                    ),

                  // ── Swap mode banner ───────────────────────────────────────
                  if (gameState.swapModeActive)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      color: gameState.primaryWaifu.primaryColor.withValues(
                        alpha: 0.12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('♻️', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 6),
                          Text(
                            gameState.swapFirstCell == null
                                ? l10n.swapModeFirst
                                : l10n.swapModeSecond,
                            style: GoogleFonts.plusJakartaSans(
                              color: gameState.primaryWaifu.primaryColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // ── Game board ─────────────────────────────────────────────────
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: GameBoardWidget(
                          gameState: gameState,
                          onCellTap: (r, c) {
                            if (!gameState.isAIThinking && !_dialogueTyping) {
                              _onCellTap(r, c);
                            }
                          },
                        ),
                      ),
                    ),
                  ),

                  // ── Dialogue bubble ────────────────────────────────────────────
                  if (gameState.currentDialogue.isNotEmpty)
                    DialogueBubble(
                      key: ValueKey(gameState.currentDialogue),
                      waifu:
                          gameState.activeWaifuId == gameState.primaryWaifu.id
                          ? gameState.primaryWaifu
                          : (gameState.secondaryWaifu ??
                                gameState.primaryWaifu),
                      text: gameState.currentDialogue,
                      onCharTyped: () =>
                          ref.read(soundProvider).play(SoundEffect.typingTick),
                      onDone: () {
                        if (mounted) setState(() => _dialogueTyping = false);
                      },
                    ),
                ],
              ),
              // ── Trick reward badge ─────────────────────────────────────────
              if (_trickRewardCoins > 0)
                Positioned(
                  top: 56,
                  right: 16,
                  child: _TrickRewardBadge(coins: _trickRewardCoins)
                      .animate(
                        onComplete: (_) {
                          if (mounted) setState(() => _trickRewardCoins = 0);
                        },
                      )
                      .fadeIn(duration: const Duration(milliseconds: 200))
                      .moveY(
                        begin: 0,
                        end: -30,
                        duration: const Duration(milliseconds: 1200),
                        curve: Curves.easeOut,
                      )
                      .then(delay: const Duration(milliseconds: 100))
                      .fadeOut(duration: const Duration(milliseconds: 300)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreBoard extends StatelessWidget {
  final AppLocalizations l10n;
  final GameState gameState;

  const _ScoreBoard({required this.l10n, required this.gameState});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: _ScorePill(
            label: l10n.game_youLabel,
            score: gameState.playerScore,
            color: const Color(0xFFFF8FAB),
          ),
        ),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              l10n.roundOf(gameState.currentRound, gameState.totalRounds),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textLight,
                fontSize: 12,
              ),
            ),
          ),
        ),
        Flexible(
          child: _ScorePill(
            label: gameState.primaryWaifu.name,
            score: gameState.aiScore,
            color: gameState.primaryWaifu.primaryColor,
          ),
        ),
      ],
    );
  }
}

class _ScorePill extends StatelessWidget {
  final String label;
  final int score;
  final Color color;

  const _ScorePill({
    required this.label,
    required this.score,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textOnDark,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$score',
            style: GoogleFonts.plusJakartaSans(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _TurnBadge extends StatelessWidget {
  final AppLocalizations l10n;
  final GameState gameState;

  const _TurnBadge({required this.l10n, required this.gameState});

  @override
  Widget build(BuildContext context) {
    final isPlayer = gameState.isPlayerTurn && !gameState.isAIThinking;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: isPlayer
            ? const Color(0xFFFF8FAB)
            : gameState.primaryWaifu.primaryColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isPlayer ? '${l10n.yourTurn} ✕' : '${gameState.primaryWaifu.name} ♡',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.plusJakartaSans(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ThinkingDots extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Con movimiento reducido los puntos quedan estáticos (sin repeat).
    // Sin clave ARB para «thinking»: el estado ya lo anuncia el TurnBadge
    // visible junto a los puntos; se anota la clave en el reporte.
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: List.generate(3, (i) {
          final dot = Container(
            margin: const EdgeInsets.only(right: 4),
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          );
          if (reduceMotion) return dot;
          return dot
              .animate(
                onPlay: (c) => c.repeat(),
                delay: Duration(milliseconds: i * 200),
              )
              .fadeIn(duration: const Duration(milliseconds: 300))
              .fadeOut(duration: const Duration(milliseconds: 300));
        }),
      ),
    );
  }
}

class _TrickRewardBadge extends StatelessWidget {
  final int coins;
  const _TrickRewardBadge({required this.coins});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.gold,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.monetization_on_rounded,
            color: AppColors.bgDark,
            size: 17,
          ),
          const SizedBox(width: 5),
          Text(
            '+$coins',
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.bgDark,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Turn Timer ────────────────────────────────────────────────────────────────

class _TurnTimer extends StatefulWidget {
  final AppLocalizations l10n;
  final int seconds;
  final Color color;
  final VoidCallback onTimeUp;
  final bool active;

  const _TurnTimer({
    super.key,
    required this.l10n,
    required this.seconds,
    required this.color,
    required this.onTimeUp,
    required this.active,
  });

  @override
  State<_TurnTimer> createState() => _TurnTimerState();
}

class _TurnTimerState extends State<_TurnTimer> {
  late int _remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remaining = widget.seconds;
    if (widget.active) _startTimer();
  }

  @override
  void didUpdateWidget(_TurnTimer old) {
    super.didUpdateWidget(old);
    if (widget.active != old.active) {
      if (widget.active) {
        _remaining = widget.seconds;
        _startTimer();
      } else {
        _timer?.cancel();
      }
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _remaining--);
      if (_remaining <= 0) {
        t.cancel();
        widget.onTimeUp();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frac = (_remaining / widget.seconds).clamp(0.0, 1.0);
    final barColor = frac > 0.4
        ? widget.color
        : (frac > 0.2 ? Colors.orange : Colors.red);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: frac,
                minHeight: 6,
                backgroundColor: AppColors.hairline,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$_remaining',
            style: GoogleFonts.plusJakartaSans(
              color: barColor,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            widget.l10n.game_secondsSuffix,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textLight,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Power Button ──────────────────────────────────────────────────────────────

class _PowerButton extends StatelessWidget {
  final AppLocalizations l10n;
  final dynamic waifu;
  final bool used;
  final bool active;
  final VoidCallback onTap;

  const _PowerButton({
    required this.l10n,
    required this.waifu,
    required this.used,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = waifu.primaryColor as Color;
    final enabled = !used && active;

    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: enabled
                    ? color.withValues(alpha: 0.14)
                    : AppColors.surfaceRaised.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    waifu.emoji as String,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    used
                        ? l10n.game_powerUsed
                        : _powerName(l10n, waifu.id as int),
                    style: GoogleFonts.plusJakartaSans(
                      color: enabled ? color : AppColors.textLight,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _powerName(AppLocalizations l10n, int waifuId) {
    switch (waifuId) {
      case 0:
        return l10n.game_powerPeek;
      case 1:
        return l10n.game_powerFreeze;
      case 2:
        return l10n.game_powerSwap;
      case 3:
        return l10n.game_powerDouble;
      case 4:
        return l10n.game_powerOracle;
      default:
        return l10n.game_powerDefault;
    }
  }
}

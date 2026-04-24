import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vibration/vibration.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/app_colors.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/services/sound_service.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_config.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_state.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/play_result.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/game_provider.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/progress_provider.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/animated_background.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/coin_display.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/dialogue_bubble.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/game_board.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/waifu_portrait.dart';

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

    final hasVibration = (await Vibration.hasVibrator()) == true;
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
        backgroundColor: Color(0xFF1A0A15),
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
                          Tooltip(
                            message: 'Undo last move (-5 🪙)',
                            child: IconButton(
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
                          ),
                        Expanded(child: _ScoreBoard(gameState: gameState)),
                        // Streak badge
                        if (gameState.winStreak >= 2)
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6B35).withAlpha(40),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFFF6B35).withAlpha(120),
                              ),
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
                                  style: GoogleFonts.nunito(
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
                          glowing: gameState.isAIThinking,
                          speaking: !gameState.isAIThinking,
                        ),
                        if (gameState.secondaryWaifu != null) ...[
                          const SizedBox(width: 12),
                          WaifuPortrait(
                            waifu: gameState.secondaryWaifu!,
                            size: 56,
                            glowing:
                                gameState.isAIThinking &&
                                gameState.activeWaifuId ==
                                    gameState.secondaryWaifu!.id,
                          ),
                        ],
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _TurnBadge(gameState: gameState),
                            if (gameState.isAIThinking)
                              _ThinkingDots().animate().fadeIn(
                                duration: const Duration(milliseconds: 200),
                              ),
                          ],
                        ),
                        const Spacer(),
                        // Power button
                        if (!gameState.isGameOver)
                          Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: _PowerButton(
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
                      color: gameState.primaryWaifu.primaryColor.withAlpha(30),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('♻️', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 6),
                          Text(
                            gameState.swapFirstCell == null
                                ? 'Swap Mode — Tap first cell'
                                : 'Now tap second cell to swap!',
                            style: GoogleFonts.nunito(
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
  final GameState gameState;

  const _ScoreBoard({required this.gameState});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ScorePill(
          label: 'You',
          score: gameState.playerScore,
          color: const Color(0xFFFF8FAB),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            '${gameState.currentRound}/${gameState.totalRounds}',
            style: GoogleFonts.nunito(color: AppColors.textLight, fontSize: 12),
          ),
        ),
        _ScorePill(
          label: gameState.primaryWaifu.name,
          score: gameState.aiScore,
          color: gameState.primaryWaifu.primaryColor,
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
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(100)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.nunito(
              color: AppColors.textOnDark,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$score',
            style: GoogleFonts.nunito(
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
  final GameState gameState;

  const _TurnBadge({required this.gameState});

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
        isPlayer ? 'Your turn ✕' : '${gameState.primaryWaifu.name} ♡',
        style: GoogleFonts.nunito(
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
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: List.generate(
          3,
          (i) =>
              Container(
                    margin: const EdgeInsets.only(right: 4),
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  )
                  .animate(
                    onPlay: (c) => c.repeat(),
                    delay: Duration(milliseconds: i * 200),
                  )
                  .fadeIn(duration: const Duration(milliseconds: 300))
                  .fadeOut(duration: const Duration(milliseconds: 300)),
        ),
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
        color: const Color(0xFFFFD700),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.amber.withValues(alpha: 0.55),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🪙', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 5),
          Text(
            '+$coins',
            style: GoogleFonts.nunito(
              color: Colors.black,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Turn Timer ────────────────────────────────────────────────────────────────

class _TurnTimer extends StatefulWidget {
  final int seconds;
  final Color color;
  final VoidCallback onTimeUp;
  final bool active;

  const _TurnTimer({
    super.key,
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
                backgroundColor: Colors.white.withAlpha(20),
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$_remaining',
            style: GoogleFonts.nunito(
              color: barColor,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            ' s',
            style: GoogleFonts.nunito(color: AppColors.textLight, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

// ── Power Button ──────────────────────────────────────────────────────────────

class _PowerButton extends StatelessWidget {
  final dynamic waifu;
  final bool used;
  final bool active;
  final VoidCallback onTap;

  const _PowerButton({
    required this.waifu,
    required this.used,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = waifu.primaryColor as Color;
    final enabled = !used && active;

    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: enabled ? color.withAlpha(40) : Colors.white.withAlpha(10),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: enabled ? color.withAlpha(180) : Colors.white.withAlpha(30),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(waifu.emoji as String, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 4),
            Text(
              used ? 'Used' : _powerName(waifu.id as int),
              style: GoogleFonts.nunito(
                color: enabled ? color : AppColors.textLight,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _powerName(int waifuId) {
    switch (waifuId) {
      case 0:
        return 'Peek ✨';
      case 1:
        return 'Freeze ❄️';
      case 2:
        return 'Swap ♻️';
      case 3:
        return 'Double ♡♡';
      case 4:
        return 'Oracle 🔮';
      default:
        return 'Power ✨';
    }
  }
}

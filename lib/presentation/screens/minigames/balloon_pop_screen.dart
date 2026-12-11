import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';

/// Balloon Pop — numbered balloons float upward. Tap them in ascending
/// order. Wrong tap or letting the target balloon escape = mistake;
/// running out of mistakes loses. Balloon count, time limit, float speed
/// and mistake allowance scale with [Difficulty]: easy is a gentle
/// 10 balloons / 62 s with a slow drift, 4 mistakes and a subtle pulse on
/// the next target; normal is the former easy, hard is the former normal.
/// Each balloon floats on its own animation controller so the 50 ms
/// full-screen rebuild is gone.
class BalloonPopGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const BalloonPopGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<BalloonPopGame> createState() => _BalloonPopGameState();
}

class _Balloon {
  final int number;
  double x; // 0.0 – 1.0 of screen width
  double y; // start height of the current float cycle (1.05 = bottom)
  double speed; // fraction of height per 50 ms tick
  Duration floatDuration; // time to drift from [y] past the top edge
  int cycle = 0; // bumped on respawn so the view restarts its controller
  bool popped = false;
  bool wrong = false;
  // Golden balloon (normal/hard only, ~10% of spawns): popping it as the
  // target counts normally; tapping it out of order is free and refunds
  // one mistake (consuming the gold). Assigned once at spawn.
  bool isGolden = false;

  _Balloon({
    required this.number,
    required this.x,
    required this.y,
    required this.speed,
    required this.floatDuration,
    this.isGolden = false,
  });
}

class _BalloonPopGameState extends State<BalloonPopGame> {
  // easy = 10 balloons / 62 s, slow drift, 4 mistakes; normal = former
  // easy; hard = former normal.
  int get _maxMistakes => switch (widget.difficulty) {
    Difficulty.easy => 4,
    Difficulty.normal => 3,
    Difficulty.hard => 3,
  };
  int get _totalBalloons => switch (widget.difficulty) {
    Difficulty.easy => 10,
    Difficulty.normal => 11,
    Difficulty.hard => 12,
  };
  int get _timeLimit => switch (widget.difficulty) {
    Difficulty.easy => 62,
    Difficulty.normal => 53,
    Difficulty.hard => 47,
  };
  double get _speedFactor => switch (widget.difficulty) {
    Difficulty.easy => 0.85,
    Difficulty.normal => 0.95,
    Difficulty.hard => 1.1,
  };

  final _rnd = Random();
  late List<_Balloon> _balloons;
  int _nextTarget = 1;
  int _mistakes = 0;
  int _streak = 0;
  int _missStreak = 0; // mistakes in a row without a correct pop between
  late int _timeLeft;
  bool _ended = false;
  Timer? _countdown;

  static const _balloonEmojis = ['🎈', '🎀', '❤️', '💜', '💙', '💛'];

  double _baseSpeed() => (0.0010 + _rnd.nextDouble() * 0.0008) * _speedFactor;

  // Time to drift from [fromY] to past the top edge (-0.15). Escalation:
  // the field drifts up to 35% faster by the end, baked in at spawn/respawn.
  Duration _floatDurationFor(double fromY, double speedPerTick) {
    final progress = ((_nextTarget - 1) / _totalBalloons).clamp(0.0, 1.0);
    final perSec = speedPerTick * 20 * (1 + progress * 0.35);
    final ms = ((fromY + 0.15) / perSec * 1000).round();
    return Duration(milliseconds: ms);
  }

  @override
  void initState() {
    super.initState();
    _timeLeft = _timeLimit;
    _spawnBalloons();
    _startTimer();
  }

  @override
  void dispose() {
    _countdown?.cancel();
    super.dispose();
  }

  void _spawnBalloons() {
    // Deal balloons onto a jittered 3-column grid of shuffled slots so
    // numbers never start out stacked on top of each other.
    const cols = 3;
    final total = _totalBalloons;
    final rows = (total + cols - 1) ~/ cols;
    final slots = List.generate(total, (i) => i)..shuffle(_rnd);
    _balloons = List.generate(total, (i) {
      final slot = slots[i];
      final col = slot % cols;
      final row = slot ~/ cols;
      final x = ((col + 0.5) / cols + (_rnd.nextDouble() - 0.5) * 0.08).clamp(
        0.08,
        0.92,
      );
      final y = ((row + 0.5) / rows + (_rnd.nextDouble() - 0.5) * 0.06).clamp(
        0.12,
        0.9,
      );
      final speed = _baseSpeed();
      final startY = y.toDouble();
      return _Balloon(
        number: i + 1,
        x: x.toDouble(),
        y: startY,
        speed: speed,
        floatDuration: _floatDurationFor(startY, speed),
        // Golden balloons exist only on normal/hard.
        isGolden:
            widget.difficulty != Difficulty.easy && _rnd.nextDouble() < 0.10,
      );
    });
  }

  void _startTimer() {
    _countdown?.cancel();
    _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_ended || !mounted) {
        t.cancel();
        return;
      }
      setState(() => _timeLeft = max(0, _timeLeft - 1));
      if (_timeLeft <= 0) {
        t.cancel();
        _endGame(false);
      }
    });
  }

  // Called by a balloon's own controller when it drifts past the top.
  void _onBalloonEscaped(_Balloon balloon) {
    if (_ended || !mounted || balloon.popped) return;
    if (balloon.number == _nextTarget) {
      // The current target escaped: mistake, and the sequence advances.
      setState(() {
        balloon.popped = true;
        _mistakes++;
        _streak = 0;
        _missStreak++;
        _nextTarget++;
      });
      AppHaptics.medium();
      if (_missStreak == 2 &&
          _mistakes < _maxMistakes &&
          _nextTarget <= _totalBalloons) {
        widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
      }
      // End outside setState. If the escaping balloon was the last one there
      // are no targets left to pop, so the run is over (not a hang until the
      // timer expires).
      if (_mistakes >= _maxMistakes || _nextTarget > _totalBalloons) {
        _endGame(false);
      }
    } else {
      // Not the target yet (or already passed): re-spawn at the bottom with
      // a new cycle so it can never be stranded off-screen.
      setState(() {
        balloon.y = 1.05;
        balloon.x = 0.05 + _rnd.nextDouble() * 0.85;
        balloon.speed = _baseSpeed();
        balloon.floatDuration = _floatDurationFor(balloon.y, balloon.speed);
        balloon.cycle++;
      });
    }
  }

  void _onTap(_Balloon balloon) {
    if (_ended || balloon.popped || balloon.wrong) return;
    if (balloon.number == _nextTarget) {
      _streak++;
      _missStreak = 0;
      AppHaptics.light();
      setState(() {
        balloon.popped = true;
        _nextTarget++;
      });
      // Milestones: streak of 3+, or one balloon from winning.
      if (_nextTarget <= _totalBalloons &&
          (_streak >= 3 || _nextTarget == _totalBalloons)) {
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      }
      if (_nextTarget > _totalBalloons) {
        _endGame(true);
      }
    } else if (balloon.number > _nextTarget && balloon.isGolden) {
      // Golden balloon tapped out of order: no penalty, and it refunds one
      // mistake (never below zero, so at most back to the initial lives).
      // The gold is consumed — the balloon stays in play and must still be
      // popped in order later, so it cannot be farmed.
      balloon.isGolden = false;
      AppHaptics.light();
      setState(() => _mistakes = max(0, _mistakes - 1));
    } else if (balloon.number > _nextTarget) {
      // Wrong order. The `wrong` guard above stops repeat taps on the same
      // balloon from farming extra mistakes during the flash.
      _streak = 0;
      _missStreak++;
      AppHaptics.medium();
      setState(() {
        balloon.wrong = true;
        _mistakes++;
      });
      if (_missStreak == 2 && _mistakes < _maxMistakes) {
        widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
      }
      Future.delayed(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        setState(() => balloon.wrong = false);
      });
      if (_mistakes >= _maxMistakes) _endGame(false);
    }
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    _countdown?.cancel();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;

    return Column(
      children: [
        // ── Status bar ────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Mistakes
              Row(
                children: List.generate(
                  _maxMistakes,
                  (i) => Icon(
                    i < _mistakes ? Icons.favorite_border : Icons.favorite,
                    color: i < _mistakes
                        ? AppColors.textLight
                        : AppColors.danger,
                    size: 22,
                  ),
                ),
              ),
              // Target
              Text(
                _streak >= 2
                    ? l10n.mg1_balloonNextStreak(
                        min(_nextTarget, _totalBalloons),
                        _streak,
                      )
                    : l10n.mg1_balloonNext(min(_nextTarget, _totalBalloons)),
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  color: color,
                  fontSize: 18,
                ),
              ),
              // Timer
              Text(
                '⏱ $_timeLeft s',
                style: GoogleFonts.plusJakartaSans(
                  color: _timeLeft <= (_timeLimit * 0.2).ceil()
                      ? AppColors.danger
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 300.ms),

        const SizedBox(height: 8),

        // ── Play area ─────────────────────────────────────────────────
        Expanded(
          child: LayoutBuilder(
            builder: (ctx, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;
              // Each balloon floats itself on its own controller (keyed by
              // number + cycle); the parent rebuilds only on tap/escape.
              return Stack(
                children: _balloons.map((b) {
                  if (b.popped && !b.wrong) return const SizedBox.shrink();
                  final emojiIdx = (b.number - 1) % _balloonEmojis.length;
                  return _BalloonView(
                    key: ValueKey('${b.number}_${b.cycle}'),
                    balloon: b,
                    maxWidth: w,
                    maxHeight: h,
                    color: color,
                    emoji: _balloonEmojis[emojiIdx],
                    isNextTarget: b.number == _nextTarget,
                    pulseNext: widget.difficulty == Difficulty.easy,
                    onTap: () => _onTap(b),
                    onEscaped: () => _onBalloonEscaped(b),
                  );
                }).toList(),
              );
            },
          ),
        ),

        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            widget.difficulty != Difficulty.easy
                ? l10n.mg1_balloonHintGold(_totalBalloons, _maxMistakes)
                : l10n.mg1_balloonHint(_totalBalloons, _maxMistakes),
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textLight,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}

/// One balloon. Owns its [AnimationController] so the upward drift runs at
/// vsync without rebuilding the whole screen every 50 ms. On easy the next
/// target gets a subtle deliberate pulse to help the eye.
class _BalloonView extends StatefulWidget {
  final _Balloon balloon;
  final double maxWidth;
  final double maxHeight;
  final Color color;
  final String emoji;
  final bool isNextTarget;
  final bool pulseNext;
  final VoidCallback onTap;
  final VoidCallback onEscaped;

  const _BalloonView({
    super.key,
    required this.balloon,
    required this.maxWidth,
    required this.maxHeight,
    required this.color,
    required this.emoji,
    required this.isNextTarget,
    required this.pulseNext,
    required this.onTap,
    required this.onEscaped,
  });

  @override
  State<_BalloonView> createState() => _BalloonViewState();
}

class _BalloonViewState extends State<_BalloonView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl =
        AnimationController(vsync: this, duration: widget.balloon.floatDuration)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && !widget.balloon.popped) {
              widget.onEscaped();
            }
          });
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final balloon = widget.balloon;
    final startY = balloon.y;
    Widget body = Container(
      width: 56,
      height: 68,
      decoration: BoxDecoration(
        color: balloon.wrong
            ? AppColors.danger.withValues(alpha: 0.4)
            : balloon.isGolden
            ? AppColors.gold.withValues(alpha: 0.55)
            : widget.color.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(widget.emoji, style: const TextStyle(fontSize: 18)),
          Text(
            '${balloon.number}',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
    // Reduced motion: no repeating pulse when animations are disabled.
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (widget.pulseNext &&
        widget.isNextTarget &&
        !balloon.wrong &&
        !reduceMotion) {
      body = body
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(begin: 1.0, end: 1.07, duration: 600.ms);
    }

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final y = startY + (-0.15 - startY) * _ctrl.value;
        return Positioned(
          left: balloon.x * widget.maxWidth - 28,
          top: y * widget.maxHeight - 40,
          child: GestureDetector(
            onTap: widget.onTap,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: balloon.wrong ? 0.3 : 1.0,
              child: body,
            ),
          ),
        );
      },
    );
  }
}

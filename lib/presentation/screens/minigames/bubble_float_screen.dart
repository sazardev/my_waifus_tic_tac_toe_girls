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

/// Bubble Float 🫧
/// 8 numbered bubbles float around the screen. Tap them in order 1→8.
/// Difficulty scales drift speed and time: easy ×0.55 / 45s, normal ×0.72
/// / 40s, hard ×1.0 / 38s. Every popped bubble speeds the rest up a little.
/// Movement runs on a localized [AnimationController] + [AnimatedBuilder]
/// over the bubble stack only — no global setState per frame.
///
/// Humanized rival = the drift itself: personality speed traits, ~5s mood
/// segments (hesitations/bursts/theatrical pauses by personality), a
/// mysterious surge in the second half, and a normal/hard-only pace-based
/// rubber-band (vs the pace expected from elapsed time). Easy only
/// honours shy drift ×(1/1.08).
class BubbleFloatGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const BubbleFloatGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<BubbleFloatGame> createState() => _BubbleFloatGameState();
}

class _BubbleFloatGameState extends State<BubbleFloatGame>
    with SingleTickerProviderStateMixin {
  static const _count = 8;
  static const _bubbleSize = 64.0;

  // Drift speed multiplier per frame step and time limit per difficulty.
  double get _baseSpeed => switch (widget.difficulty) {
    Difficulty.easy => 0.55,
    Difficulty.normal => 0.72,
    Difficulty.hard => 1.0,
  };
  int get _totalSeconds => switch (widget.difficulty) {
    Difficulty.easy => 45,
    Difficulty.normal => 40,
    Difficulty.hard => 38,
  };

  int _nextTap = 1;
  late int _timeLeft;
  bool _ended = false;
  final List<bool> _tapped = List.filled(_count, false);
  final Set<int> _wrongFlash = {}; // indices currently flashing red
  int? _wrongNextTap;
  int _streak = 0;
  double _moodFactor = 1.0;
  int _moodSegment = -1;
  bool _saidPlayerThreat = false;
  bool _saidAiMatchPoint = false;

  final Random _rnd = Random();

  // Bubble positions and velocities (normalized 0..1)
  late List<Offset> _positions;
  late List<Offset> _velocities;
  Timer? _countTimer;
  Timer? _wrongTimer;
  Timer? _endTimer;

  // Localized movement clock: 1s repeat, listener advances positions by the
  // elapsed delta and the AnimatedBuilder rebuilds only the bubble stack.
  late final AnimationController _moveController;
  double _lastMoveValue = 0;

  @override
  void initState() {
    super.initState();
    _timeLeft = _totalSeconds;
    _positions = List.generate(
      _count,
      (_) =>
          Offset(0.1 + _rnd.nextDouble() * 0.8, 0.1 + _rnd.nextDouble() * 0.8),
    );
    // Per-bubble variance so the field never moves in lockstep: ±20% on
    // easy, ±30% on normal/hard.
    final spread = widget.difficulty == Difficulty.easy ? 0.2 : 0.3;
    _velocities = List.generate(_count, (_) {
      final angle = _rnd.nextDouble() * 2 * pi;
      final magnitude = 1 - spread + _rnd.nextDouble() * 2 * spread;
      return Offset(cos(angle) * magnitude, sin(angle) * magnitude);
    });

    _moveController =
        AnimationController(vsync: this, duration: const Duration(seconds: 1))
          ..addListener(_tickMovement)
          ..repeat();
    _countTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _ended) return;
      _updateMood();
      setState(() {
        if (_timeLeft > 0) _timeLeft--;
      });
      // Rival match point: 10s left and still under half popped.
      final done = _tapped.where((t) => t).length;
      if (_timeLeft == 10 && done < _count ~/ 2 && !_saidAiMatchPoint) {
        _saidAiMatchPoint = true;
        widget.onDialogue?.call(DialogueTrigger.onAIWin);
      }
      if (_timeLeft <= 0) _end(false);
    });
  }

  @override
  void dispose() {
    _moveController.dispose();
    _countTimer?.cancel();
    _wrongTimer?.cancel();
    _endTimer?.cancel();
    super.dispose();
  }

  /// Rolls a new ~5s mood segment (hesitation/burst/theatrical pause by
  /// personality) from the 1s countdown — no extra timers, no per-frame work.
  /// Speed factors are the inverse of the time multipliers used elsewhere.
  void _updateMood() {
    if (widget.difficulty == Difficulty.easy) return; // mood stays 1.0
    final elapsed = _totalSeconds - _timeLeft;
    final segment = elapsed ~/ 5;
    if (segment == _moodSegment) return;
    _moodSegment = segment;
    var mood = 1.0;
    final roll = _rnd.nextDouble();
    final done = _tapped.where((t) => t).length;
    final expected = _totalSeconds == 0
        ? 0.0
        : elapsed / _totalSeconds * _count;
    switch (widget.waifu.personality) {
      case WaifuPersonality.shy:
        if (roll < 0.08) mood = 1 / 1.35; // hesitation segment
      case WaifuPersonality.tsundere:
        if (roll < 0.15) mood = 1 / 0.82; // burst segment
      case WaifuPersonality.flirty:
        if (done - expected <= -2 && roll < 0.20) {
          mood = 1 / 1.25; // theatrical pause while ahead of pace
        }
      case WaifuPersonality.cheerful:
        if (roll < 0.10) mood = 1 / 0.88; // energy burst segment
      case WaifuPersonality.mysterious:
        break; // steady; surge handled in [_driftFactor]
    }
    _moodFactor = mood;
  }

  /// Total drift speed factor: personality base + mood segment + pace
  /// rubber-band and mysterious surge (normal/hard only; easy = shy only).
  /// Ahead of pace by 2+ bubbles → drifts faster ×1.06; behind by 2+ →
  /// ×0.94. Mysterious: +2% speed per 5s of the second half, cap +12%.
  double get _driftFactor {
    final p = widget.waifu.personality;
    if (widget.difficulty == Difficulty.easy) {
      return p == WaifuPersonality.shy ? 1 / 1.08 : 1.0;
    }
    var f = switch (p) {
      WaifuPersonality.shy => 1 / 1.08,
      WaifuPersonality.tsundere => 1 / 0.94,
      WaifuPersonality.flirty => 1.0,
      WaifuPersonality.cheerful => 1 / 0.98,
      WaifuPersonality.mysterious => 1.0,
    };
    f *= _moodFactor;
    final elapsed = _totalSeconds - _timeLeft;
    final done = _tapped.where((t) => t).length;
    final expected = _totalSeconds == 0
        ? 0.0
        : elapsed / _totalSeconds * _count;
    final pace = done - expected;
    if (pace >= 2) {
      f *= 1.06;
    } else if (pace <= -2) {
      f *= 0.94;
    }
    if (p == WaifuPersonality.mysterious) {
      final lateSteps = ((elapsed - _totalSeconds ~/ 2) ~/ 5).clamp(0, 6);
      f *= 1 + 0.02 * lateSteps;
    }
    return f;
  }

  /// Advances bubble positions by the controller's elapsed delta (in ms,
  /// wrapping at each repeat) without setState: the AnimatedBuilder around
  /// the bubble stack re-reads the mutated positions on its own rebuild.
  /// Tempo matches the old 33ms step: step scales with deltaMs / 33.
  void _tickMovement() {
    final value = _moveController.value;
    var delta = value - _lastMoveValue;
    _lastMoveValue = value;
    if (delta < 0) delta += 1; // wrapped past the 1s repeat boundary
    if (_ended || !mounted || delta <= 0) return;
    final deltaMs = delta * _moveController.duration!.inMilliseconds;
    // Escalation: each popped bubble makes the remaining ones drift +4%.
    final done = _tapped.where((t) => t).length;
    final speed =
        _baseSpeed * (1 + 0.04 * done) * _driftFactor * (deltaMs / 33);
    for (int i = 0; i < _count; i++) {
      if (_tapped[i]) continue;
      double x = _positions[i].dx + _velocities[i].dx * speed / 600;
      double y = _positions[i].dy + _velocities[i].dy * speed / 600;
      double vx = _velocities[i].dx;
      double vy = _velocities[i].dy;
      if (x <= 0.05 || x >= 0.95) vx = -vx;
      if (y <= 0.05 || y >= 0.95) vy = -vy;
      x = x.clamp(0.05, 0.95);
      y = y.clamp(0.05, 0.95);
      _positions[i] = Offset(x, y);
      _velocities[i] = Offset(vx, vy);
    }
  }

  void _onBubbleTap(int num) {
    if (_ended || !mounted) return;
    if (num != _nextTap) {
      // Wrong order — flash red and show message
      unawaited(AppHaptics.medium());
      setState(() {
        _wrongFlash.add(num - 1);
        _wrongNextTap = _nextTap;
        _streak = 0;
      });
      // Cancel any previous flash timer so overlapping wrong taps don't
      // clear the newest flash early.
      _wrongTimer?.cancel();
      _wrongTimer = Timer(const Duration(milliseconds: 300), () {
        if (!mounted || _ended) return;
        setState(() {
          _wrongFlash.remove(num - 1);
          _wrongNextTap = null;
        });
      });
      return;
    }
    unawaited(AppHaptics.light());
    setState(() {
      _tapped[num - 1] = true;
      _nextTap++;
      _streak++;
    });
    // Player on match point (6/8 popped): one threat line.
    if (_nextTap - 1 >= 6 && !_saidPlayerThreat) {
      _saidPlayerThreat = true;
      widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
    }
    if (_nextTap > _count) {
      _end(true);
    }
  }

  void _end(bool won) {
    if (_ended) return;
    _ended = true;
    _moveController.stop();
    _countTimer?.cancel();
    _wrongTimer?.cancel();
    _endTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;
    final done = _tapped.where((t) => t).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BChip(
                label: '🫧 $done/$_count${_streak >= 2 ? ' 🔥$_streak' : ''}',
                color: color,
              ),
              _BChip(
                label: '⏱ ${_timeLeft}s',
                color: _timeLeft <= 10
                    ? AppColors.danger
                    : AppColors.textSecondary,
              ),
              _BChip(
                label: l10n.mg4_nextTile(_nextTap),
                color: AppColors.textSecondary,
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          if (_wrongNextTap != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.mg4_tapTileFirst(_wrongNextTap!),
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.danger,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ).animate().shake(duration: 300.ms),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (ctx, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                // Only this stack rebuilds per animation tick; the header
                // chips above stay out of the per-frame rebuild path.
                return AnimatedBuilder(
                  animation: _moveController,
                  builder: (ctx, _) {
                    return Stack(
                      children: List.generate(_count, (idx) {
                        final num = idx + 1;
                        final isTapped = _tapped[idx];
                        final isNext = num == _nextTap;
                        final isWrong = _wrongFlash.contains(idx);
                        final pos = _positions[idx];

                        return Positioned(
                          left: pos.dx * w - _bubbleSize / 2,
                          top: pos.dy * h - _bubbleSize / 2,
                          child: isTapped
                              ? const SizedBox(
                                  width: _bubbleSize,
                                  height: _bubbleSize,
                                )
                              : GestureDetector(
                                  onTap: () => _onBubbleTap(num),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    width: _bubbleSize,
                                    height: _bubbleSize,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isWrong
                                          ? AppColors.danger.withValues(
                                              alpha: 0.45,
                                            )
                                          : isNext
                                          ? color.withValues(alpha: 0.35)
                                          : color.withValues(alpha: 0.12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '$num',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontWeight: FontWeight.w800,
                                          color: (isNext || isWrong)
                                              ? Colors.white
                                              : Colors.white60,
                                          fontSize: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                        );
                      }),
                    );
                  },
                );
              },
            ),
          ),
          Text(
            l10n.mg4_bubbleInstruction(_count),
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textLight,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _BChip extends StatelessWidget {
  final String label;
  final Color color;
  const _BChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

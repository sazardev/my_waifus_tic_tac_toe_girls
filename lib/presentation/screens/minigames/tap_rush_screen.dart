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

/// Miku's mini-game: expanding circles appear at random positions.
/// Tap each one while it is still visible. Running out of misses loses;
/// reaching the hit target wins. Hits, time, spawn rate, miss allowance
/// and circle lifetime scale with [Difficulty]: easy is a gentle
/// 16 hits / 48 s with long-lived circles and 4 misses, normal is the
/// former easy, hard is the former normal. Each circle animates on its
/// own controller so the 50 ms full-screen rebuild is gone.
class TapRushGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const TapRushGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<TapRushGame> createState() => _TapRushGameState();
}

class _Circle {
  final String id;
  final double x; // fraction of width (centre)
  final double y; // fraction of height (centre)
  final Duration lifetime; // visible window before it expires
  bool hit = false;

  _Circle({
    required this.id,
    required this.x,
    required this.y,
    required this.lifetime,
  });
}

class _TapRushGameState extends State<TapRushGame> {
  final _rnd = Random();

  int get _totalTime => switch (widget.difficulty) {
    Difficulty.easy => 48,
    Difficulty.normal => 42,
    Difficulty.hard => 40,
  };
  int get _targetHits => switch (widget.difficulty) {
    Difficulty.easy => 16,
    Difficulty.normal => 19,
    Difficulty.hard => 22,
  };
  int get _maxMisses => switch (widget.difficulty) {
    Difficulty.easy => 4,
    Difficulty.normal => 3,
    Difficulty.hard => 3,
  };
  int get _spawnMs => switch (widget.difficulty) {
    Difficulty.easy => 700,
    Difficulty.normal => 700,
    Difficulty.hard => 650,
  };
  // Scale grow per 50 ms tick; 1/step ticks ≈ visible lifetime. Easy's
  // step is ~30% smaller than the former easy, so circles live ~30% longer.
  double get _baseStep => switch (widget.difficulty) {
    Difficulty.easy => 0.029,
    Difficulty.normal => 0.038,
    Difficulty.hard => 0.042,
  };

  final List<_Circle> _circles = [];
  int _hits = 0;
  int _misses = 0;
  int _streak = 0;
  int _missStreak = 0; // circles expired in a row without a hit between
  late int _timeLeft;
  int _nextId = 0;
  bool _ended = false;

  Timer? _gameTimer;
  Timer? _spawnTimer;

  @override
  void initState() {
    super.initState();
    _timeLeft = _totalTime;
    _startTimers();
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    super.dispose();
  }

  void _startTimers() {
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _ended) return;
      setState(() => _timeLeft = max(0, _timeLeft - 1));
      if (_timeLeft <= 0) _endGame(_hits >= _targetHits);
    });

    _spawnTimer = Timer.periodic(Duration(milliseconds: _spawnMs), (_) {
      if (_ended || !mounted) return;
      // Escalation: circles spawned near the target live up to ~23% less.
      // Step is scale per 50 ms tick; convert to a lifetime so each circle
      // animates on its own controller (see _TapCircleView).
      final progress = (_hits / _targetHits).clamp(0.0, 1.0);
      final step = _baseStep * (1 + progress * 0.3);
      final lifetimeMs = (1 / step * 50).round();
      setState(() {
        _circles.add(
          _Circle(
            id: '${_nextId++}',
            x: _rnd.nextDouble() * 0.8 + 0.1,
            y: _rnd.nextDouble() * 0.8 + 0.1,
            lifetime: Duration(milliseconds: lifetimeMs),
          ),
        );
      });
    });
  }

  // Called by a circle's own controller when its lifetime runs out.
  void _onCircleExpired(String id) {
    if (_ended || !mounted) return;
    final idx = _circles.indexWhere((c) => c.id == id && !c.hit);
    if (idx == -1) return;
    final lostStreak = _streak;
    setState(() {
      _circles.removeAt(idx);
      _misses++;
      _streak = 0;
      _missStreak++;
    });
    AppHaptics.medium();
    // Losing a life right after a 3+ streak, or misses back-to-back:
    // a word of encouragement (unless this miss already ends the game).
    if (_misses < _maxMisses && (lostStreak >= 3 || _missStreak == 2)) {
      widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
    }
    // End outside setState: _endGame cancels timers and schedules the
    // callback, which must not happen mid-rebuild.
    if (_misses >= _maxMisses) _endGame(false);
  }

  void _onCircleTap(String id) {
    if (_ended) return;
    final idx = _circles.indexWhere((c) => c.id == id && !c.hit);
    if (idx == -1) return;
    _streak++;
    _missStreak = 0;
    AppHaptics.light();
    setState(() {
      _circles[idx].hit = true;
      _hits++;
    });
    // Milestones: streak of 3+, or one hit from the target.
    if (_hits < _targetHits && (_streak >= 3 || _hits == _targetHits - 1)) {
      widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
    }
    if (_hits >= _targetHits) _endGame(true);
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted || _ended) return;
      setState(() => _circles.removeWhere((c) => c.id == id));
    });
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  Color get _timerColor => _timeLeft <= (_totalTime * 0.25).ceil()
      ? AppColors.danger
      : AppColors.textSecondary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final waifu = widget.waifu;
    final color = waifu.primaryColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          // ── Stats ─────────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Chip(label: '⚡ $_hits / $_targetHits', color: color),
              _Chip(
                label: '💔 $_misses / $_maxMisses',
                color: _misses >= _maxMisses - 1
                    ? AppColors.danger
                    : AppColors.textSecondary,
              ),
              _Chip(label: '⏱ $_timeLeft s', color: _timerColor),
              _Chip(
                label: '🔥 $_streak',
                color: _streak >= 2 ? AppColors.gold : AppColors.textSecondary,
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 8),

          // ── Game area ─────────────────────────────────────────────────────
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Center(
                      child: Text(
                        '⚡',
                        style: TextStyle(
                          color: color.withValues(alpha: 0.04),
                          fontSize: 180,
                        ),
                      ),
                    ),
                    // Each circle grows/colours itself on its own controller;
                    // the parent rebuilds only on spawn/hit/expire.
                    ..._circles.map(
                      (c) => _TapCircleView(
                        key: ValueKey(c.id),
                        circle: c,
                        maxWidth: constraints.maxWidth,
                        maxHeight: constraints.maxHeight,
                        color: color,
                        onTap: () => _onCircleTap(c.id),
                        onExpired: () => _onCircleExpired(c.id),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          Text(
            l10n.mg1_tapRushHint(_maxMisses),
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textLight,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// One expanding circle. Owns its [AnimationController] so growth runs at
/// vsync without rebuilding the whole screen every 50 ms.
class _TapCircleView extends StatefulWidget {
  final _Circle circle;
  final double maxWidth;
  final double maxHeight;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback onExpired;

  const _TapCircleView({
    super.key,
    required this.circle,
    required this.maxWidth,
    required this.maxHeight,
    required this.color,
    required this.onTap,
    required this.onExpired,
  });

  @override
  State<_TapCircleView> createState() => _TapCircleViewState();
}

class _TapCircleViewState extends State<_TapCircleView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.circle.lifetime)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && !widget.circle.hit) {
          widget.onExpired();
        }
      });
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(_TapCircleView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.circle.hit && !_ctrl.isCompleted) _ctrl.stop();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final circle = widget.circle;
    // Fixed 72×72 anchor; the visible circle grows 48→72 px inside it, so
    // the 48 px floor keeps every tap target ≥44 px.
    return Positioned(
      left: circle.x * widget.maxWidth - 36,
      top: circle.y * widget.maxHeight - 36,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: circle.hit ? 0.3 : 1.0,
          duration: const Duration(milliseconds: 150),
          child: SizedBox(
            width: 72,
            height: 72,
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) {
                final t = _ctrl.value.clamp(0.0, 1.0);
                final size = 48.0 + 24.0 * t;
                return Center(
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.lerp(
                        widget.color.withValues(alpha: 0.6),
                        Colors.redAccent.withValues(alpha: 0.5),
                        t,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

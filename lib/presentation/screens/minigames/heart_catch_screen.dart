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

/// Hana's mini-game: tap the falling hearts before they disappear.
/// Catch the target number of hearts before time runs out. Target, time,
/// spawn rate and fall speed scale with [Difficulty]: easy is a gentle
/// 12 hearts / 35 s with a slow fall, normal is the former easy, hard is
/// the former normal. Each heart falls on its own animation controller so
/// the 50 ms full-screen rebuild is gone.
class HeartCatchGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const HeartCatchGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<HeartCatchGame> createState() => _HeartCatchGameState();
}

class _FallingHeart {
  final String id;
  final String emoji;
  final double x; // 0.0 – 1.0 of screen width (centre)
  final Duration fallDuration; // time to fall past the bottom edge
  bool caught = false;

  _FallingHeart({
    required this.id,
    required this.emoji,
    required this.x,
    required this.fallDuration,
  });
}

class _HeartCatchGameState extends State<HeartCatchGame> {
  static const _emojis = ['❤️', '🧡', '💛', '💚', '💙', '💜', '🤍', '💖'];
  final _rnd = Random();

  // easy = 12 hearts / 35 s, slow spawn and fall; normal = former easy;
  // hard = former normal.
  int get _totalTime => switch (widget.difficulty) {
    Difficulty.easy => 35,
    Difficulty.normal => 32,
    Difficulty.hard => 30,
  };
  int get _targetCaught => switch (widget.difficulty) {
    Difficulty.easy => 12,
    Difficulty.normal => 14,
    Difficulty.hard => 16,
  };
  int get _spawnMs => switch (widget.difficulty) {
    Difficulty.easy => 900,
    Difficulty.normal => 800,
    Difficulty.hard => 750,
  };
  double get _speedFactor => switch (widget.difficulty) {
    Difficulty.easy => 0.85,
    Difficulty.normal => 0.95,
    Difficulty.hard => 1.1,
  };

  final List<_FallingHeart> _hearts = [];
  int _caught = 0;
  int _streak = 0;
  int _missStreak = 0; // hearts lost in a row without a catch between
  late int _timeLeft;
  Timer? _gameTimer;
  Timer? _spawnTimer;
  bool _ended = false;
  int _nextId = 0;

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
      if (_timeLeft <= 0) _endGame(_caught >= _targetCaught);
    });

    _spawnTimer = Timer.periodic(Duration(milliseconds: _spawnMs), (_) {
      if (_ended || !mounted) return;
      // Escalation: hearts spawned later in the run fall up to 30% faster.
      // Speed is a fraction per 50 ms tick; convert it to a fall duration
      // so each heart animates on its own controller (see _FallingHeartView).
      final progress = _targetCaught == 0 ? 0.0 : _caught / _targetCaught;
      final speedPerTick =
          (0.012 + _rnd.nextDouble() * 0.008) *
          _speedFactor *
          (1 + progress.clamp(0.0, 1.0) * 0.3);
      final fallMs = (1.1 / speedPerTick * 50).round();
      setState(() {
        _hearts.add(
          _FallingHeart(
            id: '${_nextId++}',
            emoji: _emojis[_rnd.nextInt(_emojis.length)],
            x: _rnd.nextDouble() * 0.86 + 0.07,
            fallDuration: Duration(milliseconds: fallMs),
          ),
        );
      });
    });
  }

  // Called by a heart's own controller when it falls past the bottom.
  void _onHeartMissed(String id) {
    if (_ended || !mounted) return;
    final idx = _hearts.indexWhere((h) => h.id == id && !h.caught);
    if (idx == -1) return;
    final lostStreak = _streak;
    setState(() {
      _hearts.removeAt(idx);
      _streak = 0;
      _missStreak++;
    });
    // Losing a streak of 3+, or dropping hearts back-to-back: encouragement.
    if (lostStreak >= 3 || _missStreak == 2) {
      widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
    }
  }

  void _onHeartTap(String id) {
    if (_ended) return;
    final idx = _hearts.indexWhere((h) => h.id == id && !h.caught);
    if (idx == -1) return;
    _streak++;
    _missStreak = 0;
    AppHaptics.light();
    setState(() {
      _hearts[idx].caught = true;
      _caught++;
    });
    // Milestones: streak of 3+, or one heart from the target.
    if (_caught < _targetCaught &&
        (_streak >= 3 || _caught == _targetCaught - 1)) {
      widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
    }
    if (_caught >= _targetCaught) _endGame(true);
    // Remove caught heart after a brief delay
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted || _ended) return;
      setState(() => _hearts.removeWhere((h) => h.id == id));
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

  Color get _timerColor {
    if (_timeLeft > _totalTime * 0.5) return AppColors.success;
    if (_timeLeft > _totalTime * 0.25) return AppColors.gold;
    return AppColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final waifu = widget.waifu;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          // ── Stats ─────────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Chip(
                label: '❤️ $_caught / $_targetCaught',
                color: waifu.primaryColor,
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
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  child: Stack(
                    children: [
                      // Background hint
                      Center(
                        child: Text(
                          '♥',
                          style: TextStyle(
                            color: waifu.primaryColor.withValues(alpha: 0.04),
                            fontSize: 200,
                          ),
                        ),
                      ),
                      // Falling hearts: each one animates itself on its own
                      // controller; parent rebuilds only on spawn/catch/miss.
                      ..._hearts.map(
                        (h) => _FallingHeartView(
                          key: ValueKey(h.id),
                          heart: h,
                          maxWidth: constraints.maxWidth,
                          maxHeight: constraints.maxHeight,
                          onTap: () => _onHeartTap(h.id),
                          onMissed: () => _onHeartMissed(h.id),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          Text(
            l10n.mg1_heartCatchHint(_targetCaught, _totalTime),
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

/// One falling heart. Owns its [AnimationController] so the fall runs at
/// vsync without rebuilding the whole screen every 50 ms.
class _FallingHeartView extends StatefulWidget {
  final _FallingHeart heart;
  final double maxWidth;
  final double maxHeight;
  final VoidCallback onTap;
  final VoidCallback onMissed;

  const _FallingHeartView({
    super.key,
    required this.heart,
    required this.maxWidth,
    required this.maxHeight,
    required this.onTap,
    required this.onMissed,
  });

  @override
  State<_FallingHeartView> createState() => _FallingHeartViewState();
}

class _FallingHeartViewState extends State<_FallingHeartView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl =
        AnimationController(vsync: this, duration: widget.heart.fallDuration)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && !widget.heart.caught) {
              widget.onMissed();
            }
          });
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(_FallingHeartView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.heart.caught && !_ctrl.isCompleted) _ctrl.stop();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final heart = widget.heart;
    return AnimatedBuilder(
      animation: _ctrl,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: heart.caught ? 0.2 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Text(heart.emoji, style: const TextStyle(fontSize: 32)),
            ),
          ),
        ),
      ),
      builder: (context, child) {
        // 48×48 touch target (≥44 px), centred on (x, y).
        final y = _ctrl.value * 1.1;
        return Positioned(
          left: heart.x * widget.maxWidth - 24,
          top: y * widget.maxHeight - 24,
          child: child!,
        );
      },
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

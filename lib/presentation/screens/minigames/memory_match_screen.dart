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

/// Sakura's mini-game: flip cards and match every emoji pair before time
/// runs out. Pair count and time scale with [Difficulty]: easy is a gentle
/// 6 pairs / 100 s, normal is the original 8 pairs / 95 s, hard tightens
/// the clock to 82 s.
class MemoryMatchGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const MemoryMatchGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<MemoryMatchGame> createState() => _MemoryMatchGameState();
}

class _MemoryMatchGameState extends State<MemoryMatchGame> {
  static const _emojis = [
    '🌸',
    '💮',
    '🌺',
    '🌷',
    '🌹',
    '🌼',
    '🌻',
    '💐',
    '🍓',
    '🦋',
  ];

  // easy = 6 pairs / 100 s (gentle intro); normal = former easy
  // (8 pairs / 95 s); hard = former normal clock (8 pairs / 82 s).
  int get _pairs => switch (widget.difficulty) {
    Difficulty.easy => 6,
    Difficulty.normal => 8,
    Difficulty.hard => 8,
  };
  int get _totalTime => switch (widget.difficulty) {
    Difficulty.easy => 100,
    Difficulty.normal => 95,
    Difficulty.hard => 82,
  };
  static const _cols = 4;

  late final List<String> _cards;
  late final List<bool> _flipped;
  late final List<bool> _matched;
  final List<int> _selected = [];
  bool _locked = false;
  late int _timeLeft;
  int _moves = 0;
  int _streak = 0;
  int _missStreak = 0;
  Timer? _timer;
  Timer? _peekTimer;
  bool _ended = false;
  bool _peeking = false;

  @override
  void initState() {
    super.initState();
    _timeLeft = _totalTime;
    // Shuffle the pool first so easy (6 pairs) draws a varied subset.
    final chosen = ([..._emojis]..shuffle(Random())).take(_pairs).toList();
    final doubled = [...chosen, ...chosen]..shuffle(Random());
    _cards = doubled;
    _flipped = List.filled(_pairs * 2, false);
    _matched = List.filled(_pairs * 2, false);
    if (widget.difficulty == Difficulty.hard) {
      // Express memory (hard only): two random cards are shown face-up for
      // 900 ms, then flipped back. The clock starts after the peek so the
      // preview never eats into the 82 s limit.
      final peek = ([
        ...List.generate(_pairs * 2, (i) => i),
      ]..shuffle(Random())).take(2).toList();
      for (final i in peek) {
        _flipped[i] = true;
      }
      _locked = true;
      _peeking = true;
      _peekTimer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted || _ended) return;
        setState(() {
          for (final i in peek) {
            _flipped[i] = false;
          }
          _locked = false;
          _peeking = false;
        });
        _startTimer();
      });
    } else {
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _peekTimer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _ended) return;
      setState(() => _timeLeft = max(0, _timeLeft - 1));
      if (_timeLeft <= 0) _endGame(false);
    });
  }

  void _onCardTap(int index) {
    if (_locked || _flipped[index] || _matched[index] || _ended) return;

    setState(() {
      _flipped[index] = true;
      _selected.add(index);
    });

    if (_selected.length == 2) {
      _locked = true;
      _moves++;
      final a = _selected[0];
      final b = _selected[1];
      if (_cards[a] == _cards[b]) {
        // Consecutive matches build a streak; from the 2nd in a row each
        // pair awards +2 s, so a hot run visibly buys time back.
        _streak++;
        _missStreak = 0;
        if (_streak >= 2) _timeLeft += 2;
        AppHaptics.light();
        setState(() {
          _matched[a] = true;
          _matched[b] = true;
          _selected.clear();
          _locked = false;
        });
        final allMatched = _matched.every((m) => m);
        // Milestones for the waifu: hot streak (≥3) or one pair from winning.
        if (!allMatched &&
            (_streak >= 3 ||
                _matched.where((m) => m).length ~/ 2 == _pairs - 1)) {
          widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
        }
        if (allMatched) _endGame(true);
      } else {
        _streak = 0;
        _missStreak++;
        AppHaptics.medium();
        // Two misses in a row: a little encouragement from the waifu.
        if (_missStreak == 2) {
          widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
        }
        Future.delayed(const Duration(milliseconds: 650), () {
          if (!mounted || _ended) return;
          setState(() {
            _flipped[a] = false;
            _flipped[b] = false;
            _selected.clear();
            _locked = false;
          });
        });
      }
    }
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    _timer?.cancel();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  Color get _timerColor {
    if (_timeLeft > _totalTime / 3) return AppColors.success;
    if (_timeLeft > _totalTime * 0.12) return AppColors.gold;
    return AppColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;
    final matchedPairs = _matched.where((m) => m).length ~/ 2;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          // ── Stats bar ─────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StatChip(
                icon: Icons.timer,
                value: '$_timeLeft s',
                color: _timerColor,
              ),
              _StatChip(
                icon: Icons.favorite,
                value: '$matchedPairs / $_pairs',
                color: color,
              ),
              _StatChip(
                icon: Icons.touch_app,
                value: l10n.movesCount(_moves),
                color: AppColors.textSecondary,
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 12),

          // ── Grid ─────────────────────────────────────────────────────────
          Expanded(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _cols,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _pairs * 2,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => _onCardTap(i),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _matched[i]
                      ? _CardFace(
                          key: ValueKey('matched_$i'),
                          emoji: _cards[i],
                          color: color.withValues(alpha: 0.3),
                          matched: true,
                        )
                      : _flipped[i]
                      ? _CardFace(
                          key: ValueKey('flipped_$i'),
                          emoji: _cards[i],
                          color: color.withValues(alpha: 0.15),
                          matched: false,
                        )
                      : _CardBack(
                          key: ValueKey('back_$i'),
                          color: color,
                          highlight: _selected.contains(i),
                        ),
                ),
              ),
            ),
          ),

          // ── Hint ─────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _peeking
                  ? l10n.mg1_memoryPeekHint
                  : _streak >= 2
                  ? l10n.mg1_memoryStreakHint(_streak)
                  : l10n.mg1_memoryHint(_pairs),
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textLight,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  final String emoji;
  final Color color;
  final bool matched;

  const _CardFace({
    super.key,
    required this.emoji,
    required this.color,
    required this.matched,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppColors.radiusSm),
      ),
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 26))),
    );
  }
}

class _CardBack extends StatelessWidget {
  final Color color;
  final bool highlight;

  const _CardBack({super.key, required this.color, required this.highlight});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: highlight
            ? color.withValues(alpha: 0.3)
            : AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppColors.radiusSm),
      ),
      child: const Center(child: Text('❓', style: TextStyle(fontSize: 22))),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

/// Sakura's mini-game: flip 4×4 cards and match all 8 emoji pairs before time
/// runs out (90 seconds).
class MemoryMatchGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const MemoryMatchGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<MemoryMatchGame> createState() => _MemoryMatchGameState();
}

class _MemoryMatchGameState extends State<MemoryMatchGame> {
  static const _emojis = ['🌸', '💮', '🌺', '🌷', '🌹', '🌼', '🌻', '💐'];
  static const _totalTime = 90;

  late final List<String> _cards;
  late final List<bool> _flipped;
  late final List<bool> _matched;
  final List<int> _selected = [];
  bool _locked = false;
  int _timeLeft = _totalTime;
  int _moves = 0;
  Timer? _timer;
  bool _ended = false;

  @override
  void initState() {
    super.initState();
    final doubled = [..._emojis, ..._emojis]..shuffle(Random());
    _cards = doubled;
    _flipped = List.filled(16, false);
    _matched = List.filled(16, false);
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _timeLeft--);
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
        setState(() {
          _matched[a] = true;
          _matched[b] = true;
          _selected.clear();
          _locked = false;
        });
        if (_matched.every((m) => m)) _endGame(true);
      } else {
        Future.delayed(const Duration(milliseconds: 900), () {
          if (!mounted) return;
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
    if (_timeLeft > 30) return Colors.greenAccent;
    if (_timeLeft > 10) return Colors.orange;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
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
                value: '$matchedPairs / 8',
                color: color,
              ),
              _StatChip(
                icon: Icons.touch_app,
                value: '$_moves moves',
                color: Colors.white70,
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 12),

          // ── Grid ─────────────────────────────────────────────────────────
          Expanded(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: 16,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => _onCardTap(i),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _matched[i]
                      ? _CardFace(
                          key: ValueKey('matched_$i'),
                          emoji: _cards[i],
                          color: color.withValues(alpha: 0.3),
                          border: color,
                          matched: true,
                        )
                      : _flipped[i]
                      ? _CardFace(
                          key: ValueKey('flipped_$i'),
                          emoji: _cards[i],
                          color: color.withValues(alpha: 0.15),
                          border: color,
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
              'Tap cards to flip them — match all 8 pairs!',
              style: GoogleFonts.nunito(color: Colors.white38, fontSize: 12),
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
  final Color border;
  final bool matched;

  const _CardFace({
    super.key,
    required this.emoji,
    required this.color,
    required this.border,
    required this.matched,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: border.withValues(alpha: matched ? 0.9 : 0.5),
        ),
        boxShadow: matched
            ? [BoxShadow(color: border.withValues(alpha: 0.4), blurRadius: 8)]
            : null,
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
            : Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: highlight ? color : Colors.white24),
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
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            value,
            style: GoogleFonts.nunito(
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

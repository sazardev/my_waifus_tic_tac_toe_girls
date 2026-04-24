import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

/// Yuki's mini-game: watch the colour sequence, then repeat it exactly.
/// Sequence starts at length 3 and grows to 8 — get all 8 right to win.
class SimonSaysGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const SimonSaysGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<SimonSaysGame> createState() => _SimonSaysGameState();
}

class _SimonSaysGameState extends State<SimonSaysGame> {
  static const _winLength = 8;

  static const _colors = [
    Color(0xFF7EC8E3), // ice blue  (Yuki)
    Color(0xFFFF8FAB), // pink
    Color(0xFFFFD700), // gold
    Color(0xFF66C7A5), // mint
  ];

  late List<int> _sequence;
  List<int> _playerInput = [];
  bool _showingSequence = false;
  int _highlightIndex = -1;
  bool _waiting = false;
  bool _failed = false;
  bool _ended = false;
  int _level = 0; // rounds won so far

  @override
  void initState() {
    super.initState();
    _sequence = [Random().nextInt(4)];
    Future.delayed(const Duration(milliseconds: 600), _playSequence);
  }

  Future<void> _playSequence() async {
    if (!mounted) return;
    setState(() {
      _showingSequence = true;
      _playerInput = [];
      _highlightIndex = -1;
    });

    await Future.delayed(const Duration(milliseconds: 400));

    for (int i = 0; i < _sequence.length; i++) {
      if (!mounted) return;
      setState(() => _highlightIndex = _sequence[i]);
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      setState(() => _highlightIndex = -1);
      await Future.delayed(const Duration(milliseconds: 200));
    }

    if (!mounted) return;
    setState(() {
      _showingSequence = false;
      _waiting = true;
    });
  }

  void _onButtonTap(int colorIndex) {
    if (_showingSequence || !_waiting || _ended) return;

    setState(() => _playerInput.add(colorIndex));

    final pos = _playerInput.length - 1;
    if (_playerInput[pos] != _sequence[pos]) {
      // Wrong!
      setState(() {
        _failed = true;
        _waiting = false;
      });
      Future.delayed(const Duration(milliseconds: 800), () => _endGame(false));
      return;
    }

    // Correct so far
    if (_playerInput.length == _sequence.length) {
      // Completed this round
      _level++;
      if (_level >= _winLength) {
        _endGame(true);
        return;
      }
      // Extend sequence by one random colour
      final next = [..._sequence, Random().nextInt(4)];
      setState(() {
        _sequence = next;
        _waiting = false;
      });
      Future.delayed(const Duration(milliseconds: 700), _playSequence);
    }
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final waifu = widget.waifu;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        children: [
          // ── Progress bar ──────────────────────────────────────────────────
          Row(
            children: List.generate(_winLength, (i) {
              final done = i < _level;
              return Expanded(
                child: Container(
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: done
                        ? waifu.primaryColor
                        : Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 16),

          // ── Status text ───────────────────────────────────────────────────
          Text(
            _failed
                ? 'Wrong! 💔'
                : _showingSequence
                ? 'Watch carefully…'
                : _waiting
                ? 'Now your turn!'
                : 'Get ready…',
            style: GoogleFonts.pacifico(
              color: _failed ? Colors.redAccent : waifu.primaryColor,
              fontSize: 22,
            ),
          ).animate().fadeIn(duration: 250.ms),

          const SizedBox(height: 8),

          Text(
            'Round ${_level + 1} of $_winLength  •  sequence length: ${_sequence.length}',
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),

          const SizedBox(height: 32),

          // ── 4 colour buttons (2×2) ────────────────────────────────────────
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              physics: const NeverScrollableScrollPhysics(),
              children: List.generate(4, (i) {
                final isLit = _highlightIndex == i;
                return GestureDetector(
                  onTap: () => _onButtonTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      color: isLit
                          ? _colors[i]
                          : _colors[i].withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: _colors[i].withValues(alpha: isLit ? 1 : 0.4),
                        width: isLit ? 3 : 1.5,
                      ),
                      boxShadow: isLit
                          ? [
                              BoxShadow(
                                color: _colors[i].withValues(alpha: 0.8),
                                blurRadius: 24,
                              ),
                            ]
                          : null,
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'Watch the sequence, then repeat it in the same order.',
            style: GoogleFonts.nunito(color: Colors.white38, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

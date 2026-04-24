import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Waifu Puzzle 🖼️
/// 2×3 grid (6 tiles). Each tile has a colorful emoji. Shuffled by 4 swaps.
/// Tap a tile to select, tap another to swap. Win when back in solved order.
class WaifuPuzzleGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const WaifuPuzzleGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<WaifuPuzzleGame> createState() => _WaifuPuzzleGameState();
}

class _WaifuPuzzleGameState extends State<WaifuPuzzleGame> {
  static const _solved = ['🌸', '⭐', '🎀', '🐱', '💫', '🌈'];
  static const _cols = 2;

  late List<String> _tiles;
  int? _selected;
  bool _ended = false;
  int _moves = 0;
  final Set<int> _justSwapped = {}; // indices with pending bounce anim

  @override
  void initState() {
    super.initState();
    _tiles = List.from(_solved);
    _shuffle();
  }

  void _shuffle() {
    final rnd = Random();
    for (int i = 0; i < 6; i++) {
      final a = rnd.nextInt(_solved.length);
      int b = rnd.nextInt(_solved.length);
      while (b == a) b = rnd.nextInt(_solved.length);
      final tmp = _tiles[a];
      _tiles[a] = _tiles[b];
      _tiles[b] = tmp;
    }
    // Ensure not already solved
    if (_tiles.join() == _solved.join()) _shuffle();
  }

  void _onTap(int idx) {
    if (_ended) return;

    if (_selected == null) {
      setState(() => _selected = idx);
      return;
    }

    if (_selected == idx) {
      setState(() => _selected = null);
      return;
    }

    // Swap
    final prev = _selected!;
    setState(() {
      final tmp = _tiles[prev];
      _tiles[prev] = _tiles[idx];
      _tiles[idx] = tmp;
      _selected = null;
      _moves++;
      _justSwapped
        ..clear()
        ..addAll([prev, idx]);
    });
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => _justSwapped.clear());
    });

    if (_tiles.join() == _solved.join()) {
      _ended = true;
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) widget.onGameEnd(true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.waifu.primaryColor;
    final correct = _tiles
        .asMap()
        .entries
        .where((e) => e.value == _solved[e.key])
        .length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _PChip(label: '✅ $correct/6', color: color),
              _PChip(label: '🔄 $_moves moves', color: Colors.white70),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 8),
          // Solved preview
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Target: ',
                style: GoogleFonts.nunito(color: Colors.white38, fontSize: 12),
              ),
              ..._solved.map(
                (e) => Text(e, style: const TextStyle(fontSize: 18)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _selected != null
                ? 'Now tap another tile to swap!'
                : 'Tap a tile to select it',
            style: GoogleFonts.nunito(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: SizedBox(
                width: 280,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _cols,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: _solved.length,
                  itemBuilder: (ctx, idx) {
                    final isSelected = _selected == idx;
                    final isCorrect = _tiles[idx] == _solved[idx];

                    final tile = AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color.withValues(alpha: 0.35)
                            : isCorrect
                            ? Colors.greenAccent.withValues(alpha: 0.15)
                            : color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected
                              ? Colors.white
                              : isCorrect
                              ? Colors.greenAccent
                              : color.withValues(alpha: 0.4),
                          width: isSelected ? 3 : 2,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.6),
                                  blurRadius: 12,
                                ),
                              ]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          _tiles[idx],
                          style: const TextStyle(fontSize: 44),
                        ),
                      ),
                    );
                    return GestureDetector(
                      onTap: () => _onTap(idx),
                      child: _justSwapped.contains(idx)
                          ? tile.animate().scaleXY(
                              begin: 0.82,
                              end: 1.0,
                              duration: 130.ms,
                              curve: Curves.easeOut,
                            )
                          : tile,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PChip extends StatelessWidget {
  final String label;
  final Color color;
  const _PChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.nunito(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

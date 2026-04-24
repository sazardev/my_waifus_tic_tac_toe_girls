import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Spot the Diff 🔍
/// Two 4×3 emoji grids side-by-side. Find and tap the 3 different cells on the right.
class SpotDiffGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const SpotDiffGame({super.key, required this.waifu, required this.onGameEnd});

  @override
  State<SpotDiffGame> createState() => _SpotDiffGameState();
}

class _SpotDiffGameState extends State<SpotDiffGame> {
  static const _pool = [
    '🌸',
    '🌺',
    '🌻',
    '🌼',
    '🌷',
    '🍓',
    '🍒',
    '🍑',
    '🍬',
    '🧁',
    '🍰',
    '⭐',
    '🌙',
    '💎',
    '🎀',
    '🎵',
    '🐱',
    '🐰',
    '🦋',
    '🌈',
    '🍭',
    '🎈',
    '💫',
    '🌟',
  ];
  static const _cols = 4;
  static const _rows = 3;
  static const _totalDiffs = 3;

  late List<String> _left;
  late List<String> _right;
  late Set<int> _diffIndices;
  final Set<int> _found = {};
  final Set<int> _wrongFlash = {};
  bool _ended = false;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  void _generate() {
    final rnd = Random();
    final pool = List<String>.from(_pool)..shuffle(rnd);
    _left = pool.take(_cols * _rows).toList();
    _right = List<String>.from(_left);

    // Pick 3 unique indices to swap with different emojis
    final allIdx = List.generate(_cols * _rows, (i) => i)..shuffle(rnd);
    _diffIndices = allIdx.take(_totalDiffs).toSet();

    final extras = pool.skip(_cols * _rows).toList();
    int ei = 0;
    for (final idx in _diffIndices) {
      // Replace with something different
      String replacement;
      do {
        replacement = extras[ei++ % extras.length];
      } while (replacement == _left[idx]);
      _right[idx] = replacement;
    }
  }

  void _onRightTap(int idx) {
    if (_ended || _found.contains(idx)) return;
    if (_diffIndices.contains(idx)) {
      setState(() => _found.add(idx));
      if (_found.length >= _totalDiffs) _end(true);
    } else {
      setState(() => _wrongFlash.add(idx));
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _wrongFlash.remove(idx));
      });
    }
  }

  void _end(bool won) {
    if (_ended) return;
    _ended = true;
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.waifu.primaryColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '🔍  ${_found.length} / $_totalDiffs  found',
                style: GoogleFonts.nunito(color: Colors.white70, fontSize: 14),
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Original',
                style: GoogleFonts.nunito(color: Colors.white38, fontSize: 12),
              ),
              const Spacer(),
              Text(
                'Find the differences →',
                style: GoogleFonts.nunito(color: color, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Row(
              children: [
                Expanded(child: _buildGrid(_left, false, color)),
                const SizedBox(width: 10),
                Expanded(child: _buildGrid(_right, true, color)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the cells on the right that look different!',
            style: GoogleFonts.nunito(color: Colors.white38, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(List<String> grid, bool interactive, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 1),
      ),
      padding: const EdgeInsets.all(4),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _cols,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        itemCount: grid.length,
        itemBuilder: (ctx, i) {
          final isFound = interactive && _found.contains(i);
          final isWrong = interactive && _wrongFlash.contains(i);

          return GestureDetector(
            onTap: interactive ? () => _onRightTap(i) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: isFound
                    ? color.withValues(alpha: 0.35)
                    : isWrong
                    ? Colors.redAccent.withValues(alpha: 0.3)
                    : Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isFound ? color : Colors.white12,
                  width: isFound ? 2 : 1,
                ),
              ),
              child: Center(
                child: Text(grid[i], style: const TextStyle(fontSize: 22)),
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Puzzle Slide 🧩
/// Classic 3×3 sliding-tile puzzle. Tap tiles adjacent to the blank to slide.
/// Win when order is [1,2,3,4,5,6,7,8,blank].
class PuzzleSlideGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const PuzzleSlideGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<PuzzleSlideGame> createState() => _PuzzleSlideGameState();
}

class _PuzzleSlideGameState extends State<PuzzleSlideGame> {
  static const _solved = [1, 2, 3, 4, 5, 6, 7, 8, 0];
  // Easy: shuffle only 10 moves from solved
  static const _shuffleMoves = 10;

  late List<int> _board;
  bool _ended = false;
  int? _invalidFlash; // tile index that is invalid (not adjacent)

  @override
  void initState() {
    super.initState();
    _board = List.from(_solved);
    _shuffle();
  }

  void _shuffle() {
    final rnd = Random();
    for (int i = 0; i < _shuffleMoves; i++) {
      final blank = _board.indexOf(0);
      final neighbors = _getNeighbors(blank);
      final swap = neighbors[rnd.nextInt(neighbors.length)];
      _board[blank] = _board[swap];
      _board[swap] = 0;
    }
    // Ensure it's not already solved
    if (_board.join() == _solved.join()) _shuffle();
  }

  List<int> _getNeighbors(int idx) {
    final r = idx ~/ 3, c = idx % 3;
    final n = <int>[];
    if (r > 0) n.add((r - 1) * 3 + c);
    if (r < 2) n.add((r + 1) * 3 + c);
    if (c > 0) n.add(r * 3 + (c - 1));
    if (c < 2) n.add(r * 3 + (c + 1));
    return n;
  }

  void _onTap(int idx) {
    if (_ended) return;
    final blank = _board.indexOf(0);
    if (!_getNeighbors(blank).contains(idx)) {
      // Flash red on invalid tap
      setState(() => _invalidFlash = idx);
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) setState(() => _invalidFlash = null);
      });
      return;
    }
    setState(() {
      _board[blank] = _board[idx];
      _board[idx] = 0;
      _invalidFlash = null;
    });
    if (_board.join() == _solved.join()) _end(true);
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
    final isSolved = _board.join() == _solved.join();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Text(
            isSolved ? '🧩 Solved!' : 'Slide tiles to order them 1 → 8',
            style: GoogleFonts.nunito(color: Colors.white70, fontSize: 14),
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 16),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: color.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 6,
                          mainAxisSpacing: 6,
                        ),
                    itemCount: 9,
                    itemBuilder: (ctx, i) {
                      final val = _board[i];
                      if (val == 0) {
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.03),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        );
                      }
                      final isInvalid = _invalidFlash == i;
                      return GestureDetector(
                        onTap: () => _onTap(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          decoration: BoxDecoration(
                            color: isInvalid
                                ? Colors.redAccent.withValues(alpha: 0.35)
                                : color.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isInvalid
                                  ? Colors.redAccent
                                  : color.withValues(alpha: 0.6),
                              width: isInvalid ? 2.5 : 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isInvalid
                                    ? Colors.redAccent.withValues(alpha: 0.4)
                                    : color.withValues(alpha: 0.2),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              '$val',
                              style: GoogleFonts.pacifico(
                                color: Colors.white,
                                fontSize: 28,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap tiles next to the gap to slide them',
            style: GoogleFonts.nunito(color: Colors.white38, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

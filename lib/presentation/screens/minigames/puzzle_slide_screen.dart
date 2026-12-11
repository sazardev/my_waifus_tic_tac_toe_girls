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

/// Puzzle Slide 🧩
/// Classic 3×3 sliding-tile puzzle. Tap tiles adjacent to the blank to slide.
/// Win when order is [1,2,3,4,5,6,7,8,blank] within [_maxMoves] moves.
/// The board is scrambled with valid moves from the solved state, so it is
/// always solvable (reversing the scramble solves it).
class PuzzleSlideGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const PuzzleSlideGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<PuzzleSlideGame> createState() => _PuzzleSlideGameState();
}

class _PuzzleSlideGameState extends State<PuzzleSlideGame> {
  static const _solved = [1, 2, 3, 4, 5, 6, 7, 8, 0];

  // Difficulty scaling (ronda 2): easy amable (6 movimientos de scramble,
  // límite de 80); normal = easy anterior; hard = normal anterior.
  // Shuffle length counts valid moves with no immediate undo, so the
  // solution is never longer than this many moves.
  int get _shuffleMoves => switch (widget.difficulty) {
    Difficulty.easy => 6,
    Difficulty.normal => 8,
    Difficulty.hard => 14,
  };
  int get _maxMoves => switch (widget.difficulty) {
    Difficulty.easy => 80,
    Difficulty.normal => 50,
    Difficulty.hard => 60,
  };

  final _rnd = Random();
  late List<int> _board;
  bool _ended = false;
  int _moves = 0;
  int? _invalidFlash; // tile index that is invalid (not adjacent)
  // Pila de posiciones del hueco antes de cada movimiento válido (Undo).
  final List<int> _blankHistory = [];
  // Taps inválidos seguidos sin un movimiento válido (reacción de apuro).
  int _invalidStreak = 0;

  Timer? _flashTimer;
  Timer? _endTimer;

  @override
  void initState() {
    super.initState();
    _shuffle();
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    _endTimer?.cancel();
    super.dispose();
  }

  bool _isSolved(List<int> board) {
    for (var i = 0; i < _solved.length; i++) {
      if (board[i] != _solved[i]) return false;
    }
    return true;
  }

  /// Scramble by valid slides from the solved board (never a random shuffle,
  /// which would leave half of all 8-puzzle boards unsolvable). The previous
  /// blank position is excluded so scramble moves are not immediately undone.
  void _shuffle() {
    do {
      _board = List.from(_solved);
      var prevBlank = -1;
      for (int i = 0; i < _shuffleMoves; i++) {
        final blank = _board.indexOf(0);
        final neighbors = _getNeighbors(blank);
        final candidates = neighbors.where((n) => n != prevBlank).toList();
        final pool = candidates.isEmpty ? neighbors : candidates;
        final swap = pool[_rnd.nextInt(pool.length)];
        _board[blank] = _board[swap];
        _board[swap] = 0;
        prevBlank = blank;
      }
    } while (_isSolved(_board));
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

  /// ¿Queda a un solo deslizamiento de la solución? (para avisar «a 1 de
  /// ganar» sin tocar el tablero: se prueba cada vecina en una copia).
  bool _isOneMoveFromSolved() {
    final blank = _board.indexOf(0);
    for (final neighbor in _getNeighbors(blank)) {
      final copy = List<int>.from(_board);
      copy[blank] = copy[neighbor];
      copy[neighbor] = 0;
      if (_isSolved(copy)) return true;
    }
    return false;
  }

  void _onTap(int idx) {
    if (_ended) return;
    final blank = _board.indexOf(0);
    if (!_getNeighbors(blank).contains(idx)) {
      // Flash red on invalid tap
      AppHaptics.medium();
      _invalidStreak++;
      setState(() => _invalidFlash = idx);
      _flashTimer?.cancel();
      _flashTimer = Timer(const Duration(milliseconds: 350), () {
        if (mounted) setState(() => _invalidFlash = null);
      });
      if (_invalidStreak == 3) {
        widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
      }
      return;
    }
    _flashTimer?.cancel();
    // Guarda el hueco antes de mover: Undo deshace intercambiando de vuelta.
    _blankHistory.add(blank);
    _invalidStreak = 0;
    setState(() {
      _board[blank] = _board[idx];
      _board[idx] = 0;
      _invalidFlash = null;
      _moves++;
    });
    if (_isSolved(_board)) {
      AppHaptics.light();
      _end(true);
    } else if (_moves >= _maxMoves) {
      _end(false);
    } else if (_isOneMoveFromSolved()) {
      widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
    }
  }

  /// Deshace el último movimiento válido: la pieza que salió del hueco
  /// vuelve a él y el contador baja en 1 (Undo en cadena funciona: cada
  /// pulsación deshace el movimiento anterior que quede en la pila).
  void _onUndo() {
    if (_ended || _blankHistory.isEmpty) return;
    final previousBlank = _blankHistory.last;
    final blank = _board.indexOf(0);
    if (!_getNeighbors(blank).contains(previousBlank)) {
      // Inalcanzable por construcción de la pila; se descarta por seguridad.
      _blankHistory.removeLast();
      return;
    }
    _blankHistory.removeLast();
    _flashTimer?.cancel();
    AppHaptics.light();
    setState(() {
      _board[blank] = _board[previousBlank];
      _board[previousBlank] = 0;
      _invalidFlash = null;
      _invalidStreak = 0;
      if (_moves > 0) _moves--;
    });
    // Defensivo: deshacer nunca impulsa más allá de una posición ya jugada.
    if (_isSolved(_board)) _end(true);
  }

  void _end(bool won) {
    if (_ended) return;
    _ended = true;
    _flashTimer?.cancel();
    _endTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;
    final isSolved = _isSolved(_board);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Text(
            isSolved ? '🧩 ${l10n.mg2_puzzleSolved}' : l10n.mg2_puzzleSlideHint,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 4),
          Text(
            l10n.mg2_puzzleMoves(_moves, _maxMoves),
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textLight,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppColors.radiusLg),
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
                          ),
                          child: Center(
                            child: Text(
                              '$val',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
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
          const SizedBox(height: 12),
          // Undo del último movimiento (chip táctil ≥ 44 px, plano, sin borde).
          Center(
            child: GestureDetector(
              onTap: (_ended || _blankHistory.isEmpty) ? null : _onUndo,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: (_ended || _blankHistory.isEmpty)
                      ? AppColors.surface
                      : AppColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.undo_rounded,
                      size: 18,
                      color: (_ended || _blankHistory.isEmpty)
                          ? AppColors.textLight
                          : AppColors.textOnDark,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.mg2_puzzleUndo,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: (_ended || _blankHistory.isEmpty)
                            ? AppColors.textLight
                            : AppColors.textOnDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.mg2_puzzleTapHint,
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

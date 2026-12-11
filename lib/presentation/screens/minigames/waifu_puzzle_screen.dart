import 'dart:math';
import 'package:flutter/material.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';

/// Waifu Puzzle 🖼️
/// Swap puzzle: each tile has a colorful emoji. Tap a tile to select,
/// tap another to swap; pieces never leave the grid. Tile count scales
/// with [Difficulty] with a calibration shift: normal is the original
/// 2×3 with 6 tiles, hard matches the former normal, and the new easy
/// keeps 6 tiles but only requires 3 misplaced at shuffle. Win when
/// back in solved order. The shuffle always misplaces a minimum number
/// of tiles, so a game never starts one swap from solved.
class WaifuPuzzleGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const WaifuPuzzleGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<WaifuPuzzleGame> createState() => _WaifuPuzzleGameState();
}

class _WaifuPuzzleGameState extends State<WaifuPuzzleGame> {
  // Las seis primeras son el orden histórico resuelto; hard añade
  // piezas distintas al final (nunca reordena las existentes).
  static const _solved = ['🌸', '⭐', '🎀', '🐱', '💫', '🌈', '🍓', '🧁', '🐰'];

  // Desplazamiento: normal = easy anterior (6 piezas, min 4 fuera),
  // hard = normal anterior (8 piezas, min 6 fuera). El easy nuevo
  // mantiene 6 piezas pero solo garantiza 3 fuera de sitio al barajar:
  // algunas partidas pueden empezar a 1–2 swaps de resolverse.
  int get _tileCount => switch (widget.difficulty) {
    Difficulty.easy => 6,
    Difficulty.normal => 6,
    Difficulty.hard => 8,
  };
  int get _cols => switch (widget.difficulty) {
    Difficulty.easy => 2,
    Difficulty.normal => 2,
    Difficulty.hard => 2,
  };
  int get _minMisplaced => switch (widget.difficulty) {
    Difficulty.easy => 3,
    Difficulty.normal => 4,
    Difficulty.hard => 6,
  };
  List<String> get _solvedTiles => _solved.sublist(0, _tileCount);

  late List<String> _tiles;
  int? _selected;
  bool _ended = false;
  int _moves = 0;
  // Swaps que acercan seguidos / swaps sin avanzar seguidos: en este
  // juego no hay «fallos», el progreso (piezas en su sitio) hace de
  // termómetro para las reacciones de diálogo.
  int _progressStreak = 0;
  int _stuckStreak = 0;
  int _swapToken = 0;
  final _rnd = Random();
  final Set<int> _justSwapped = {}; // indices with pending bounce anim

  @override
  void initState() {
    super.initState();
    _tiles = List.from(_solvedTiles);
    _shuffle();
  }

  int _misplacedCount(List<String> tiles) {
    final solved = _solvedTiles;
    var n = 0;
    for (var i = 0; i < tiles.length; i++) {
      if (tiles[i] != solved[i]) n++;
    }
    return n;
  }

  void _shuffle() {
    // Permutación completa repetida hasta garantizar el mínimo de piezas
    // fuera de sitio (sin recursión y sin partidas casi resueltas).
    var candidate = List<String>.from(_solvedTiles);
    var misplaced = 0;
    for (var attempt = 0; attempt < 200; attempt++) {
      candidate = List<String>.from(_solvedTiles)..shuffle(_rnd);
      misplaced = _misplacedCount(candidate);
      if (misplaced >= _minMisplaced) break;
    }
    if (misplaced < _minMisplaced) {
      // Rotación por uno: con piezas distintas, ninguna queda en su sitio.
      final solved = _solvedTiles;
      candidate = [solved.last, ...solved.take(solved.length - 1)];
    }
    _tiles = candidate;
  }

  void _onTap(int idx) {
    if (_ended) return;

    if (_selected == null) {
      AppHaptics.selection();
      setState(() => _selected = idx);
      return;
    }

    if (_selected == idx) {
      AppHaptics.selection();
      setState(() => _selected = null);
      return;
    }

    // Swap: las piezas solo intercambian slot, nunca salen de la rejilla.
    final prev = _selected!;
    final correctBefore = _tiles.length - _misplacedCount(_tiles);
    AppHaptics.light();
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
    final token = ++_swapToken;
    Future.delayed(const Duration(milliseconds: 150), () {
      // Solo limpia si sigue siendo el último swap (un swap rápido no
      // debe borrar la animación del siguiente antes de tiempo).
      if (mounted && token == _swapToken) setState(() => _justSwapped.clear());
    });

    // ¿Este swap ha acercado al objetivo? Racha de acercamientos o
    // estar a una pieza de resolver → amenaza amable; tres swaps sin
    // avanzar seguidos → ánimo. Resuelto, manda la victoria del shell.
    final correctNow = _tiles.length - _misplacedCount(_tiles);
    if (correctNow > correctBefore) {
      _progressStreak++;
      _stuckStreak = 0;
    } else {
      _stuckStreak++;
      _progressStreak = 0;
    }
    if (correctNow < _tiles.length) {
      if (_progressStreak >= 3 || correctNow == _tiles.length - 1) {
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      } else if (_stuckStreak >= 3) {
        widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
      }
    }

    if (_tiles.join() == _solvedTiles.join()) {
      _ended = true;
      AppHaptics.heavy();
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) widget.onGameEnd(true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;
    final solved = _solvedTiles;
    final correct = _tiles
        .asMap()
        .entries
        .where((e) => e.value == solved[e.key])
        .length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _PChip(label: '✅ $correct/${solved.length}', color: color),
              _PChip(
                label: '🔄 ${l10n.movesCount(_moves)}',
                color: AppColors.textSecondary,
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 8),
          // Solved preview
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${l10n.mg3_target} ',
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textLight,
                  fontSize: 12,
                ),
              ),
              ...solved.map(
                (e) => Text(e, style: const TextStyle(fontSize: 18)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _selected != null
                ? l10n.mg3_nowTapAnotherTileToSwap
                : l10n.mg3_tapTileToSelectIt,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            // El ancho de la rejilla se deriva del espacio disponible
            // (ancho y alto) para que 6 u 8 piezas quepan sin overflow.
            child: LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 10.0;
                const aspect = 1.1;
                final cols = _cols;
                final rows = (solved.length / cols).ceil();
                final cellWByWidth =
                    (constraints.maxWidth - spacing * (cols - 1)) / cols;
                final cellWByHeight =
                    ((constraints.maxHeight - spacing * (rows - 1)) / rows) *
                    aspect;
                final cellW = min(cellWByWidth, cellWByHeight);
                final gridW = cols * cellW + spacing * (cols - 1);
                final emojiSize = min(44.0, cellW * 0.45);
                return Center(
                  child: SizedBox(
                    width: gridW,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                        childAspectRatio: aspect,
                      ),
                      itemCount: solved.length,
                      itemBuilder: (ctx, idx) {
                        final isSelected = _selected == idx;
                        final isCorrect = _tiles[idx] == solved[idx];

                        final tile = AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? color.withValues(alpha: 0.35)
                                : isCorrect
                                ? AppColors.success.withValues(alpha: 0.2)
                                : color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Center(
                            child: Text(
                              _tiles[idx],
                              style: TextStyle(fontSize: emojiSize),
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
                );
              },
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

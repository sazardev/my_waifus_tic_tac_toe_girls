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

/// Spot the Diff 🔍
/// Two emoji grids side-by-side. Find and tap the different cells on the
/// right. 3 columns keep every cell >= 44 px wide on a 360 px screen
/// (the old 4-column layout produced ~36 px cells).
class SpotDiffGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const SpotDiffGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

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

  static const _cols = 3;

  // Difficulty scaling (easy = original 3 differences, un pelo más amable
  // thanks to the larger >=44 px cells after narrowing to 3 columns).
  // Ronda 2: sin cambios de valores — ya es justo (fallos ilimitados, sin
  // timer, y un fallo NO revela la celda correcta: solo parpadea en rojo la
  // tocada). Desplazar normal al easy anterior lo haría idéntico al easy
  // (mismo grid y nº de diferencias, sin otro campo que diferencie).
  int get _rows => switch (widget.difficulty) {
    Difficulty.easy => 4,
    Difficulty.normal => 4,
    Difficulty.hard => 5,
  };
  int get _totalDiffs => switch (widget.difficulty) {
    Difficulty.easy => 3,
    Difficulty.normal => 4,
    Difficulty.hard => 5,
  };
  int get _cellCount => _cols * _rows;

  final _rnd = Random();
  late List<String> _left;
  late List<String> _right;
  late Set<int> _diffIndices;
  final Set<int> _found = {};
  final Set<int> _wrongFlash = {};
  // Taps fallidos seguidos sin encontrar una diferencia (reacción de apuro).
  int _wrongStreak = 0;
  bool _ended = false;

  final Map<int, Timer> _flashTimers = {};
  Timer? _endTimer;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  @override
  void dispose() {
    for (final timer in _flashTimers.values) {
      timer.cancel();
    }
    _flashTimers.clear();
    _endTimer?.cancel();
    super.dispose();
  }

  void _generate() {
    final pool = List<String>.from(_pool)..shuffle(_rnd);
    // Pool entries are all distinct, so the left grid has no duplicates.
    _left = pool.take(_cellCount).toList();
    _right = List<String>.from(_left);

    // Pick unique indices to change on the right grid.
    final allIdx = List.generate(_cellCount, (i) => i)..shuffle(_rnd);
    _diffIndices = allIdx.take(_totalDiffs).toSet();

    // Replacements come from the unused pool tail: disjoint from the left
    // grid (so never equal to the replaced cell) and mutually distinct
    // (extras outnumber _totalDiffs at every difficulty).
    final extras = pool.skip(_cellCount).toList();
    int ei = 0;
    for (final idx in _diffIndices) {
      String replacement;
      do {
        replacement = extras[ei++ % extras.length];
      } while (replacement == _left[idx]);
      _right[idx] = replacement;
    }

    // Exactly the chosen indices differ — no false or impossible diffs.
    assert(_diffIndices.length == _totalDiffs);
    for (var i = 0; i < _cellCount; i++) {
      assert(
        _diffIndices.contains(i)
            ? _right[i] != _left[i]
            : _right[i] == _left[i],
      );
    }
  }

  void _onRightTap(int idx) {
    if (_ended || _found.contains(idx)) return;
    if (_diffIndices.contains(idx)) {
      AppHaptics.light();
      _wrongStreak = 0;
      setState(() => _found.add(idx));
      if (_found.length >= _totalDiffs) {
        // Última diferencia: el diálogo final lo pone el shell, sin duplicar.
        _end(true);
      } else if (_found.length == _totalDiffs - 1) {
        // Queda una sola diferencia por encontrar.
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      }
    } else {
      AppHaptics.medium();
      if (_wrongFlash.contains(idx)) return;
      _wrongStreak++;
      setState(() => _wrongFlash.add(idx));
      _flashTimers[idx]?.cancel();
      _flashTimers[idx] = Timer(const Duration(milliseconds: 400), () {
        _flashTimers.remove(idx);
        if (mounted) setState(() => _wrongFlash.remove(idx));
      });
      if (_wrongStreak == 3) {
        widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
      }
    }
  }

  void _end(bool won) {
    if (_ended) return;
    _ended = true;
    _endTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '🔍  ${l10n.mg2_spotFound(_found.length, _totalDiffs)}',
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                l10n.mg2_spotOriginal,
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textLight,
                  fontSize: 12,
                ),
              ),
              Expanded(
                child: Text(
                  l10n.mg2_spotFindDiffs,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    color: color,
                    fontSize: 12,
                  ),
                ),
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
            l10n.mg2_spotTapHint,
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

  Widget _buildGrid(List<String> grid, bool interactive, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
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

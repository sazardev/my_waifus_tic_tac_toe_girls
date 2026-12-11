import 'dart:math';
import 'package:flutter/material.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';

/// Heart Connect 💕
/// Pairs of colored hearts on a grid. Tap one heart, then its matching
/// color to connect. Pair/grid counts scale with [Difficulty] with a
/// calibration shift: normal is the original 4×4 with 3 pairs, hard
/// matches the former normal, and the new easy uses a roomier 4×3 grid.
class HeartConnectGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const HeartConnectGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<HeartConnectGame> createState() => _HeartConnectGameState();
}

class _HeartConnectGameState extends State<HeartConnectGame> {
  // Desplazamiento: normal = easy anterior (4×4, 3 parejas),
  // hard = normal anterior (4×4, 4 parejas). El easy nuevo reduce la
  // rejilla a 4×3 (12 celdas): menos celdas vacías que escanear.
  int get _cols => 4;
  int get _rows => switch (widget.difficulty) {
    Difficulty.easy => 3,
    Difficulty.normal => 4,
    Difficulty.hard => 4,
  };
  int get _cellCount => _cols * _rows;
  int get _pairs => switch (widget.difficulty) {
    Difficulty.easy => 3,
    Difficulty.normal => 3,
    Difficulty.hard => 4,
  };

  // Un color y un emoji únicos por pareja (sin colisiones entre parejas):
  // las tres primeras entradas son la paleta histórica del juego.
  static const _pairColors = [
    Color(0xFFFF6B9D), // pink
    Color(0xFF6BC5FF), // blue
    Color(0xFFFFD86B), // yellow
    Color(0xFFB39DDB), // purple (normal+)
    Color(0xFF7FBFA3), // green (hard)
  ];
  static const _pairEmojis = ['💗', '💙', '💛', '💜', '💚'];

  // Grid cells: null = empty, otherwise pair index
  late List<int?> _grid;
  // Which cells are "connected" (won)
  late List<bool> _connected;
  int? _selectedCell;
  bool _ended = false;
  int _connectedPairs = 0;
  // Capturada en build: _showWrongHint se llama desde el handler de tap.
  AppLocalizations? _l10n;
  String _wrongHint = '';
  int _hintToken = 0;
  // Micro-hint de easy: celda pareja de la primera seleccionada que se
  // resalta ~1 s tras un fallo. Null en normal/hard.
  int? _hintCell;
  // Parejas enlazadas y fallos seguidos: disparan el diálogo.
  int _streak = 0;
  int _wrongStreak = 0;
  final _rnd = Random();

  @override
  void initState() {
    super.initState();
    _init();
  }

  void _init() {
    // Sin setState: se llama desde initState, antes del primer build.
    _grid = List.filled(_cellCount, null);
    _connected = List.filled(_cellCount, false);
    _selectedCell = null;
    _connectedPairs = 0;
    _hintCell = null;
    _streak = 0;
    _wrongStreak = 0;
    // Exactamente dos celdas por pareja, en posiciones distintas:
    // el emparejamiento por color es siempre inequívoco y alcanzable.
    final available = List.generate(_cellCount, (i) => i)..shuffle(_rnd);
    for (int p = 0; p < _pairs; p++) {
      _grid[available[p * 2]] = p;
      _grid[available[p * 2 + 1]] = p;
    }
  }

  void _showWrongHint({int? hintCell}) {
    final token = ++_hintToken;
    setState(() {
      _wrongHint = _l10n!.mg3_notAMatchTryAgain;
      _hintCell = hintCell;
    });
    // Con micro-hint (easy) el resaltado dura 1 s; el texto, como siempre.
    Future.delayed(Duration(milliseconds: hintCell != null ? 1000 : 900), () {
      if (mounted && token == _hintToken) {
        setState(() {
          _wrongHint = '';
          _hintCell = null;
        });
      }
    });
  }

  void _onTap(int idx) {
    if (_ended) return;
    final cellVal = _grid[idx];
    if (cellVal == null) return; // empty cell
    if (_connected[idx]) return; // already connected

    if (_selectedCell == null) {
      AppHaptics.selection();
      setState(() => _selectedCell = idx);
      return;
    }

    final prevIdx = _selectedCell!;
    if (prevIdx == idx) {
      // Deselect same cell
      AppHaptics.selection();
      setState(() => _selectedCell = null);
      return;
    }

    final prevVal = _grid[prevIdx];
    if (prevVal == cellVal) {
      // Match! Connect both
      AppHaptics.light();
      setState(() {
        _connected[prevIdx] = true;
        _connected[idx] = true;
        _selectedCell = null;
        _wrongHint = '';
        _hintCell = null;
        _connectedPairs++;
      });
      _hintToken++; // invalida cualquier limpieza pendiente del hint
      _streak++;
      _wrongStreak = 0;
      // Racha de ≥3 parejas seguidas o estar a una pareja de ganar
      // (en la última pareja manda la línea de victoria del shell).
      if (_connectedPairs < _pairs &&
          (_streak >= 3 || _connectedPairs == _pairs - 1)) {
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      }
      if (_connectedPairs >= _pairs) {
        _ended = true;
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) widget.onGameEnd(true);
        });
      }
    } else {
      // Wrong color — feedback y la selección pasa a la nueva celda.
      // En easy, micro-hint: se resalta 1 s la pareja correcta de la
      // primera celda (la otra celda con el mismo valor que prevIdx).
      AppHaptics.medium();
      _wrongStreak++;
      _streak = 0;
      if (_wrongStreak >= 2) {
        widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
      }
      setState(() => _selectedCell = idx);
      int? hintCell;
      if (widget.difficulty == Difficulty.easy && prevVal != null) {
        for (var i = 0; i < _grid.length; i++) {
          if (i != prevIdx && _grid[i] == prevVal) {
            hintCell = i;
            break;
          }
        }
      }
      _showWrongHint(hintCell: hintCell);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _l10n = l10n;
    final gridDim = MediaQuery.of(context).size.width - 64;
    final cellSize = gridDim / _cols;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pairs, (p) {
              final done =
                  _connected
                      .asMap()
                      .entries
                      .where((e) => _grid[e.key] == p && e.value)
                      .length ==
                  2;
              // Con 4–5 parejas el padding se estrecha para no desbordar a 360 px.
              final compact = _pairs > 3;
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 4 : 8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 9 : 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: done
                        ? _pairColors[p].withValues(alpha: 0.3)
                        : AppColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(AppColors.radiusMd),
                  ),
                  child: Text(
                    _pairEmojis[p],
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              );
            }),
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 16),
          Text(
            _wrongHint.isNotEmpty
                ? _wrongHint
                : _selectedCell != null
                ? l10n.mg3_nowTapMatchingHeart
                : l10n.mg3_tapHeartToStartConnecting,
            style: GoogleFonts.plusJakartaSans(
              color: _wrongHint.isNotEmpty
                  ? AppColors.danger
                  : AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: SizedBox(
                width: gridDim,
                // En easy la rejilla es 4×3: celdas cuadradas, menos filas.
                height: gridDim * _rows / _cols,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _cols,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                  ),
                  itemCount: _cellCount,
                  itemBuilder: (ctx, idx) {
                    final val = _grid[idx];
                    final isConnected = _connected[idx];
                    final isSelected = _selectedCell == idx;
                    final isHint = _hintCell == idx;

                    if (val == null) {
                      return Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(
                            AppColors.radiusSm,
                          ),
                        ),
                      );
                    }

                    final pColor = _pairColors[val];
                    return GestureDetector(
                      onTap: () => _onTap(idx),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isConnected
                              ? pColor.withValues(alpha: 0.35)
                              : isHint
                              ? pColor.withValues(alpha: 0.55)
                              : isSelected
                              ? pColor.withValues(alpha: 0.4)
                              : pColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(
                            AppColors.radiusSm,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            isConnected ? '✅' : _pairEmojis[val],
                            style: TextStyle(fontSize: cellSize * 0.4),
                          ),
                        ),
                      ),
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

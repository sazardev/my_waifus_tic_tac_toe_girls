import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Heart Connect 💕
/// 3 pairs of colored hearts on a 4×4 grid. Tap one heart, then its matching color to connect.
/// Win when all 3 pairs are connected.
class HeartConnectGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const HeartConnectGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<HeartConnectGame> createState() => _HeartConnectGameState();
}

class _HeartConnectGameState extends State<HeartConnectGame> {
  static const _gridSize = 4;
  static const _pairs = 3;

  // Each color pair: index in _pairColors
  static const _pairColors = [
    Color(0xFFFF6B9D), // pink
    Color(0xFF6BC5FF), // blue
    Color(0xFFFFD86B), // yellow
  ];
  static const _pairEmojis = ['💗', '💙', '💛'];

  // Grid cells: null = empty, 0/1/2 = pair index
  late List<int?> _grid;
  // Which cells are "connected" (won)
  late List<bool> _connected;
  int? _selectedCell;
  bool _ended = false;
  int _connectedPairs = 0;

  @override
  void initState() {
    super.initState();
    _init();
  }

  void _init() {
    final rnd = Random();
    _grid = List.filled(_gridSize * _gridSize, null);
    _connected = List.filled(_gridSize * _gridSize, false);
    _selectedCell = null;
    _connectedPairs = 0;

    // Place 2 hearts per pair in random empty cells
    final available = List.generate(_gridSize * _gridSize, (i) => i)
      ..shuffle(rnd);
    for (int p = 0; p < _pairs; p++) {
      _grid[available[p * 2]] = p;
      _grid[available[p * 2 + 1]] = p;
    }
    setState(() {});
  }

  void _onTap(int idx) {
    if (_ended) return;
    final cellVal = _grid[idx];
    if (cellVal == null) return; // empty cell
    if (_connected[idx]) return; // already connected

    if (_selectedCell == null) {
      setState(() => _selectedCell = idx);
      return;
    }

    final prevIdx = _selectedCell!;
    if (prevIdx == idx) {
      // Deselect same cell
      setState(() => _selectedCell = null);
      return;
    }

    final prevVal = _grid[prevIdx];
    if (prevVal == cellVal) {
      // Match! Connect both
      setState(() {
        _connected[prevIdx] = true;
        _connected[idx] = true;
        _selectedCell = null;
        _connectedPairs++;
      });
      if (_connectedPairs >= _pairs) {
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) widget.onGameEnd(true);
        });
      }
    } else {
      // Wrong color — just change selection to new cell
      setState(() => _selectedCell = idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gridDim = MediaQuery.of(context).size.width - 64;
    final cellSize = gridDim / _gridSize;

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
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: done
                        ? _pairColors[p].withValues(alpha: 0.3)
                        : Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: done ? _pairColors[p] : Colors.white24,
                      width: 2,
                    ),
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
            _selectedCell != null
                ? 'Now tap the matching heart!'
                : 'Tap a heart to start connecting',
            style: GoogleFonts.nunito(color: Colors.white60, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: SizedBox(
                width: gridDim,
                height: gridDim,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _gridSize,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                  ),
                  itemCount: _gridSize * _gridSize,
                  itemBuilder: (ctx, idx) {
                    final val = _grid[idx];
                    final isConnected = _connected[idx];
                    final isSelected = _selectedCell == idx;

                    if (val == null) {
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(10),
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
                              : isSelected
                              ? pColor.withValues(alpha: 0.4)
                              : pColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? Colors.white : pColor,
                            width: isSelected ? 3 : 2,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: pColor.withValues(alpha: 0.6),
                                    blurRadius: 10,
                                  ),
                                ]
                              : null,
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

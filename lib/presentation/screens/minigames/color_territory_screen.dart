import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Color Territory 🗺️
/// 5×5 grid. Tap unclaimed cells (pink = yours). Waifu auto-claims every 700ms.
/// 25-second timer. Most cells when time runs out wins.
class ColorTerritoryGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const ColorTerritoryGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<ColorTerritoryGame> createState() => _ColorTerritoryGameState();
}

enum _Owner { none, player, waifu }

class _ColorTerritoryGameState extends State<ColorTerritoryGame> {
  static const _size = 5;
  static const _total = _size * _size; // 25

  late List<_Owner> _grid;
  int _timeLeft = 25;
  bool _ended = false;

  Timer? _waifuTimer;
  Timer? _countTimer;

  @override
  void initState() {
    super.initState();
    _grid = List.filled(_total, _Owner.none);
    _waifuTimer = Timer.periodic(
      const Duration(milliseconds: 700),
      (_) => _waifuClaim(),
    );
    _countTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _timeLeft--);
      if (_timeLeft <= 0) _end();
    });
  }

  @override
  void dispose() {
    _waifuTimer?.cancel();
    _countTimer?.cancel();
    super.dispose();
  }

  void _waifuClaim() {
    if (_ended || !mounted) return;
    final unclaimed = [
      for (int i = 0; i < _total; i++)
        if (_grid[i] == _Owner.none) i,
    ];
    if (unclaimed.isEmpty) {
      _end();
      return;
    }
    final pick = unclaimed[Random().nextInt(unclaimed.length)];
    setState(() => _grid[pick] = _Owner.waifu);
  }

  void _onTap(int idx) {
    if (_ended || _grid[idx] != _Owner.none) return;
    setState(() => _grid[idx] = _Owner.player);
    // Check if all claimed
    if (!_grid.contains(_Owner.none)) _end();
  }

  void _end() {
    if (_ended) return;
    _ended = true;
    _waifuTimer?.cancel();
    _countTimer?.cancel();
    final playerCount = _grid.where((c) => c == _Owner.player).length;
    final waifuCount = _grid.where((c) => c == _Owner.waifu).length;
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) widget.onGameEnd(playerCount > waifuCount);
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.waifu.primaryColor;
    final playerCount = _grid.where((c) => c == _Owner.player).length;
    final waifuCount = _grid.where((c) => c == _Owner.waifu).length;
    final unclaimed = _total - playerCount - waifuCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _TerChip(label: '🟣 You: $playerCount', color: color),
              _TerChip(
                label: '⏱ ${_timeLeft}s',
                color: _timeLeft <= 8 ? Colors.redAccent : Colors.white70,
              ),
              _TerChip(
                label:
                    '${widget.waifu.emoji} ${widget.waifu.name}: $waifuCount',
                color: Colors.pinkAccent,
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 6),
          Text(
            '$unclaimed cells left · claim more than ${widget.waifu.name}!',
            style: GoogleFonts.nunito(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _size,
                    crossAxisSpacing: 5,
                    mainAxisSpacing: 5,
                  ),
                  itemCount: _total,
                  itemBuilder: (ctx, idx) {
                    final owner = _grid[idx];
                    final isPlayer = owner == _Owner.player;
                    final isWaifu = owner == _Owner.waifu;
                    final cellColor = isPlayer
                        ? color
                        : isWaifu
                        ? Colors.pinkAccent
                        : Colors.white.withValues(alpha: 0.07);

                    return GestureDetector(
                      onTap: () => _onTap(idx),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        decoration: BoxDecoration(
                          color: cellColor.withValues(
                            alpha: isPlayer || isWaifu ? 0.55 : 0.07,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isPlayer
                                ? color
                                : isWaifu
                                ? Colors.pinkAccent.withValues(alpha: 0.7)
                                : Colors.white.withValues(alpha: 0.12),
                            width: 1.5,
                          ),
                        ),
                        child: isPlayer
                            ? const Center(
                                child: Text(
                                  '💜',
                                  style: TextStyle(fontSize: 18),
                                ),
                              )
                            : isWaifu
                            ? Center(
                                child: Text(
                                  widget.waifu.emoji,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              )
                            : null,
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

class _TerChip extends StatelessWidget {
  final String label;
  final Color color;
  const _TerChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: GoogleFonts.nunito(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

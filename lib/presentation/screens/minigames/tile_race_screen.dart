import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Tile Race 🏁
/// 8 tiles labeled 1–8, scrambled. Tap them in order 1→8.
/// Waifu advances 1 step every 2.4s. Race to finish all 8 first.
class TileRaceGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const TileRaceGame({super.key, required this.waifu, required this.onGameEnd});

  @override
  State<TileRaceGame> createState() => _TileRaceGameState();
}

class _TileRaceGameState extends State<TileRaceGame> {
  static const _count = 8;
  static const _waifuStepMs = 2400; // waifu does 1 step every 2.4s

  late List<int> _tiles; // shuffled 1-8
  int _nextTap = 1; // player's next expected number
  int _waifuProgress = 0; // how many steps waifu has done (0-8)
  bool _ended = false;
  int? _wrongFlash; // tile value that was wrong-tapped

  Timer? _waifuTimer;

  @override
  void initState() {
    super.initState();
    _tiles = List.generate(_count, (i) => i + 1)..shuffle(Random());
    _waifuTimer = Timer.periodic(const Duration(milliseconds: _waifuStepMs), (
      _,
    ) {
      if (_ended || !mounted) return;
      setState(() => _waifuProgress++);
      if (_waifuProgress >= _count) _end(won: false);
    });
  }

  @override
  void dispose() {
    _waifuTimer?.cancel();
    super.dispose();
  }

  void _onTap(int val) {
    if (_ended) return;
    if (val == _nextTap) {
      setState(() {
        _nextTap++;
        _wrongFlash = null;
      });
      if (_nextTap > _count) _end(won: true);
    } else {
      setState(() => _wrongFlash = val);
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) setState(() => _wrongFlash = null);
      });
    }
  }

  void _end({required bool won}) {
    if (_ended) return;
    _ended = true;
    _waifuTimer?.cancel();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.waifu.primaryColor;
    final playerProgress = _nextTap - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          // Progress bars
          Row(
            children: [
              const SizedBox(width: 4),
              Text(
                '👤',
                style: GoogleFonts.nunito(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: playerProgress / _count,
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$playerProgress/$_count',
                style: GoogleFonts.nunito(color: color, fontSize: 12),
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 6),
          Row(
            children: [
              const SizedBox(width: 4),
              Text(widget.waifu.emoji, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _waifuProgress / _count,
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.pinkAccent,
                    ),
                    minHeight: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$_waifuProgress/$_count',
                style: GoogleFonts.nunito(
                  color: Colors.pinkAccent,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _nextTap <= _count ? 'Tap tile #$_nextTap next!' : '🎉 Done!',
            style: GoogleFonts.nunito(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          // Tiles grid
          Expanded(
            child: Center(
              child: SizedBox(
                width: 300,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1,
                  ),
                  itemCount: _count,
                  itemBuilder: (ctx, i) {
                    final val = _tiles[i];
                    final isDone = val < _nextTap;
                    final isNext = val == _nextTap;
                    final isWrong = _wrongFlash == val;

                    return GestureDetector(
                      onTap: () => _onTap(val),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        decoration: BoxDecoration(
                          color: isDone
                              ? Colors.greenAccent.withValues(alpha: 0.2)
                              : isWrong
                              ? Colors.redAccent.withValues(alpha: 0.35)
                              : isNext
                              ? color.withValues(alpha: 0.28)
                              : color.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDone
                                ? Colors.greenAccent
                                : isWrong
                                ? Colors.redAccent
                                : isNext
                                ? Colors.white
                                : color.withValues(alpha: 0.35),
                            width: (isNext || isWrong)
                                ? 3
                                : isDone
                                ? 2
                                : 1.5,
                          ),
                          boxShadow: isNext
                              ? [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.5),
                                    blurRadius: 12,
                                  ),
                                ]
                              : isWrong
                              ? [
                                  BoxShadow(
                                    color: Colors.redAccent.withValues(
                                      alpha: 0.6,
                                    ),
                                    blurRadius: 10,
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: isDone
                              ? const Text('✅', style: TextStyle(fontSize: 26))
                              : Text(
                                  '$val',
                                  style: GoogleFonts.pacifico(
                                    color: isWrong
                                        ? Colors.white
                                        : isNext
                                        ? Colors.white
                                        : Colors.white54,
                                    fontSize: 26,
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
          const SizedBox(height: 4),
          Text(
            'Finish before ${widget.waifu.name} does!',
            style: GoogleFonts.nunito(color: Colors.white30, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

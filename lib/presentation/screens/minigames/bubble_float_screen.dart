import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Bubble Float 🫧
/// 8 numbered bubbles float around the screen. Tap them in order 1→8 within 40 seconds.
class BubbleFloatGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const BubbleFloatGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<BubbleFloatGame> createState() => _BubbleFloatGameState();
}

class _BubbleFloatGameState extends State<BubbleFloatGame> {
  static const _count = 8;
  static const _totalSeconds = 40;
  static const _bubbleSize = 64.0;
  static const _speed = 0.8; // pixels per tick

  int _nextTap = 1;
  int _timeLeft = _totalSeconds;
  bool _ended = false;
  List<bool> _tapped = List.filled(_count, false);
  final Set<int> _wrongFlash = {}; // indices currently flashing red
  String _wrongMsg = '';

  // Bubble positions and velocities (normalized 0..1)
  late List<Offset> _positions;
  late List<Offset> _velocities;
  Timer? _movTimer;
  Timer? _countTimer;

  @override
  void initState() {
    super.initState();
    final rnd = Random();
    _positions = List.generate(
      _count,
      (_) => Offset(0.1 + rnd.nextDouble() * 0.8, 0.1 + rnd.nextDouble() * 0.8),
    );
    _velocities = List.generate(_count, (_) {
      final angle = rnd.nextDouble() * 2 * pi;
      return Offset(cos(angle), sin(angle));
    });

    _movTimer = Timer.periodic(
      const Duration(milliseconds: 33),
      (_) => _moveBubbles(),
    );
    _countTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _timeLeft--);
      if (_timeLeft <= 0) _end(false);
    });
  }

  @override
  void dispose() {
    _movTimer?.cancel();
    _countTimer?.cancel();
    super.dispose();
  }

  void _moveBubbles() {
    if (!mounted || _ended) return;
    setState(() {
      for (int i = 0; i < _count; i++) {
        if (_tapped[i]) continue;
        double x = _positions[i].dx + _velocities[i].dx * _speed / 600;
        double y = _positions[i].dy + _velocities[i].dy * _speed / 600;
        double vx = _velocities[i].dx;
        double vy = _velocities[i].dy;
        if (x <= 0.05 || x >= 0.95) vx = -vx;
        if (y <= 0.05 || y >= 0.95) vy = -vy;
        x = x.clamp(0.05, 0.95);
        y = y.clamp(0.05, 0.95);
        _positions[i] = Offset(x, y);
        _velocities[i] = Offset(vx, vy);
      }
    });
  }

  void _onBubbleTap(int num) {
    if (_ended) return;
    if (num != _nextTap) {
      // Wrong order — flash red and show message
      setState(() {
        _wrongFlash.add(num - 1);
        _wrongMsg = 'Tap #$_nextTap first!';
      });
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted)
          setState(() {
            _wrongFlash.remove(num - 1);
            _wrongMsg = '';
          });
      });
      return;
    }
    setState(() {
      _tapped[num - 1] = true;
      _nextTap++;
    });
    if (_nextTap > _count) {
      _end(true);
    }
  }

  void _end(bool won) {
    if (_ended) return;
    _ended = true;
    _movTimer?.cancel();
    _countTimer?.cancel();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.waifu.primaryColor;
    final done = _tapped.where((t) => t).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BChip(label: '🫧 $done/$_count', color: color),
              _BChip(
                label: '⏱ ${_timeLeft}s',
                color: _timeLeft <= 10 ? Colors.redAccent : Colors.white70,
              ),
              _BChip(label: 'Next: #$_nextTap', color: Colors.white70),
            ],
          ).animate().fadeIn(duration: 300.ms),
          if (_wrongMsg.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _wrongMsg,
                style: GoogleFonts.nunito(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ).animate().shake(duration: 300.ms),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (ctx, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                return Stack(
                  children: List.generate(_count, (idx) {
                    final num = idx + 1;
                    final isTapped = _tapped[idx];
                    final isNext = num == _nextTap;
                    final isWrong = _wrongFlash.contains(idx);
                    final pos = _positions[idx];

                    return Positioned(
                      left: pos.dx * w - _bubbleSize / 2,
                      top: pos.dy * h - _bubbleSize / 2,
                      child: isTapped
                          ? const SizedBox(
                              width: _bubbleSize,
                              height: _bubbleSize,
                            )
                          : GestureDetector(
                              onTap: () => _onBubbleTap(num),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                width: _bubbleSize,
                                height: _bubbleSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isWrong
                                      ? Colors.redAccent.withValues(alpha: 0.45)
                                      : isNext
                                      ? color.withValues(alpha: 0.35)
                                      : color.withValues(alpha: 0.12),
                                  border: Border.all(
                                    color: isWrong
                                        ? Colors.redAccent
                                        : isNext
                                        ? Colors.white
                                        : color.withValues(alpha: 0.5),
                                    width: isWrong
                                        ? 3
                                        : isNext
                                        ? 3
                                        : 1.5,
                                  ),
                                  boxShadow: (isNext || isWrong)
                                      ? [
                                          BoxShadow(
                                            color: isWrong
                                                ? Colors.redAccent.withValues(
                                                    alpha: 0.7,
                                                  )
                                                : color.withValues(alpha: 0.6),
                                            blurRadius: 12,
                                            spreadRadius: 2,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    '$num',
                                    style: GoogleFonts.pacifico(
                                      color: (isNext || isWrong)
                                          ? Colors.white
                                          : Colors.white60,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    );
                  }),
                );
              },
            ),
          ),
          Text(
            'Pop the bubbles in order 1 → $_count!',
            style: GoogleFonts.nunito(color: Colors.white38, fontSize: 12),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _BChip extends StatelessWidget {
  final String label;
  final Color color;
  const _BChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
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

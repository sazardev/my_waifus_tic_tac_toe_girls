import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Star Trace ⭐
/// 6 numbered star dots scattered on screen. Tap in order 1→6. Lines drawn between connected stars.
/// Win when all 6 connected in order.
class StarTraceGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const StarTraceGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<StarTraceGame> createState() => _StarTraceGameState();
}

class _StarTraceGameState extends State<StarTraceGame> {
  // Star positions as fractions of the canvas (dx, dy)
  static const _starPositions = [
    Offset(0.50, 0.10), // 1
    Offset(0.80, 0.35), // 2
    Offset(0.65, 0.72), // 3
    Offset(0.35, 0.72), // 4
    Offset(0.20, 0.35), // 5
    Offset(0.50, 0.55), // 6
  ];
  static const _total = 6;

  int _nextTap = 1;
  List<int> _tapped = [];
  bool _ended = false;
  int? _wrongFlash; // starNum currently flashing red
  String _hintText = '';

  void _onTap(int starNum) {
    if (_ended) return;
    if (starNum == _nextTap) {
      setState(() {
        _tapped.add(starNum);
        _nextTap++;
        _hintText = '';
        _wrongFlash = null;
      });
      if (_nextTap > _total) {
        _ended = true;
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) widget.onGameEnd(true);
        });
      }
    } else {
      // Wrong order — flash red
      setState(() {
        _wrongFlash = starNum;
        _hintText = 'Tap ⭐ #$_nextTap first!';
      });
      Future.delayed(const Duration(milliseconds: 450), () {
        if (mounted)
          setState(() {
            _wrongFlash = null;
            _hintText = '';
          });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.waifu.primaryColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '⭐ ${_tapped.length} / $_total',
                  style: GoogleFonts.nunito(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 8),
          if (_hintText.isNotEmpty)
            Text(
              _hintText,
              style: GoogleFonts.nunito(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ).animate().shake(duration: 300.ms)
          else
            Text(
              _nextTap <= _total ? 'Tap star #$_nextTap next!' : '🎉 Complete!',
              style: GoogleFonts.nunito(color: Colors.white60, fontSize: 13),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (ctx, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                return Stack(
                  children: [
                    // Lines between tapped stars
                    CustomPaint(
                      size: Size(w, h),
                      painter: _StarLinePainter(
                        tapped: _tapped,
                        positions: _starPositions,
                        color: color,
                        canvasW: w,
                        canvasH: h,
                      ),
                    ),
                    // Star dots
                    ..._starPositions.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final pos = entry.value;
                      final num = idx + 1;
                      final isTapped = _tapped.contains(num);
                      final isNext = num == _nextTap;
                      final isWrong = _wrongFlash == num;

                      return Positioned(
                        left: pos.dx * w - 28,
                        top: pos.dy * h - 28,
                        child:
                            GestureDetector(
                                  onTap: () => _onTap(num),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isWrong
                                          ? Colors.redAccent.withValues(
                                              alpha: 0.45,
                                            )
                                          : isTapped
                                          ? color.withValues(alpha: 0.45)
                                          : isNext
                                          ? color.withValues(alpha: 0.2)
                                          : Colors.white.withValues(
                                              alpha: 0.07,
                                            ),
                                      border: Border.all(
                                        color: isWrong
                                            ? Colors.redAccent
                                            : isTapped
                                            ? color
                                            : isNext
                                            ? Colors.white70
                                            : Colors.white30,
                                        width: (isTapped || isWrong) ? 3 : 2,
                                      ),
                                      boxShadow: (isTapped || isNext || isWrong)
                                          ? [
                                              BoxShadow(
                                                color: isWrong
                                                    ? Colors.redAccent
                                                          .withValues(
                                                            alpha: 0.7,
                                                          )
                                                    : color.withValues(
                                                        alpha: 0.5,
                                                      ),
                                                blurRadius: 12,
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Center(
                                      child: isTapped
                                          ? const Text(
                                              '⭐',
                                              style: TextStyle(fontSize: 22),
                                            )
                                          : Text(
                                              '$num',
                                              style: GoogleFonts.pacifico(
                                                color: isNext
                                                    ? Colors.white
                                                    : Colors.white54,
                                                fontSize: 18,
                                              ),
                                            ),
                                    ),
                                  ),
                                )
                                .animate(target: isNext ? 1 : 0)
                                .scaleXY(
                                  begin: 1.0,
                                  end: 1.12,
                                  duration: 600.ms,
                                )
                                .then()
                                .scaleXY(
                                  begin: 1.12,
                                  end: 1.0,
                                  duration: 600.ms,
                                ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StarLinePainter extends CustomPainter {
  final List<int> tapped;
  final List<Offset> positions;
  final Color color;
  final double canvasW;
  final double canvasH;

  const _StarLinePainter({
    required this.tapped,
    required this.positions,
    required this.color,
    required this.canvasW,
    required this.canvasH,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (tapped.length < 2) return;
    final paint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < tapped.length - 1; i++) {
      final a = positions[tapped[i] - 1];
      final b = positions[tapped[i + 1] - 1];
      canvas.drawLine(
        Offset(a.dx * canvasW, a.dy * canvasH),
        Offset(b.dx * canvasW, b.dy * canvasH),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StarLinePainter old) =>
      old.tapped.length != tapped.length;
}

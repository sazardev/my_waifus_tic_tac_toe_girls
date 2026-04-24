import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Draw Trace ✏️
/// 8 numbered waypoints form a heart shape. Tap them in order 1→8 to trace it.
class DrawTraceGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const DrawTraceGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<DrawTraceGame> createState() => _DrawTraceGameState();
}

class _DrawTraceGameState extends State<DrawTraceGame> {
  // Heart-shaped waypoints (fractions of container)
  static const _points = [
    Offset(0.50, 0.82), // 1 bottom tip
    Offset(0.22, 0.52), // 2 lower-left
    Offset(0.12, 0.32), // 3 left
    Offset(0.25, 0.15), // 4 upper-left bump
    Offset(0.50, 0.25), // 5 center dip
    Offset(0.75, 0.15), // 6 upper-right bump
    Offset(0.88, 0.32), // 7 right
    Offset(0.78, 0.52), // 8 lower-right
  ];

  int _next = 0; // index of the next point to tap
  final List<int> _wrongFlash = [];
  bool _ended = false;

  void _onTap(int index) {
    if (_ended) return;
    if (index == _next) {
      setState(() => _next++);
      if (_next >= _points.length) _end(true);
    } else {
      setState(() => _wrongFlash.add(index));
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) setState(() => _wrongFlash.remove(index));
      });
    }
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '✏️  ${_next} / ${_points.length}  traced',
                style: GoogleFonts.nunito(color: Colors.white70, fontSize: 14),
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (ctx, box) {
                // Draw connector lines already traced
                return Stack(
                  children: [
                    // Hint background text
                    Center(
                      child: Text(
                        '♡',
                        style: TextStyle(
                          color: color.withValues(alpha: 0.06),
                          fontSize: 220,
                        ),
                      ),
                    ),
                    // Drawn path so far
                    if (_next > 1)
                      CustomPaint(
                        size: Size(box.maxWidth, box.maxHeight),
                        painter: _PathPainter(
                          points: _points
                              .take(_next)
                              .map(
                                (p) => Offset(
                                  p.dx * box.maxWidth,
                                  p.dy * box.maxHeight,
                                ),
                              )
                              .toList(),
                          color: color,
                        ),
                      ),
                    // Waypoints
                    for (int i = 0; i < _points.length; i++)
                      _buildDot(i, box, color),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _next < _points.length
                ? 'Tap dot  ${_next + 1}  to trace the heart!'
                : '♡ Perfect trace!',
            style: GoogleFonts.nunito(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(duration: 300.ms),
        ],
      ),
    );
  }

  Widget _buildDot(int i, BoxConstraints box, Color color) {
    final p = _points[i];
    final cx = p.dx * box.maxWidth;
    final cy = p.dy * box.maxHeight;
    const r = 22.0;
    final isDone = i < _next;
    final isNext = i == _next;
    final isWrong = _wrongFlash.contains(i);

    Color bg;
    if (isDone)
      bg = color;
    else if (isWrong)
      bg = Colors.redAccent;
    else if (isNext)
      bg = color.withValues(alpha: 0.4);
    else
      bg = Colors.white12;

    return Positioned(
      left: cx - r,
      top: cy - r,
      child: GestureDetector(
        onTap: () => _onTap(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: r * 2,
          height: r * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bg,
            border: Border.all(
              color: isDone ? color : (isNext ? color : Colors.white24),
              width: isNext ? 2.5 : 1.5,
            ),
            boxShadow: isNext
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.5),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              '${i + 1}',
              style: GoogleFonts.nunito(
                color: isDone ? Colors.white : Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ).animate(target: isNext ? 1 : 0).scaleXY(begin: 1.0, end: 1.2),
      ),
    );
  }
}

class _PathPainter extends CustomPainter {
  final List<Offset> points;
  final Color color;

  const _PathPainter({required this.points, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_PathPainter old) => old.points.length != points.length;
}

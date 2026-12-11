import 'dart:async';
import 'package:flutter/material.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';

/// Draw Trace ✏️
/// Numbered waypoints form a heart shape. Tap them in order to trace it.
/// Difficulty adds mid-segment waypoints (same heart) and tightens hit size.
class DrawTraceGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const DrawTraceGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<DrawTraceGame> createState() => _DrawTraceGameState();
}

class _DrawTraceGameState extends State<DrawTraceGame> {
  // Heart-shaped waypoints (fractions of container)
  static const _basePoints = [
    Offset(0.50, 0.82), // 1 bottom tip
    Offset(0.22, 0.52), // 2 lower-left
    Offset(0.12, 0.32), // 3 left
    Offset(0.25, 0.15), // 4 upper-left bump
    Offset(0.50, 0.25), // 5 center dip
    Offset(0.75, 0.15), // 6 upper-right bump
    Offset(0.88, 0.32), // 7 right
    Offset(0.78, 0.52), // 8 lower-right
  ];

  /// Segments (between consecutive base points) subdivided per difficulty.
  /// Ronda 2: easy nuevo = 7 puntos (sin el último waypoint, ver [_points])
  /// con radio 32; normal = easy anterior (8 puntos, sin subdividir);
  /// hard = normal anterior (midpoints en los segmentos largos, 11 puntos).
  Set<int> get _subdividedSegments => switch (widget.difficulty) {
    Difficulty.easy => const {},
    Difficulty.normal => const {},
    Difficulty.hard => const {0, 3, 4},
  };

  List<Offset> get _points {
    if (widget.difficulty == Difficulty.easy) {
      return _basePoints.take(7).toList();
    }
    final subdivided = _subdividedSegments;
    if (subdivided.isEmpty) return _basePoints;
    final points = <Offset>[];
    for (var i = 0; i < _basePoints.length; i++) {
      points.add(_basePoints[i]);
      if (i < _basePoints.length - 1 && subdivided.contains(i)) {
        final a = _basePoints[i];
        final b = _basePoints[i + 1];
        points.add(Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2));
      }
    }
    return points;
  }

  /// Hit-target radius, so targets stay >= 44 px at every difficulty.
  /// (Easy nuevo: diámetro de 64 px, targets generosísimos.)
  double get _hitRadius => switch (widget.difficulty) {
    Difficulty.easy => 32,
    Difficulty.normal => 26,
    Difficulty.hard => 22,
  };

  int _next = 0; // index of the next point to tap
  final List<int> _wrongFlash = [];
  // Taps fallidos seguidos sin un acierto (reacción de sufrimiento).
  int _wrongStreak = 0;
  bool _ended = false;

  final Map<int, Timer> _flashTimers = {};
  Timer? _endTimer;

  @override
  void dispose() {
    for (final timer in _flashTimers.values) {
      timer.cancel();
    }
    _flashTimers.clear();
    _endTimer?.cancel();
    super.dispose();
  }

  void _onTap(int index) {
    if (_ended) return;
    final points = _points;
    if (index == _next) {
      AppHaptics.light();
      _wrongStreak = 0;
      setState(() => _next++);
      if (_next >= points.length) {
        _end(true);
      } else if (_next == points.length - 1) {
        // A un punto de terminar el trazado (el final lo anuncia el shell).
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      }
    } else {
      AppHaptics.medium();
      if (_wrongFlash.contains(index)) return;
      _wrongStreak++;
      setState(() => _wrongFlash.add(index));
      _flashTimers[index]?.cancel();
      _flashTimers[index] = Timer(const Duration(milliseconds: 400), () {
        _flashTimers.remove(index);
        if (mounted) setState(() => _wrongFlash.remove(index));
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
    final points = _points;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '✏️  ${l10n.mg2_drawTraced(_next, points.length)}',
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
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
                          points: points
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
                    for (int i = 0; i < points.length; i++)
                      _buildDot(i, box, color),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _next < points.length
                ? l10n.mg2_drawTapDot(_next + 1)
                : '♡ ${l10n.mg2_drawPerfectTrace}',
            style: GoogleFonts.plusJakartaSans(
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
    final points = _points;
    final p = points[i];
    final cx = p.dx * box.maxWidth;
    final cy = p.dy * box.maxHeight;
    final r = _hitRadius;
    final isDone = i < _next;
    final isNext = i == _next;
    final isWrong = _wrongFlash.contains(i);

    Color bg;
    if (isDone)
      bg = color;
    else if (isWrong)
      bg = AppColors.danger;
    else if (isNext)
      bg = color.withValues(alpha: 0.4);
    else
      bg = AppColors.surfaceRaised;

    return Positioned(
      left: cx - r,
      top: cy - r,
      child: GestureDetector(
        onTap: () => _onTap(i),
        // Pulse of the next dot as a localized Transform (no layout cost,
        // no repeat): the dot scales up once and stays up.
        child: AnimatedScale(
          scale: isNext ? 1.2 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: r * 2,
            height: r * 2,
            decoration: BoxDecoration(shape: BoxShape.circle, color: bg),
            child: Center(
              child: Text(
                '${i + 1}',
                style: GoogleFonts.plusJakartaSans(
                  color: isDone ? Colors.white : Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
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

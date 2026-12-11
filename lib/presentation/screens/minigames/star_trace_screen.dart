import 'dart:math';
import 'package:flutter/material.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';

/// Star Trace ⭐
/// Numbered star dots scattered on screen. Tap in order 1→N. Lines drawn
/// between connected stars. Star count scales with [Difficulty] with a
/// calibration shift: normal is the original 6, hard matches the former
/// normal, and the new easy uses 5 stars with larger touch targets.
/// Positions are randomized each game; lines repaint on tap (state change).
class StarTraceGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const StarTraceGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<StarTraceGame> createState() => _StarTraceGameState();
}

class _StarTraceGameState extends State<StarTraceGame> {
  int get _total => switch (widget.difficulty) {
    Difficulty.easy => 5,
    Difficulty.normal => 6,
    Difficulty.hard => 7,
  };

  /// Diámetro táctil: el easy nuevo lo sube a 64 px (56 px en el resto,
  /// como antes). La separación mínima de posiciones evita solapes.
  double get _touchSize => switch (widget.difficulty) {
    Difficulty.easy => 64,
    Difficulty.normal => 56,
    Difficulty.hard => 56,
  };

  // Star positions as fractions of the canvas (dx, dy), generated once
  // per game with a minimum separation so touch targets never overlap
  // and every star stays fully reachable inside the canvas.
  List<Offset> _starPositions = [];

  int _nextTap = 1;
  final List<int> _tapped = [];
  bool _ended = false;
  int? _wrongFlash; // starNum currently flashing red
  // Capturada en build: el hint de error se genera desde el tap.
  AppLocalizations? _l10n;
  String _hintText = '';
  int _flashToken = 0;
  // Estrellas seguidas sin fallar / fallos seguidos: disparan el diálogo.
  int _streak = 0;
  int _wrongStreak = 0;
  final _rnd = Random();

  @override
  void initState() {
    super.initState();
    _generatePositions();
  }

  void _generatePositions() {
    final minDist = _total > 6 ? 0.22 : 0.24;
    final pts = <Offset>[];
    var attempts = 0;
    while (pts.length < _total && attempts < 800) {
      attempts++;
      final cand = Offset(
        0.16 + _rnd.nextDouble() * 0.68,
        0.14 + _rnd.nextDouble() * 0.72,
      );
      if (pts.every((p) => (p - cand).distance >= minDist)) {
        pts.add(cand);
      }
    }
    if (pts.length < _total) {
      // Fallback determinista: rejilla interior ya separada.
      const slots = [
        Offset(0.18, 0.15),
        Offset(0.50, 0.15),
        Offset(0.82, 0.15),
        Offset(0.18, 0.50),
        Offset(0.50, 0.50),
        Offset(0.82, 0.50),
        Offset(0.18, 0.85),
        Offset(0.50, 0.85),
        Offset(0.82, 0.85),
      ];
      final shuffled = List<Offset>.from(slots)..shuffle(_rnd);
      pts
        ..clear()
        ..addAll(shuffled.take(_total));
    }
    _starPositions = pts;
  }

  void _onTap(int starNum) {
    if (_ended) return;
    if (_tapped.contains(starNum)) return; // ya conectada: sin penalización
    if (starNum == _nextTap) {
      final isFinal = starNum == _total;
      if (isFinal) {
        AppHaptics.heavy();
      } else {
        AppHaptics.light();
      }
      _flashToken++; // invalida la limpieza pendiente de un fallo anterior
      setState(() {
        _tapped.add(starNum);
        _nextTap++;
        _hintText = '';
        _wrongFlash = null;
      });
      _streak++;
      _wrongStreak = 0;
      // A la última estrella le basta su pulso de cierre + la línea de
      // victoria: aquí solo se avisa de la racha o de «falta una».
      if (!isFinal && (_streak >= 3 || _tapped.length == _total - 1)) {
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      }
      if (_nextTap > _total) {
        _ended = true;
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) widget.onGameEnd(true);
        });
      }
    } else {
      // Wrong order — flash red
      AppHaptics.medium();
      _wrongStreak++;
      _streak = 0;
      if (_wrongStreak >= 2) {
        widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
      }
      final token = ++_flashToken;
      setState(() {
        _wrongFlash = starNum;
        _hintText = _l10n!.mg3_tapStarFirst(_nextTap);
      });
      Future.delayed(const Duration(milliseconds: 450), () {
        if (mounted && token == _flashToken) {
          setState(() {
            _wrongFlash = null;
            _hintText = '';
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _l10n = l10n;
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
                  color: AppColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(AppColors.radiusLg),
                ),
                child: Text(
                  '⭐ ${_tapped.length} / $_total',
                  style: GoogleFonts.plusJakartaSans(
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
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.danger,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ).animate().shake(duration: 300.ms)
          else
            Text(
              _nextTap <= _total
                  ? l10n.mg3_tapStarNext(_nextTap)
                  : '🎉 ${l10n.mg3_complete}',
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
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
                      final touch = _touchSize;

                      return Positioned(
                        left: pos.dx * w - touch / 2,
                        top: pos.dy * h - touch / 2,
                        child: GestureDetector(
                          onTap: () => _onTap(num),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: touch,
                            height: touch,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isWrong
                                  ? Colors.redAccent.withValues(alpha: 0.45)
                                  : isTapped
                                  ? color.withValues(alpha: 0.45)
                                  : isNext
                                  ? color.withValues(alpha: 0.2)
                                  : Colors.white.withValues(alpha: 0.07),
                            ),
                            child: Center(
                              child: isTapped
                                  ? const Text(
                                      '⭐',
                                      style: TextStyle(fontSize: 22),
                                    )
                                  : Text(
                                      '$num',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w800,
                                        color: isNext
                                            ? Colors.white
                                            : Colors.white54,
                                        fontSize: 18,
                                      ),
                                    ),
                            ),
                          ),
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
  bool shouldRepaint(_StarLinePainter old) {
    if (old.color != color ||
        old.canvasW != canvasW ||
        old.canvasH != canvasH ||
        old.tapped.length != tapped.length ||
        old.positions.length != positions.length) {
      return true;
    }
    for (var i = 0; i < tapped.length; i++) {
      if (old.tapped[i] != tapped[i]) return true;
    }
    for (var i = 0; i < positions.length; i++) {
      if (old.positions[i] != positions[i]) return true;
    }
    return false;
  }
}

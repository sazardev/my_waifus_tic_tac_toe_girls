import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';

/// Rhythm Tap 🥁
/// A circle pulses outward. Tap when the expanding ring overlaps the sweet-spot ring.
/// Hits needed and cycle speed scale with [Difficulty]; each hit also
/// speeds the next ring up a little. 3 misses = lose.
class RhythmTapGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const RhythmTapGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<RhythmTapGame> createState() => _RhythmTapGameState();
}

class _RhythmTapGameState extends State<RhythmTapGame>
    with SingleTickerProviderStateMixin {
  // Recalibración con desplazamiento: normal = easy anterior,
  // hard = normal anterior. El easy nuevo es claramente más amable:
  // 6 aciertos, ciclo de 2300 ms y ventana dulce más ancha (.38–.82).
  int get _targetHits => switch (widget.difficulty) {
    Difficulty.easy => 6,
    Difficulty.normal => 7,
    Difficulty.hard => 9,
  };
  static const _maxMisses = 3;
  double get _hitMin => switch (widget.difficulty) {
    Difficulty.easy => 0.38,
    Difficulty.normal => 0.43,
    Difficulty.hard => 0.46,
  };
  double get _hitMax => switch (widget.difficulty) {
    Difficulty.easy => 0.82,
    Difficulty.normal => 0.77,
    Difficulty.hard => 0.74,
  };
  double get _perfectMin => switch (widget.difficulty) {
    Difficulty.easy => 0.52,
    Difficulty.normal => 0.54,
    Difficulty.hard => 0.55,
  };
  double get _perfectMax => switch (widget.difficulty) {
    Difficulty.easy => 0.68,
    Difficulty.normal => 0.66,
    Difficulty.hard => 0.65,
  };
  int get _baseCycleMs => switch (widget.difficulty) {
    Difficulty.easy => 2300,
    Difficulty.normal => 2000,
    Difficulty.hard => 1700,
  };

  /// Cada acierto acelera el anillo siguiente un 2.5% (con suelo de 950 ms).
  int get _cycleMs =>
      math.max(950, (_baseCycleMs * (1 - 0.025 * _hits)).round());

  int _hits = 0;
  int _misses = 0;
  bool _ended = false;

  /// Racha de Perfects seguidos (un Good o un Miss la rompe) y fallos
  /// seguidos: disparan las reacciones de diálogo en hitos.
  int _perfectStreak = 0;
  int _consecMisses = 0;

  /// True entre el fin de un ciclo (acierto/fallo) y el reinicio del anillo:
  /// los taps en ese hueco no cuentan (evita doble conteo tras un acierto).
  bool _waiting = false;
  // Capturada en build: los handlers de tap/anillo no tienen context
  // propio útil en el momento del feedback.
  AppLocalizations? _l10n;
  String _feedback = '';
  Color _feedbackColor = Colors.white;
  int _feedbackToken = 0;

  /// El anillo se anima con el controller (0→1 por ciclo): el repintado
  /// queda localizado en el AnimatedBuilder del anillo expansivo, sin
  /// setState por tick que reconstruya cabecera y feedback.
  late final AnimationController _ringController;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _baseCycleMs),
    )..addStatusListener(_onRingStatus);
    _startCycle();
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  void _onRingStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    if (!mounted || _ended) return;
    // Anillo expirado = fallo (un solo fallo por ciclo: _registerMiss
    // pone _waiting y protege contra completados duplicados).
    _registerMiss(_l10n!.mg3_miss);
  }

  void _startCycle() {
    if (!mounted || _ended) return;
    _waiting = false;
    _ringController.duration = Duration(milliseconds: _cycleMs);
    _ringController.reset();
    _ringController.forward();
  }

  void _restartRing() {
    if (!mounted || _ended) return;
    _startCycle();
  }

  void _scheduleRestart() {
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted && !_ended) _restartRing();
    });
  }

  /// Un fallo por ciclo: cancela el anillo en curso para que un tap
  /// temprano/tardío no sume además el fallo por expiración.
  void _registerMiss(String msg) {
    if (_ended || _waiting) return;
    _waiting = true;
    _ringController.stop();
    AppHaptics.medium();
    // Un Miss tras racha de Perfects (≥2) o el segundo fallo seguido
    // merecen una palabra de ánimo (el shell le pone throttle).
    final hadStreak = _perfectStreak >= 2;
    _consecMisses++;
    _perfectStreak = 0;
    setState(() => _misses++);
    _showFeedback(msg, AppColors.danger);
    if ((hadStreak || _consecMisses >= 2) && _misses < _maxMisses) {
      widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
    }
    if (_misses >= _maxMisses) {
      _end(false);
    } else {
      _scheduleRestart();
    }
  }

  void _onTap() {
    if (_ended || _waiting) return;
    final scale = _ringController.value;
    if (scale >= _perfectMin && scale <= _perfectMax) {
      _waiting = true;
      _ringController.stop();
      AppHaptics.light();
      _perfectStreak++;
      _consecMisses = 0;
      setState(() => _hits++);
      _showFeedback(
        _perfectStreak >= 2
            ? '${_l10n!.mg3_perfect} ♡ ×$_perfectStreak'
            : '${_l10n!.mg3_perfect} ♡',
        AppColors.gold,
      );
      _maybeThreatReaction();
      if (_hits >= _targetHits) {
        _end(true);
      } else {
        _scheduleRestart();
      }
    } else if (scale >= _hitMin && scale <= _hitMax) {
      _waiting = true;
      _ringController.stop();
      AppHaptics.selection();
      // Un Good rompe la racha de Perfects (no es Perfect, pero suma).
      _perfectStreak = 0;
      _consecMisses = 0;
      setState(() => _hits++);
      _showFeedback(_l10n!.mg3_good, widget.waifu.primaryColor);
      _maybeThreatReaction();
      if (_hits >= _targetHits) {
        _end(true);
      } else {
        _scheduleRestart();
      }
    } else {
      _registerMiss(scale < _hitMin ? _l10n!.mg3_tooEarly : _l10n!.mg3_tooLate);
    }
  }

  /// Hitos de amenaza: racha de ≥3 Perfects seguidos o estar a un
  /// acierto de ganar. En el acierto final manda la línea de victoria
  /// del shell, así que ahí no se dispara nada.
  void _maybeThreatReaction() {
    if (_ended || _hits >= _targetHits) return;
    if (_perfectStreak >= 3 || _hits == _targetHits - 1) {
      widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
    }
  }

  void _showFeedback(String msg, Color color) {
    final token = ++_feedbackToken;
    setState(() {
      _feedback = msg;
      _feedbackColor = color;
    });
    Future.delayed(const Duration(milliseconds: 700), () {
      // Solo limpia si sigue siendo el feedback vigente (no el siguiente).
      if (mounted && token == _feedbackToken) setState(() => _feedback = '');
    });
  }

  void _end(bool won) {
    if (_ended) return;
    _ended = true;
    _ringController.stop();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) widget.onGameEnd(won);
    });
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
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Chip(label: '🥁 $_hits / $_targetHits', color: color),
              _Chip(
                label: '💔 $_misses / $_maxMisses',
                color: _misses >= 2
                    ? AppColors.danger
                    : AppColors.textSecondary,
              ),
              // Racha de Perfects visible (misma información que el
              // «×n» del feedback, pero persistente entre anillos).
              if (_perfectStreak >= 2)
                _Chip(label: '✨ ×$_perfectStreak', color: AppColors.gold),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 8),
          Expanded(
            child: GestureDetector(
              onTap: _onTap,
              behavior: HitTestBehavior.opaque,
              child: Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final box = math.min(
                      260.0,
                      math.min(constraints.maxWidth, constraints.maxHeight),
                    );
                    return SizedBox(
                      width: box,
                      height: box,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Sweet-spot rings (fixed)
                          _Ring(
                            scale: _hitMin,
                            canvasSize: box,
                            color: Colors.white24,
                            strokeWidth: 3,
                          ),
                          _Ring(
                            scale: _hitMax,
                            canvasSize: box,
                            color: Colors.white24,
                            strokeWidth: 3,
                          ),
                          // Expanding ring: dorado en zona perfecta.
                          // AnimatedBuilder localizado: solo se repinta
                          // este anillo por frame, no todo el juego.
                          AnimatedBuilder(
                            animation: _ringController,
                            builder: (context, child) {
                              final scale = _ringController.value;
                              return _Ring(
                                scale: scale,
                                canvasSize: box,
                                color:
                                    scale >= _perfectMin && scale <= _perfectMax
                                    ? AppColors.gold
                                    : scale >= _hitMin && scale <= _hitMax
                                    ? color
                                    : Colors.white38,
                                strokeWidth: 5,
                              );
                            },
                          ),
                          // Center button
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color.withValues(alpha: 0.25),
                            ),
                            child: const Center(
                              child: Text('🥁', style: TextStyle(fontSize: 32)),
                            ),
                          ),
                          // Feedback
                          if (_feedback.isNotEmpty)
                            Positioned(
                              top: 20,
                              child: Text(
                                _feedback,
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w800,
                                  color: _feedbackColor,
                                  fontSize: 18,
                                ),
                              ).animate().fadeIn(duration: 200.ms),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          Text(
            l10n.mg3_rhythmTapInstruction,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textLight,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  final double scale;
  final double canvasSize;
  final Color color;
  final double strokeWidth;

  const _Ring({
    required this.scale,
    required this.canvasSize,
    required this.color,
    required this.strokeWidth,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: canvasSize * scale,
      height: canvasSize * scale,
      child: CustomPaint(
        painter: _RingPainter(color: color, strokeWidth: strokeWidth),
      ),
    );
  }
}

/// Trazo del anillo: la línea ES la pieza del juego (zona dulce y anillo
/// expansivo), por eso se dibuja como trazo, no como borde de chrome.
class _RingPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const _RingPainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= strokeWidth) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 2 - strokeWidth / 2,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldPainter) =>
      oldPainter.color != color || oldPainter.strokeWidth != strokeWidth;
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

/// Balloon Pop — numbered balloons float upward. Tap them 1 → 12 in order.
/// Wrong tap = mistake. 3 mistakes = lose. Tap all 12 = win. 50-second limit.
class BalloonPopGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const BalloonPopGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<BalloonPopGame> createState() => _BalloonPopGameState();
}

class _Balloon {
  final int number;
  double x; // 0.0 – 1.0 of screen width
  double y; // 0.0 – 1.0 of screen height (0 = top)
  double speed; // fraction of height per second
  bool popped;
  bool wrong;

  _Balloon({
    required this.number,
    required this.x,
    required this.y,
    required this.speed,
    this.popped = false,
    this.wrong = false,
  });
}

class _BalloonPopGameState extends State<BalloonPopGame> {
  static const _totalBalloons = 12;
  static const _maxMistakes = 3;
  static const _timeLimit = 50;

  final _rnd = Random();
  late List<_Balloon> _balloons;
  int _nextTarget = 1;
  int _mistakes = 0;
  int _timeLeft = _timeLimit;
  bool _ended = false;
  Timer? _tick;

  static const _balloonEmojis = ['🎈', '🎀', '❤️', '💜', '💙', '💛'];

  @override
  void initState() {
    super.initState();
    _spawnBalloons();
    _tick = Timer.periodic(const Duration(milliseconds: 50), _update);
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _spawnBalloons() {
    _balloons = List.generate(
      _totalBalloons,
      (i) => _Balloon(
        number: i + 1,
        x: 0.05 + _rnd.nextDouble() * 0.85,
        y: 0.2 + _rnd.nextDouble() * 0.65,
        speed: 0.0010 + _rnd.nextDouble() * 0.0008,
      ),
    );
    // Also track seconds with a separate countdown
    _startTimer();
  }

  void _startTimer() {
    int elapsed = 0;
    Timer.periodic(const Duration(seconds: 1), (t) {
      if (_ended) {
        t.cancel();
        return;
      }
      elapsed++;
      if (elapsed >= _timeLimit) {
        t.cancel();
        _endGame(false);
      } else {
        if (mounted) setState(() => _timeLeft = _timeLimit - elapsed);
      }
    });
  }

  void _update(Timer _) {
    if (_ended) return;
    setState(() {
      for (final b in _balloons) {
        if (!b.popped) {
          b.y -= b.speed;
          if (b.y < -0.15) {
            // escaped — treat as mistake only if it's the current target
            if (b.number == _nextTarget) {
              b.popped = true;
              _mistakes++;
              _nextTarget++;
              if (_mistakes >= _maxMistakes) _endGame(false);
            } else if (b.number > _nextTarget) {
              // re-spawn it at bottom
              b.y = 1.05;
              b.x = 0.05 + _rnd.nextDouble() * 0.85;
            }
          }
        }
      }
    });
  }

  void _onTap(_Balloon balloon) {
    if (_ended || balloon.popped) return;
    if (balloon.number == _nextTarget) {
      setState(() {
        balloon.popped = true;
        _nextTarget++;
      });
      if (_nextTarget > _totalBalloons) {
        _endGame(true);
      }
    } else if (balloon.number > _nextTarget) {
      // wrong order
      setState(() {
        balloon.wrong = true;
        _mistakes++;
      });
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) setState(() => balloon.wrong = false);
      });
      if (_mistakes >= _maxMistakes) _endGame(false);
    }
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    _tick?.cancel();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.waifu.primaryColor;

    return Column(
      children: [
        // ── Status bar ────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Mistakes
              Row(
                children: List.generate(
                  _maxMistakes,
                  (i) => Icon(
                    i < _mistakes ? Icons.favorite_border : Icons.favorite,
                    color: i < _mistakes ? Colors.white24 : Colors.redAccent,
                    size: 22,
                  ),
                ),
              ),
              // Target
              Text(
                'Next: $_nextTarget',
                style: GoogleFonts.pacifico(color: color, fontSize: 18),
              ),
              // Timer
              Text(
                '⏱ $_timeLeft s',
                style: GoogleFonts.nunito(
                  color: _timeLeft <= 10 ? Colors.redAccent : Colors.white70,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 300.ms),

        const SizedBox(height: 8),

        // ── Play area ─────────────────────────────────────────────────
        Expanded(
          child: LayoutBuilder(
            builder: (ctx, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;
              return Stack(
                children: _balloons.map((b) {
                  if (b.popped && !b.wrong) return const SizedBox.shrink();
                  final dx = b.x * w - 28;
                  final dy = b.y * h - 40;
                  final emojiIdx = (b.number - 1) % _balloonEmojis.length;
                  return Positioned(
                    left: dx,
                    top: dy,
                    child: GestureDetector(
                      onTap: () => _onTap(b),
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: b.wrong ? 0.3 : 1.0,
                        child: Container(
                          width: 56,
                          height: 68,
                          decoration: BoxDecoration(
                            color: b.wrong
                                ? Colors.red.withValues(alpha: 0.4)
                                : color.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: b.wrong ? Colors.red : color,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: color.withValues(alpha: 0.3),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _balloonEmojis[emojiIdx],
                                style: const TextStyle(fontSize: 18),
                              ),
                              Text(
                                '${b.number}',
                                style: GoogleFonts.nunito(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),

        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Tap balloons 1 → 12 in order  •  3 mistakes = lose',
            style: GoogleFonts.nunito(color: Colors.white38, fontSize: 11),
          ),
        ),
      ],
    );
  }
}

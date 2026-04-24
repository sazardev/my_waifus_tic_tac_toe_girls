import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

/// Miku's mini-game: expanding circles appear at random positions.
/// Tap each one while it is still visible. Miss 3 = lose. Hit 20 = win.
class TapRushGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const TapRushGame({super.key, required this.waifu, required this.onGameEnd});

  @override
  State<TapRushGame> createState() => _TapRushGameState();
}

class _Circle {
  final String id;
  final double x; // fraction of width (centre)
  final double y; // fraction of height (centre)
  double scale; // grows 0 → 1 then collapses
  bool hit = false;
  bool expired = false;

  _Circle({required this.id, required this.x, required this.y}) : scale = 0;
}

class _TapRushGameState extends State<TapRushGame> {
  static const _totalTime = 40;
  static const _targetHits = 20;
  static const _maxMisses = 3;

  final List<_Circle> _circles = [];
  int _hits = 0;
  int _misses = 0;
  int _timeLeft = _totalTime;
  int _nextId = 0;
  bool _ended = false;

  Timer? _gameTimer;
  Timer? _spawnTimer;
  Timer? _animTimer;

  @override
  void initState() {
    super.initState();
    _startTimers();
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _animTimer?.cancel();
    super.dispose();
  }

  void _startTimers() {
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _timeLeft--);
      if (_timeLeft <= 0) _endGame(_hits >= _targetHits);
    });

    _spawnTimer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      if (_ended || !mounted) return;
      final rnd = Random();
      setState(() {
        _circles.add(
          _Circle(
            id: '${_nextId++}',
            x: rnd.nextDouble() * 0.8 + 0.1,
            y: rnd.nextDouble() * 0.8 + 0.1,
          ),
        );
      });
    });

    _animTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (_ended || !mounted) return;
      setState(() {
        for (final c in _circles) {
          if (c.hit || c.expired) continue;
          c.scale += 0.04;
          if (c.scale >= 1.0) {
            c.expired = true;
            _misses++;
            if (_misses >= _maxMisses) _endGame(false);
          }
        }
        _circles.removeWhere((c) => c.hit || c.expired);
      });
    });
  }

  void _onCircleTap(String id) {
    if (_ended) return;
    final idx = _circles.indexWhere((c) => c.id == id && !c.hit);
    if (idx == -1) return;
    setState(() {
      _circles[idx].hit = true;
      _hits++;
    });
    if (_hits >= _targetHits) _endGame(true);
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => _circles.removeWhere((c) => c.id == id));
    });
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _animTimer?.cancel();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final waifu = widget.waifu;
    final color = waifu.primaryColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          // ── Stats ─────────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Chip(label: '⚡ $_hits / $_targetHits', color: color),
              _Chip(
                label: '💔 $_misses / $_maxMisses',
                color: _misses >= 2 ? Colors.redAccent : Colors.white70,
              ),
              _Chip(label: '⏱ $_timeLeft s', color: Colors.white70),
            ],
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 8),

          // ── Game area ─────────────────────────────────────────────────────
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Center(
                      child: Text(
                        '⚡',
                        style: TextStyle(
                          color: color.withValues(alpha: 0.04),
                          fontSize: 180,
                        ),
                      ),
                    ),
                    ..._circles.map((c) {
                      final size = 72.0;
                      return Positioned(
                        left: c.x * constraints.maxWidth - size / 2,
                        top: c.y * constraints.maxHeight - size / 2,
                        child: GestureDetector(
                          onTap: () => _onCircleTap(c.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 50),
                            width: size,
                            height: size,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color.lerp(
                                color.withValues(alpha: 0.6),
                                Colors.redAccent.withValues(alpha: 0.5),
                                c.scale,
                              ),
                              border: Border.all(
                                color: Color.lerp(
                                  color,
                                  Colors.redAccent,
                                  c.scale,
                                )!,
                                width: 3 - c.scale * 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: color.withValues(
                                    alpha: 0.4 - c.scale * 0.3,
                                  ),
                                  blurRadius: 20,
                                ),
                              ],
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

          Text(
            'Tap circles before they fade! Miss $_maxMisses = game over.',
            style: GoogleFonts.nunito(color: Colors.white38, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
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

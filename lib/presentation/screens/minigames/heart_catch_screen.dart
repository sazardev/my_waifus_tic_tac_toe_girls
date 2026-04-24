import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

/// Hana's mini-game: tap the falling hearts before they disappear.
/// Catch [_targetCaught] hearts in 30 seconds to win.
class HeartCatchGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const HeartCatchGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<HeartCatchGame> createState() => _HeartCatchGameState();
}

class _FallingHeart {
  final String id;
  double x; // 0.0 – 1.0 of screen width
  double y; // fraction of game area height
  final double speed; // fraction per tick
  bool caught = false;

  _FallingHeart({
    required this.id,
    required this.x,
    required this.y,
    required this.speed,
  });
}

class _HeartCatchGameState extends State<HeartCatchGame> {
  static const _totalTime = 30;
  static const _targetCaught = 15;
  static const _emojis = ['❤️', '🧡', '💛', '💚', '💙', '💜', '🤍', '💖'];

  final List<_FallingHeart> _hearts = [];
  int _caught = 0;
  int _timeLeft = _totalTime;
  Timer? _gameTimer;
  Timer? _spawnTimer;
  Timer? _fallTimer;
  bool _ended = false;
  int _nextId = 0;

  @override
  void initState() {
    super.initState();
    _startTimers();
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _fallTimer?.cancel();
    super.dispose();
  }

  void _startTimers() {
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _timeLeft--);
      if (_timeLeft <= 0) _endGame(_caught >= _targetCaught);
    });

    _spawnTimer = Timer.periodic(const Duration(milliseconds: 800), (_) {
      if (_ended || !mounted) return;
      setState(() {
        _hearts.add(
          _FallingHeart(
            id: '${_nextId++}',
            x: Random().nextDouble() * 0.85 + 0.05,
            y: 0,
            speed: 0.012 + Random().nextDouble() * 0.008,
          ),
        );
      });
    });

    _fallTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (_ended || !mounted) return;
      setState(() {
        for (final h in _hearts) {
          if (!h.caught) h.y += h.speed;
        }
        _hearts.removeWhere((h) => h.y > 1.1);
      });
    });
  }

  void _onHeartTap(String id) {
    if (_ended) return;
    final idx = _hearts.indexWhere((h) => h.id == id && !h.caught);
    if (idx == -1) return;
    setState(() {
      _hearts[idx].caught = true;
      _caught++;
    });
    if (_caught >= _targetCaught) _endGame(true);
    // Remove caught heart after a brief delay
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      setState(() => _hearts.removeWhere((h) => h.id == id));
    });
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _fallTimer?.cancel();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  Color get _timerColor {
    if (_timeLeft > 15) return Colors.greenAccent;
    if (_timeLeft > 8) return Colors.orange;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final waifu = widget.waifu;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          // ── Stats ─────────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Chip(
                label: '❤️ $_caught / $_targetCaught',
                color: waifu.primaryColor,
              ),
              _Chip(label: '⏱ $_timeLeft s', color: _timerColor),
            ],
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 8),

          // ── Game area ─────────────────────────────────────────────────────
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  child: Stack(
                    children: [
                      // Background hint
                      Center(
                        child: Text(
                          '♥',
                          style: TextStyle(
                            color: waifu.primaryColor.withValues(alpha: 0.04),
                            fontSize: 200,
                          ),
                        ),
                      ),
                      // Falling hearts
                      ..._hearts.map((h) {
                        return Positioned(
                          left: h.x * constraints.maxWidth - 24,
                          top: h.y * constraints.maxHeight - 24,
                          child: GestureDetector(
                            onTap: () => _onHeartTap(h.id),
                            child: Text(
                              _emojis[int.parse(h.id) % _emojis.length],
                              style: TextStyle(fontSize: h.caught ? 14 : 32),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ),

          Text(
            'Tap the falling hearts! Catch $_targetCaught in ${_totalTime}s.',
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Text(
        label,
        style: GoogleFonts.nunito(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

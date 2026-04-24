import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Rhythm Tap 🥁
/// A circle pulses outward. Tap when the expanding ring overlaps the sweet-spot ring.
/// 8 hits to win. 3 misses = lose.
class RhythmTapGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const RhythmTapGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<RhythmTapGame> createState() => _RhythmTapGameState();
}

class _RhythmTapGameState extends State<RhythmTapGame> {
  static const _targetHits = 8;
  static const _maxMisses = 3;
  static const _hitMin = 0.45;
  static const _hitMax = 0.75;

  int _hits = 0;
  int _misses = 0;
  double _ringScale = 0.0; // 0→1
  bool _ended = false;
  String _feedback = '';
  Color _feedbackColor = Colors.white;
  Timer? _cycleTimer;

  @override
  void initState() {
    super.initState();
    _startCycle();
  }

  @override
  void dispose() {
    _cycleTimer?.cancel();
    super.dispose();
  }

  void _startCycle() {
    _cycleTimer?.cancel();
    const tickMs = 30;
    const steps = 1800 ~/ tickMs;
    int tick = 0;
    _cycleTimer = Timer.periodic(const Duration(milliseconds: tickMs), (t) {
      if (!mounted || _ended) return;
      tick++;
      setState(() => _ringScale = tick / steps);
      if (tick >= steps) {
        // Ring expired = miss
        t.cancel();
        _misses++;
        _showFeedback('Miss!', Colors.redAccent);
        if (_misses >= _maxMisses) {
          _end(false);
        } else {
          Future.delayed(const Duration(milliseconds: 400), () {
            if (mounted && !_ended) _restartRing();
          });
        }
      }
    });
  }

  void _restartRing() {
    setState(() => _ringScale = 0);
    _startCycle();
  }

  void _onTap() {
    if (_ended) return;
    if (_ringScale >= _hitMin && _ringScale <= _hitMax) {
      _cycleTimer?.cancel();
      _hits++;
      _showFeedback('Perfect! ♡', widget.waifu.primaryColor);
      if (_hits >= _targetHits) {
        _end(true);
      } else {
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted && !_ended) _restartRing();
        });
      }
    } else {
      _misses++;
      _showFeedback(
        'Too ${_ringScale < _hitMin ? "early" : "late"}!',
        Colors.orange,
      );
      if (_misses >= _maxMisses) {
        _end(false);
      }
    }
  }

  void _showFeedback(String msg, Color color) {
    setState(() {
      _feedback = msg;
      _feedbackColor = color;
    });
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _feedback = '');
    });
  }

  void _end(bool won) {
    if (_ended) return;
    _ended = true;
    _cycleTimer?.cancel();
    Future.delayed(const Duration(milliseconds: 500), () {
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
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Chip(label: '🥁 $_hits / $_targetHits', color: color),
              _Chip(
                label: '💔 $_misses / $_maxMisses',
                color: _misses >= 2 ? Colors.redAccent : Colors.white70,
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 8),
          Expanded(
            child: GestureDetector(
              onTap: _onTap,
              behavior: HitTestBehavior.opaque,
              child: Center(
                child: SizedBox(
                  width: 260,
                  height: 260,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Sweet-spot ring (fixed)
                      _Ring(
                        scale: _hitMin,
                        color: Colors.white24,
                        strokeWidth: 3,
                      ),
                      _Ring(
                        scale: _hitMax,
                        color: Colors.white24,
                        strokeWidth: 3,
                      ),
                      // Expanding ring
                      _Ring(
                        scale: _ringScale,
                        color: _ringScale >= _hitMin && _ringScale <= _hitMax
                            ? color
                            : Colors.white38,
                        strokeWidth: 5,
                      ),
                      // Center button
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color.withValues(alpha: 0.25),
                          border: Border.all(color: color, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.4),
                              blurRadius: 20,
                            ),
                          ],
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
                            style: GoogleFonts.pacifico(
                              color: _feedbackColor,
                              fontSize: 18,
                            ),
                          ).animate().fadeIn(duration: 200.ms),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Text(
            'Tap when the ring hits the white zone!',
            style: GoogleFonts.nunito(color: Colors.white38, fontSize: 12),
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
  final Color color;
  final double strokeWidth;

  const _Ring({
    required this.scale,
    required this.color,
    required this.strokeWidth,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260 * scale,
      height: 260 * scale,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color, width: strokeWidth),
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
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

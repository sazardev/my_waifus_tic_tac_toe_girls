import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Shadow Match 🌑
/// A "hidden" emoji is shown heavily blurred/dimmed. Pick the correct emoji from 4 options.
/// 5 rounds, win if you get 4+ correct.
class ShadowMatchGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const ShadowMatchGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<ShadowMatchGame> createState() => _ShadowMatchGameState();
}

class _ShadowMatchGameState extends State<ShadowMatchGame> {
  static const _rounds = 5;
  static const _options = 4;
  static const _roundDuration = 6;
  static const _pool = [
    '🌸',
    '⭐',
    '🎀',
    '🐱',
    '🍭',
    '🌈',
    '🎵',
    '💎',
    '🦋',
    '🌺',
    '🎈',
    '🍓',
    '🌙',
    '🧁',
    '🐰',
    '💫',
  ];

  int _round = 0;
  int _score = 0;
  int _timeLeft = _roundDuration;
  late String _answer;
  late List<String> _choices;
  String? _selected;
  bool _roundDone = false;
  bool _ended = false;
  bool _revealed = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _nextRound();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _nextRound() {
    if (_round >= _rounds) {
      _end();
      return;
    }
    _timer?.cancel();
    final rnd = Random();
    final pool = List<String>.from(_pool)..shuffle(rnd);
    _answer = pool[0];
    _choices = pool.take(_options).toList()..shuffle(rnd);
    setState(() {
      _selected = null;
      _roundDone = false;
      _revealed = false;
      _timeLeft = _roundDuration;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _timeLeft--);
      if (_timeLeft <= 0) {
        t.cancel();
        _onPick(null); // time out = wrong
      }
    });
  }

  void _onPick(String? choice) {
    if (_roundDone || _ended) return;
    _timer?.cancel();
    final correct = choice == _answer;
    if (correct) _score++;
    setState(() {
      _selected = choice;
      _roundDone = true;
      _revealed = true;
    });
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      _round++;
      _nextRound();
    });
  }

  void _end() {
    if (_ended) return;
    _ended = true;
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) widget.onGameEnd(_score >= 4);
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
              _SChip(
                label: 'Round ${_round + 1}/$_rounds',
                color: Colors.white70,
              ),
              _SChip(label: '⭐ $_score', color: color),
              _SChip(label: '⏱ ${_timeLeft}s', color: Colors.white70),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 16),
          Expanded(
            flex: 3,
            child: Center(
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.08),
                  border: Border.all(
                    color: color.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: _revealed
                      ? Text(_answer, style: const TextStyle(fontSize: 88))
                      : ImageFiltered(
                          imageFilter: ui.ImageFilter.blur(
                            sigmaX: 5,
                            sigmaY: 5,
                          ),
                          child: ColorFiltered(
                            colorFilter: const ColorFilter.matrix([
                              0.1,
                              0,
                              0,
                              0,
                              0,
                              0,
                              0.1,
                              0,
                              0,
                              0,
                              0,
                              0,
                              0.1,
                              0,
                              0,
                              0,
                              0,
                              0,
                              1,
                              0,
                            ]),
                            child: Text(
                              _answer,
                              style: const TextStyle(fontSize: 88),
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
          Text(
            _revealed
                ? (_selected == _answer ? '✅ Correct!' : '❌  It was $_answer')
                : 'Which emoji is hiding in the shadow?',
            style: GoogleFonts.nunito(
              color: _revealed
                  ? (_selected == _answer
                        ? Colors.greenAccent
                        : Colors.redAccent)
                  : Colors.white70,
              fontSize: 15,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          Expanded(
            flex: 2,
            child: GridView.count(
              crossAxisCount: 2,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.2,
              children: _choices.map((e) {
                final isCorrect = _revealed && e == _answer;
                final isWrong = _revealed && _selected == e && e != _answer;
                return GestureDetector(
                  onTap: _roundDone ? null : () => _onPick(e),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isCorrect
                          ? Colors.greenAccent.withValues(alpha: 0.2)
                          : isWrong
                          ? Colors.redAccent.withValues(alpha: 0.2)
                          : color.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isCorrect
                            ? Colors.greenAccent
                            : isWrong
                            ? Colors.redAccent
                            : color.withValues(alpha: 0.4),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(e, style: const TextStyle(fontSize: 34)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SChip extends StatelessWidget {
  final String label;
  final Color color;
  const _SChip({required this.label, required this.color});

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

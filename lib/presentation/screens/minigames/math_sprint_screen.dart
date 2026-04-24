import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

/// Math Sprint — quick kawaii-themed arithmetic. Choose the correct answer
/// from 3 options. 20 questions in 45 seconds. 14+ correct = win.
class MathSprintGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const MathSprintGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<MathSprintGame> createState() => _MathSprintGameState();
}

class _MathSprintGameState extends State<MathSprintGame>
    with SingleTickerProviderStateMixin {
  static const _totalQuestions = 20;
  static const _winThreshold = 14;
  static const _timeLimit = 45;

  final _rnd = Random();
  int _correct = 0;
  int _answered = 0;
  int _timeLeft = _timeLimit;
  bool _ended = false;
  bool _showResult = false;
  bool _lastCorrect = false;

  late _MathQuestion _question;
  late AnimationController _flashCtrl;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _flashCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _generateQuestion();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _flashCtrl.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_ended) {
        t.cancel();
        return;
      }
      if (_timeLeft <= 1) {
        t.cancel();
        _endGame(_correct >= _winThreshold);
        return;
      }
      if (mounted) setState(() => _timeLeft--);
    });
  }

  void _generateQuestion() {
    final ops = ['+', '-', '×'];
    final op = ops[_rnd.nextInt(ops.length)];
    int a, b, answer;
    switch (op) {
      case '+':
        a = _rnd.nextInt(20) + 1;
        b = _rnd.nextInt(20) + 1;
        answer = a + b;
      case '-':
        a = _rnd.nextInt(20) + 5;
        b = _rnd.nextInt(a) + 1;
        answer = a - b;
      default: // ×
        a = _rnd.nextInt(9) + 1;
        b = _rnd.nextInt(9) + 1;
        answer = a * b;
    }
    final choices = _makeChoices(answer, op);
    setState(() {
      _question = _MathQuestion(
        a: a,
        b: b,
        op: op,
        answer: answer,
        choices: choices,
      );
      _showResult = false;
    });
  }

  List<int> _makeChoices(int correct, String op) {
    final set = <int>{correct};
    while (set.length < 3) {
      final offset = _rnd.nextInt(8) - 4;
      final v = correct + offset;
      if (v != correct && v > 0) set.add(v);
    }
    final list = set.toList()..shuffle(_rnd);
    return list;
  }

  void _onChoice(int value) {
    if (_showResult || _ended) return;
    final right = value == _question.answer;
    if (right) _correct++;
    _answered++;
    setState(() {
      _showResult = true;
      _lastCorrect = right;
    });
    _flashCtrl.forward(from: 0);

    if (_answered >= _totalQuestions) {
      Future.delayed(
        const Duration(milliseconds: 700),
        () => _endGame(_correct >= _winThreshold),
      );
      return;
    }
    Future.delayed(const Duration(milliseconds: 600), _generateQuestion);
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    _timer?.cancel();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.waifu.primaryColor;
    final progress = _answered / _totalQuestions;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        children: [
          // ── Stats bar ──────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '✅ $_correct  ❌ ${_answered - _correct}',
                style: GoogleFonts.nunito(
                  color: Colors.white70,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              Text(
                '$_answered/$_totalQuestions',
                style: GoogleFonts.nunito(color: Colors.white54, fontSize: 14),
              ),
              Text(
                '⏱ $_timeLeft s',
                style: GoogleFonts.nunito(
                  color: _timeLeft <= 10 ? Colors.redAccent : Colors.white70,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 8),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),

          const SizedBox(height: 24),

          // ── Question ──────────────────────────────────────────────
          AnimatedBuilder(
                animation: _flashCtrl,
                builder: (_, child) {
                  final flashColor = _showResult
                      ? (_lastCorrect
                            ? Colors.greenAccent.withValues(
                                alpha: _flashCtrl.value * 0.25,
                              )
                            : Colors.redAccent.withValues(
                                alpha: _flashCtrl.value * 0.25,
                              ))
                      : Colors.transparent;
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 28,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: flashColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: color.withValues(alpha: 0.4),
                        width: 2,
                      ),
                      gradient: LinearGradient(
                        colors: [
                          color.withValues(alpha: 0.08),
                          Colors.transparent,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: child,
                  );
                },
                child: Text(
                  '${_question.a}  ${_question.op}  ${_question.b}  =  ?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.pacifico(
                    color: color,
                    fontSize: 34,
                    shadows: [
                      Shadow(
                        color: color.withValues(alpha: 0.4),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                ),
              )
              .animate(key: ValueKey(_answered))
              .slideY(begin: 0.1, end: 0, duration: 200.ms)
              .fadeIn(duration: 200.ms),

          const SizedBox(height: 28),

          // ── Choices ───────────────────────────────────────────────
          ...List.generate(_question.choices.length, (i) {
            final v = _question.choices[i];
            final isCorrect = _showResult && v == _question.answer;
            final isWrong = _showResult && v != _question.answer;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: () => _onChoice(v),
                child: AnimatedContainer(
                  duration: 200.ms,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: isCorrect
                        ? Colors.greenAccent.withValues(alpha: 0.2)
                        : isWrong
                        ? Colors.redAccent.withValues(alpha: 0.1)
                        : color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isCorrect
                          ? Colors.greenAccent
                          : isWrong
                          ? Colors.redAccent.withValues(alpha: 0.5)
                          : color.withValues(alpha: 0.5),
                      width: isCorrect ? 2.5 : 1.5,
                    ),
                    boxShadow: isCorrect
                        ? [
                            BoxShadow(
                              color: Colors.greenAccent.withValues(alpha: 0.3),
                              blurRadius: 12,
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    '$v',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      color: isCorrect ? Colors.greenAccent : Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            );
          }),

          const Spacer(),

          Text(
            'Get $_winThreshold/$_totalQuestions correct to win',
            style: GoogleFonts.nunito(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _MathQuestion {
  final int a, b, answer;
  final String op;
  final List<int> choices;

  const _MathQuestion({
    required this.a,
    required this.b,
    required this.op,
    required this.answer,
    required this.choices,
  });
}

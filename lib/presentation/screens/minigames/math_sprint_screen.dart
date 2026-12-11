import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';

/// Math Sprint — quick kawaii-themed arithmetic. Choose the correct answer
/// from 3 options. Questions grow harder as the sprint progresses.
class MathSprintGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const MathSprintGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<MathSprintGame> createState() => _MathSprintGameState();
}

class _MathSprintGameState extends State<MathSprintGame>
    with SingleTickerProviderStateMixin {
  static const _totalQuestions = 20;

  // Difficulty scaling (ronda 2): easy amable (11/20 en 62 s, rangos <=15,
  // × solo en el último tercio, distractores ±4-10); normal = easy anterior;
  // hard = normal anterior.
  int get _winThreshold => switch (widget.difficulty) {
    Difficulty.easy => 11,
    Difficulty.normal => 13,
    Difficulty.hard => 15,
  };
  int get _timeLimit => switch (widget.difficulty) {
    Difficulty.easy => 62,
    Difficulty.normal => 50,
    Difficulty.hard => 45,
  };

  /// Escalation stage 0→2 across the sprint, derived from answered count.
  int get _stage => (_answered * 3 ~/ _totalQuestions).clamp(0, 2);

  /// Stage from which × questions appear (easy: last third only).
  int get _mulFromStage => switch (widget.difficulty) {
    Difficulty.easy => 2,
    Difficulty.normal => 1,
    Difficulty.hard => 0,
  };

  int get _addMax => switch (widget.difficulty) {
    Difficulty.easy => const [10, 13, 15][_stage],
    Difficulty.normal => const [10, 15, 20][_stage],
    Difficulty.hard => const [20, 25, 30][_stage],
  };
  int get _subMax => switch (widget.difficulty) {
    Difficulty.easy => const [10, 13, 15][_stage],
    Difficulty.normal => const [10, 15, 20][_stage],
    Difficulty.hard => const [20, 30, 40][_stage],
  };
  int get _mulMax => switch (widget.difficulty) {
    Difficulty.easy => const [3, 4, 5][_stage],
    Difficulty.normal => const [5, 7, 9][_stage],
    Difficulty.hard => const [9, 10, 12][_stage],
  };

  final _rnd = Random();
  int _correct = 0;
  int _answered = 0;
  // Racha de aciertos/fallos seguidos (reacciones + bonus de tiempo).
  int _streak = 0;
  int _wrongStreak = 0;
  // "+2s" junto al timer tras un bonus; se limpia al responder la siguiente.
  String _bonusLabel = '';
  // Countdown lives in a notifier so each tick rebuilds only the timer
  // text, not the whole screen.
  final ValueNotifier<int> _timeLeft = ValueNotifier<int>(45);
  bool _ended = false;
  bool _showResult = false;
  bool _lastCorrect = false;

  late _MathQuestion _question;
  late AnimationController _flashCtrl;
  Timer? _timer;
  Timer? _pendingTimer;

  @override
  void initState() {
    super.initState();
    _timeLeft.value = _timeLimit;
    _flashCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _generateQuestion();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pendingTimer?.cancel();
    _flashCtrl.dispose();
    _timeLeft.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_ended) {
        t.cancel();
        return;
      }
      if (!mounted) return;
      if (_timeLeft.value <= 1) {
        t.cancel();
        _endGame(_correct >= _winThreshold);
        return;
      }
      _timeLeft.value--;
    });
  }

  /// Single cancellable delayed transition (next question / end of game).
  void _schedule(Duration delay, VoidCallback action) {
    _pendingTimer?.cancel();
    _pendingTimer = Timer(delay, () {
      if (!mounted || _ended) return;
      action();
    });
  }

  void _generateQuestion() {
    if (_ended) return;
    final ops = _stage < _mulFromStage
        ? const ['+', '-']
        : const ['+', '-', '×'];
    final op = ops[_rnd.nextInt(ops.length)];
    int a, b, answer;
    switch (op) {
      case '+':
        a = _rnd.nextInt(_addMax) + 1;
        b = _rnd.nextInt(_addMax) + 1;
        answer = a + b;
      case '-':
        a = _rnd.nextInt(_subMax) + 1;
        b = _rnd.nextInt(a) + 1;
        answer = a - b;
      default: // ×
        a = _rnd.nextInt(_mulMax) + 2;
        b = _rnd.nextInt(_mulMax) + 2;
        answer = a * b;
    }
    _question = _MathQuestion(
      a: a,
      b: b,
      op: op,
      answer: answer,
      choices: _makeChoices(answer),
    );
    if (mounted) setState(() => _showResult = false);
  }

  List<int> _makeChoices(int correct) {
    // Distractor distance band per difficulty; expanded if needed so the
    // choice set always has 3 distinct, non-negative values.
    final (minDelta, maxDelta) = switch (widget.difficulty) {
      Difficulty.easy => (4, 10),
      Difficulty.normal => (3, 8),
      Difficulty.hard => (1, 4),
    };
    final deltas = List.generate(maxDelta - minDelta + 1, (i) => minDelta + i)
      ..shuffle(_rnd);
    final candidates = <int>[];
    void tryAdd(int v) {
      if (v >= 0 && v != correct && !candidates.contains(v)) candidates.add(v);
    }

    for (final d in deltas) {
      final signs = [1, -1]..shuffle(_rnd);
      for (final s in signs) {
        tryAdd(correct + s * d);
      }
      if (candidates.length >= 2) break;
    }
    var extra = maxDelta + 1;
    while (candidates.length < 2) {
      tryAdd(correct + extra);
      tryAdd(correct - extra);
      extra++;
    }
    final list = [correct, ...candidates.take(2)]..shuffle(_rnd);
    return list;
  }

  void _onChoice(int value) {
    // Guard a prueba de robo de respuesta: tras responder (_showResult) o
    // tras expirar el tiempo (_ended, puesto síncrono por _endGame antes de
    // cancelar _pendingTimer) ningún tap cuenta, y _schedule/_generateQuestion
    // también cortan con _ended. El flash de resultado nunca puede puntuar.
    if (_showResult || _ended) return;
    // El "+2s" anterior se limpia al responder; si esta respuesta otorga
    // uno nuevo se vuelve a poner abajo.
    _bonusLabel = '';
    final right = value == _question.answer;
    if (right) {
      _correct++;
      _streak++;
      _wrongStreak = 0;
      AppHaptics.light();
      // Bonus de racha (normal/hard): cada 3 aciertos seguidos, +2 s con
      // tope en el límite inicial. Solo se anuncia lo ganado de verdad.
      if (widget.difficulty != Difficulty.easy && _streak % 3 == 0) {
        final before = _timeLeft.value;
        final after = min(before + 2, _timeLimit);
        if (after > before) {
          _bonusLabel = '+${after - before}s';
          _timeLeft.value = after;
        }
      }
      // Racha de 3 o a un acierto de llegar al umbral de victoria.
      if (_streak == 3 || _correct == _winThreshold - 1) {
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      }
    } else {
      _streak = 0;
      _wrongStreak++;
      AppHaptics.medium();
      if (_wrongStreak == 2) {
        widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
      }
    }
    _answered++;
    setState(() {
      _showResult = true;
      _lastCorrect = right;
    });
    _flashCtrl.forward(from: 0);

    if (_answered >= _totalQuestions) {
      _schedule(
        const Duration(milliseconds: 600),
        () => _endGame(_correct >= _winThreshold),
      );
      return;
    }
    _schedule(const Duration(milliseconds: 450), _generateQuestion);
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    _timer?.cancel();
    // Note: _pendingTimer is replaced here; a pending next-question timer
    // (e.g. when time expired mid-reveal) is cancelled by _schedule.
    _pendingTimer?.cancel();
    _pendingTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;
    final progress = _answered / _totalQuestions;
    final lowTimeThreshold = (_timeLimit * 0.2).ceil();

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
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              Text(
                '$_answered/$_totalQuestions',
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textLight,
                  fontSize: 14,
                ),
              ),
              ValueListenableBuilder<int>(
                valueListenable: _timeLeft,
                builder: (_, timeLeft, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '⏱ $timeLeft s',
                      style: GoogleFonts.plusJakartaSans(
                        color: timeLeft <= lowTimeThreshold
                            ? AppColors.danger
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    if (_bonusLabel.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Text(
                        _bonusLabel,
                        style: GoogleFonts.plusJakartaSans(
                          color: AppColors.success,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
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
              backgroundColor: AppColors.surfaceRaised,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),

          const SizedBox(height: 14),

          // ── Question ──────────────────────────────────────────────
          AnimatedBuilder(
                animation: _flashCtrl,
                builder: (_, child) {
                  final flashColor = _showResult
                      ? (_lastCorrect
                            ? AppColors.success.withValues(
                                alpha: _flashCtrl.value * 0.25,
                              )
                            : AppColors.danger.withValues(
                                alpha: _flashCtrl.value * 0.25,
                              ))
                      : Colors.transparent;
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: flashColor == Colors.transparent
                          ? color.withValues(alpha: 0.08)
                          : flashColor,
                      borderRadius: BorderRadius.circular(AppColors.radiusXl),
                    ),
                    child: child,
                  );
                },
                child: Text(
                  '${_question.a}  ${_question.op}  ${_question.b}  =  ?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    color: color,
                    fontSize: 34,
                  ),
                ),
              )
              .animate(key: ValueKey(_answered))
              .slideY(begin: 0.1, end: 0, duration: 200.ms)
              .fadeIn(duration: 200.ms),

          const SizedBox(height: 18),

          // ── Choices ───────────────────────────────────────────────
          // Flexible + scrollable: at large text scales the choices take
          // more room than the column has; scrolling keeps every choice
          // reachable instead of overflowing (the old Spacer absorbed slack
          // only until the fixed content itself exceeded the height).
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: List.generate(_question.choices.length, (i) {
                  final v = _question.choices[i];
                  final isCorrect = _showResult && v == _question.answer;
                  final isWrong = _showResult && v != _question.answer;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GestureDetector(
                      onTap: () => _onChoice(v),
                      child: AnimatedContainer(
                        duration: 200.ms,
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: isCorrect
                              ? AppColors.success.withValues(alpha: 0.2)
                              : isWrong
                              ? AppColors.danger.withValues(alpha: 0.1)
                              : color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(
                            AppColors.radiusMd,
                          ),
                        ),
                        child: Text(
                          '$v',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            color: isCorrect ? AppColors.success : Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          Text(
            l10n.mg2_mathGetCorrectToWin(_winThreshold, _totalQuestions),
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textLight,
              fontSize: 12,
            ),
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

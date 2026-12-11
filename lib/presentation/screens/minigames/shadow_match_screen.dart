import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';

/// Shadow Match 🌑
/// A "hidden" emoji is shown heavily blurred/dimmed. Pick the correct emoji from 4 options.
/// Rounds, time per round and the winning score scale with [Difficulty].
class ShadowMatchGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const ShadowMatchGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<ShadowMatchGame> createState() => _ShadowMatchGameState();
}

class _ShadowMatchGameState extends State<ShadowMatchGame> {
  // Recalibración con desplazamiento: normal = easy anterior,
  // hard = normal anterior. El easy nuevo baja el blur a 3.2 y sube a
  // 8 s por ronda; el umbral de victoria (3 de 5) se mantiene.
  int get _rounds => switch (widget.difficulty) {
    Difficulty.easy => 5,
    Difficulty.normal => 5,
    Difficulty.hard => 6,
  };
  static const _options = 4;
  int get _roundDuration => switch (widget.difficulty) {
    Difficulty.easy => 8,
    Difficulty.normal => 6,
    Difficulty.hard => 6,
  };
  int get _winScore => switch (widget.difficulty) {
    Difficulty.easy => 3,
    Difficulty.normal => 3,
    Difficulty.hard => 5,
  };
  double get _baseBlurSigma => switch (widget.difficulty) {
    Difficulty.easy => 3.2,
    Difficulty.normal => 4.2,
    Difficulty.hard => 5.0,
  };

  /// El desenfoque crece ligeramente por ronda (sin pasar de 6.75).
  double get _blurSigma => min(6.75, _baseBlurSigma + _round * 0.15);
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

  // Pares con silueta casi idéntica bajo desenfoque (el juego se
  // resuelve por forma: el color va anulado al 10%). Nunca aparecen
  // como opción rival de la respuesta: a igual blur serían
  // indistinguibles y la ronda dependería de la suerte, no del ojo.
  static const _confusableWith = {
    '🌸': {'🌺'}, // dos flores
    '🌺': {'🌸'},
    '🎈': {'🍭'}, // círculo sobre un palito en ambos casos
    '🍭': {'🎈'},
    '⭐': {'💫'},
    '💫': {'⭐'},
    '🐱': {'🐰'}, // caritas con orejas
    '🐰': {'🐱'},
  };

  int _round = 0;
  int _score = 0;
  // Aciertos y fallos seguidos: disparan las reacciones de diálogo.
  int _streak = 0;
  int _wrongStreak = 0;
  int _timeLeft = 6;
  late String _answer;
  late List<String> _choices;
  String? _selected;
  bool _roundDone = false;
  bool _ended = false;
  bool _revealed = false;
  Timer? _timer;
  final _rnd = Random();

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
    if (_ended) return;
    if (_round >= _rounds) {
      _end();
      return;
    }
    _timer?.cancel();
    final pool = List<String>.from(_pool)..shuffle(_rnd);
    _answer = pool[0];
    // Distractores sin silueta confusable con la respuesta (ver
    // _confusableWith); la respuesta siempre está entre las opciones.
    final lookalikes = _confusableWith[_answer] ?? const <String>{};
    final distractors = pool
        .skip(1)
        .where((e) => !lookalikes.contains(e))
        .take(_options - 1)
        .toList();
    _choices = [_answer, ...distractors]..shuffle(_rnd);
    _selected = null;
    _roundDone = false;
    _revealed = false;
    _timeLeft = _roundDuration;
    if (mounted) setState(() {});
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _ended || _roundDone) {
        t.cancel();
        return;
      }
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
    if (correct) {
      _score++;
      _streak++;
      _wrongStreak = 0;
      AppHaptics.light();
    } else {
      _wrongStreak++;
      _streak = 0;
      AppHaptics.medium();
    }
    // Reacciones en hitos (el shell pone throttle). En la última
    // ronda el resultado ya es inminente: manda el fin de partida.
    if (_round < _rounds - 1) {
      if (correct && (_streak >= 3 || _score == _winScore - 1)) {
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      } else if (!correct && _wrongStreak >= 2) {
        widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
      }
    }
    setState(() {
      _selected = choice;
      _roundDone = true;
      _revealed = true;
    });
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted || _ended) return;
      _round++;
      _nextRound();
    });
  }

  void _end() {
    if (_ended) return;
    _ended = true;
    _timer?.cancel();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) widget.onGameEnd(_score >= _winScore);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _SChip(
                label: l10n.roundOf(_round + 1, _rounds),
                color: AppColors.textSecondary,
              ),
              _SChip(label: '⭐ $_score', color: color),
              _SChip(
                label: '⏱ ${l10n.mg3_secondsCount(_timeLeft)}',
                color: AppColors.textSecondary,
              ),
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
                ),
                child: Center(
                  child: _revealed
                      ? Text(_answer, style: const TextStyle(fontSize: 88))
                      : ImageFiltered(
                          imageFilter: ui.ImageFilter.blur(
                            sigmaX: _blurSigma,
                            sigmaY: _blurSigma,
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
                ? (_selected == _answer
                      ? '✅ ${l10n.mg3_correct}'
                      : '❌  ${l10n.mg3_itWasEmoji(_answer)}')
                // Teatro de hard: la última ronda se anuncia, sin
                // cambiar mecánica ni tiempos.
                : widget.difficulty == Difficulty.hard && _round == _rounds - 1
                ? '⭐ ${l10n.mg3_shadowFinalRound}'
                : l10n.mg3_shadowWhichEmoji,
            style: GoogleFonts.plusJakartaSans(
              color: _revealed
                  ? (_selected == _answer
                        ? AppColors.success
                        : AppColors.danger)
                  : AppColors.textSecondary,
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
                          ? AppColors.success.withValues(alpha: 0.25)
                          : isWrong
                          ? AppColors.danger.withValues(alpha: 0.25)
                          : color.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(16),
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
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

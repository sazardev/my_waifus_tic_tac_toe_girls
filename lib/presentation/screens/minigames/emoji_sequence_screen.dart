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

/// Emoji Sequence — a row of emojis is shown, then hidden.
/// The player taps "Yes" or "No" for each quiz emoji: "Was this in the
/// sequence?" Win [_roundsToWin] rounds to win the game.
class EmojiSequenceGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const EmojiSequenceGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<EmojiSequenceGame> createState() => _EmojiSequenceGameState();
}

enum _Phase { showing, questioning, result }

class _EmojiSequenceGameState extends State<EmojiSequenceGame> {
  static const _roundsToWin = 4;

  // Difficulty scaling (ronda 2): easy amable (necesita 4/8, 3.8 s de
  // muestra, 5 fallos de ronda); normal = easy anterior; hard = normal
  // anterior.
  int get _baseSeqLen => switch (widget.difficulty) {
    Difficulty.easy => 5,
    Difficulty.normal => 5,
    Difficulty.hard => 6,
  };
  int get _quizLen => switch (widget.difficulty) {
    Difficulty.easy => 8,
    Difficulty.normal => 8,
    Difficulty.hard => 8,
  };
  int get _winPerRound => switch (widget.difficulty) {
    Difficulty.easy => 4,
    Difficulty.normal => 5,
    Difficulty.hard => 6,
  };
  int get _maxRoundFails => switch (widget.difficulty) {
    Difficulty.easy => 5,
    Difficulty.normal => 4,
    Difficulty.hard => 3,
  };
  Duration get _baseShowDuration => switch (widget.difficulty) {
    Difficulty.easy => const Duration(milliseconds: 3800),
    Difficulty.normal => const Duration(milliseconds: 3300),
    Difficulty.hard => const Duration(milliseconds: 3000),
  };

  /// Show time grows slightly with sequence length (+300 ms per extra emoji).
  Duration _showDurationFor(int seqLen) =>
      _baseShowDuration + Duration(milliseconds: 300 * (seqLen - _baseSeqLen));

  // Pool recortado (justicia): fuera los casi-duplicados que hacían
  // ambiguas las preguntas Sí/No a tamaño pequeño — 💮 (≈ 🌸),
  // 💝/💗/💓 (≈ 💖) y 💫 (≈ ⭐).
  static const _pool = [
    '🌸',
    '🌺',
    '🌷',
    '🌹',
    '🌼',
    '🌻',
    '💐',
    '🍓',
    '🍒',
    '🍑',
    '🫐',
    '🍀',
    '🌈',
    '⭐',
    '🎀',
    '🎁',
    '🎈',
    '🎵',
    '💖',
    '🐱',
    '🐰',
    '🐼',
    '🦋',
    '🌙',
    '☀️',
    '❄️',
    '🔮',
  ];

  /// Grupos visualmente parecidos: un «No» de quiz nunca sale de un grupo
  /// presente en la secuencia (p. ej. secuencia con 🌸 → jamás se pregunta
  /// por 🌺, que el jugador podría confundir con «la flor rosa que vi»).
  static const _confusableGroups = [
    {'🌸', '🌺', '🌷', '🌹', '🌼', '🌻', '💐'},
    {'🍓', '🍒', '🍑', '🫐'},
  ];

  static bool _areConfusable(String a, String b) {
    for (final group in _confusableGroups) {
      if (group.contains(a) && group.contains(b)) return true;
    }
    return false;
  }

  final _rnd = Random();
  int _roundsWon = 0;
  int _roundFails = 0;
  int _roundIndex = 0;
  int _quizIdx = 0;
  int _roundCorrect = 0;
  // Respuestas seguidas acertadas/falladas (reacciones de la waifu).
  int _correctStreak = 0;
  int _wrongStreak = 0;
  bool _ended = false;
  bool _answerLocked = false;
  _Phase _phase = _Phase.showing;

  late List<String> _sequence; // emojis in the shown row
  late List<String> _quizEmojis; // emojis to ask about
  late List<bool> _quizAnswers; // true = was in sequence
  String _feedbackText = '';
  bool _lastAnswerCorrect = false;

  Timer? _showTimer;
  Timer? _pendingTimer;

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  @override
  void dispose() {
    _showTimer?.cancel();
    _pendingTimer?.cancel();
    super.dispose();
  }

  /// Single cancellable delayed transition (next question/round/end).
  void _schedule(Duration delay, VoidCallback action) {
    _pendingTimer?.cancel();
    _pendingTimer = Timer(delay, () {
      if (!mounted) return;
      action();
    });
  }

  void _startRound() {
    // Escalation: from the 3rd round on, one extra emoji to memorise.
    final seqLen = _baseSeqLen + (_roundIndex >= 2 ? 1 : 0);
    _roundIndex++;

    final shuffled = List<String>.from(_pool)..shuffle(_rnd);
    _sequence = shuffled.sublist(0, seqLen);

    // Half the quiz emojis come from the sequence, half do not. Los «No»
    // evitan parecidos a algún emoji de la secuencia (pregunta injusta);
    // si el filtro dejara pocos, se rellena con el resto del pool.
    final yesCount = _quizLen ~/ 2;
    final noCount = _quizLen - yesCount;
    final notInSeqPool = shuffled.skip(seqLen).toList();
    final fairNotInSeq = notInSeqPool
        .where((e) => !_sequence.any((s) => _areConfusable(e, s)))
        .toList();
    final notInSeq = [
      ...fairNotInSeq,
      ...notInSeqPool.where((e) => !fairNotInSeq.contains(e)),
    ].take(noCount).toList();
    final inSeq = List<String>.from(_sequence)..shuffle(_rnd);
    final q = [...inSeq.take(yesCount), ...notInSeq]..shuffle(_rnd);
    _quizEmojis = q;
    _quizAnswers = _quizEmojis.map((e) => _sequence.contains(e)).toList();

    _quizIdx = 0;
    _roundCorrect = 0;
    _answerLocked = false;
    _feedbackText = '';
    if (mounted) setState(() => _phase = _Phase.showing);

    _showTimer?.cancel();
    _showTimer = Timer(_showDurationFor(seqLen), () {
      if (!mounted || _ended) return;
      setState(() => _phase = _Phase.questioning);
    });
  }

  void _onAnswer(AppLocalizations l10n, bool playerSaysYes) {
    if (_phase != _Phase.questioning || _ended || _answerLocked) return;
    _answerLocked = true;
    final correct = playerSaysYes == _quizAnswers[_quizIdx];
    if (correct) {
      _roundCorrect++;
      _correctStreak++;
      _wrongStreak = 0;
      AppHaptics.light();
      if (_correctStreak == 3) {
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      }
    } else {
      _correctStreak = 0;
      _wrongStreak++;
      AppHaptics.medium();
      if (_wrongStreak == 3) {
        widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
      }
    }
    setState(() {
      _lastAnswerCorrect = correct;
      _feedbackText = correct ? '✨' : '💔';
    });
    _schedule(const Duration(milliseconds: 400), () {
      if (_ended) return;
      _quizIdx++;
      if (_quizIdx >= _quizLen) {
        _finishRound(l10n);
      } else {
        _answerLocked = false;
        setState(() => _feedbackText = '');
      }
    });
  }

  void _finishRound(AppLocalizations l10n) {
    final won = _roundCorrect >= _winPerRound;
    if (won) {
      _roundsWon++;
      // A una ronda de ganar la partida (la ronda final la anuncia el shell).
      if (_roundsWon == _roundsToWin - 1) {
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      }
    } else {
      _roundFails++;
    }
    setState(() {
      _feedbackText = won
          ? '✨ ${l10n.mg2_emojiRoundWin(_roundCorrect, _quizLen)}'
          : '💔 ${l10n.mg2_emojiRoundMissed(_roundCorrect, _quizLen)}';
      _phase = _Phase.result;
    });
    if (won && _roundsWon >= _roundsToWin) {
      _schedule(const Duration(milliseconds: 800), () => _endGame(true));
      return;
    }
    if (!won && _roundFails >= _maxRoundFails) {
      _schedule(const Duration(milliseconds: 800), () => _endGame(false));
      return;
    }
    _schedule(const Duration(milliseconds: 800), () {
      if (_ended) return;
      _startRound();
    });
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    _showTimer?.cancel();
    _schedule(const Duration(milliseconds: 300), () => widget.onGameEnd(won));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        children: [
          // ── Round progress ─────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: List.generate(
                  _roundsToWin,
                  (i) => Container(
                    width: 32,
                    height: 8,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: i < _roundsWon ? color : AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  ...List.generate(
                    _maxRoundFails,
                    (i) => Icon(
                      i < _roundFails ? Icons.favorite_border : Icons.favorite,
                      color: i < _roundFails
                          ? AppColors.textLight
                          : AppColors.danger,
                      size: 18,
                    ),
                  ),
                  if (_phase == _Phase.questioning) ...[
                    const SizedBox(width: 8),
                    Text(
                      '${_quizIdx + 1} / $_quizLen',
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textLight,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 16),

          // ── SHOWING phase ──────────────────────────────────────────
          if (_phase == _Phase.showing) ...[
            Text(
              l10n.mg2_emojiRemember,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                color: color,
                fontSize: 18,
              ),
            ).animate().fadeIn(duration: 300.ms),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: _sequence
                  .map(
                    (e) => Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(AppColors.radiusMd),
                      ),
                      child: Center(
                        child: Text(e, style: const TextStyle(fontSize: 30)),
                      ),
                    ),
                  )
                  .toList(),
            ).animate().fadeIn(duration: 300.ms),
          ],

          // ── QUESTIONING phase ─────────────────────────────────────
          if (_phase == _Phase.questioning) ...[
            Text(
              l10n.mg2_emojiWasInSequence,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                color: color,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 20),
            // Big emoji question
            AnimatedSwitcher(
              duration: 300.ms,
              child: Container(
                key: ValueKey(_quizIdx),
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppColors.radiusLg),
                ),
                child: Center(
                  child: Text(
                    _quizEmojis[_quizIdx],
                    style: const TextStyle(fontSize: 44),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_feedbackText.isNotEmpty)
              Text(
                _feedbackText,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  color: _lastAnswerCorrect
                      ? AppColors.success
                      : AppColors.danger,
                  fontSize: 20,
                ),
              ).animate().fadeIn(duration: 200.ms)
            else
              const SizedBox(height: 28),
            const SizedBox(height: 20),
            // Yes / No buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _AnswerButton(
                  label: '✅  ${l10n.mg2_emojiYes}',
                  color: AppColors.success,
                  onTap: () => _onAnswer(l10n, true),
                ),
                _AnswerButton(
                  label: '❌  ${l10n.mg2_emojiNo}',
                  color: AppColors.danger,
                  onTap: () => _onAnswer(l10n, false),
                ),
              ],
            ),
          ],

          // ── RESULT phase ──────────────────────────────────────────
          if (_phase == _Phase.result) ...[
            const Spacer(),
            Text(
              _feedbackText,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                color: _feedbackText.startsWith('✨')
                    ? AppColors.success
                    : AppColors.danger,
                fontSize: 20,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(duration: 300.ms),
            const Spacer(),
          ],

          const Spacer(),
          Text(
            l10n.mg2_emojiWinHint(_roundsToWin, _winPerRound, _quizLen),
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textLight,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _AnswerButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  State<_AnswerButton> createState() => _AnswerButtonState();
}

class _AnswerButtonState extends State<_AnswerButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: 140,
          height: 60,
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppColors.radiusMd),
          ),
          child: Center(
            child: Text(
              widget.label,
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textOnDark,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

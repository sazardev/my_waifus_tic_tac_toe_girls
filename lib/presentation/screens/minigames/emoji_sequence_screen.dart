import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

/// Emoji Sequence — a row of 5 emojis is shown for 3 seconds, then hidden.
/// The player taps "Yes" or "No" for each of 8 emojis: "Was this in the sequence?"
/// 6+ correct out of 8 = round win. Win 4 rounds = game win.
class EmojiSequenceGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const EmojiSequenceGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<EmojiSequenceGame> createState() => _EmojiSequenceGameState();
}

enum _Phase { showing, questioning, result }

class _EmojiSequenceGameState extends State<EmojiSequenceGame> {
  static const _seqLen = 5; // shown emojis
  static const _quizLen = 8; // questions per round
  static const _winPerRound = 6; // correct answers needed
  static const _roundsToWin = 4;
  static const _showDuration = Duration(seconds: 3);

  static const _pool = [
    '🌸',
    '💮',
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
    '💫',
    '🎀',
    '🎁',
    '🎈',
    '🎵',
    '💖',
    '💝',
    '💗',
    '💓',
    '🐱',
    '🐰',
    '🐼',
    '🦋',
    '🌙',
    '☀️',
    '❄️',
    '🔮',
  ];

  final _rnd = Random();
  int _roundsWon = 0;
  int _quizIdx = 0;
  int _roundCorrect = 0;
  bool _ended = false;
  _Phase _phase = _Phase.showing;

  late List<String> _sequence; // emojis in the shown row
  late List<String> _quizEmojis; // 8 emojis to ask about
  late List<bool> _quizAnswers; // true = was in sequence
  String _feedbackText = '';
  bool _lastAnswerCorrect = false;

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  void _startRound() {
    final shuffled = List<String>.from(_pool)..shuffle(_rnd);
    _sequence = shuffled.sublist(0, _seqLen);

    // Build 8 quiz emojis: 4 from sequence, 4 not
    final notInSeq = shuffled.sublist(_seqLen).take(4).toList();
    final inSeq = List<String>.from(_sequence)..shuffle(_rnd);
    final q = [...inSeq.take(4), ...notInSeq]..shuffle(_rnd);
    _quizEmojis = q;
    _quizAnswers = _quizEmojis.map((e) => _sequence.contains(e)).toList();

    _quizIdx = 0;
    _roundCorrect = 0;
    _feedbackText = '';
    setState(() => _phase = _Phase.showing);

    Timer(_showDuration, () {
      if (!mounted) return;
      setState(() => _phase = _Phase.questioning);
    });
  }

  void _onAnswer(bool playerSaysYes) {
    if (_phase != _Phase.questioning || _ended) return;
    final correct = playerSaysYes == _quizAnswers[_quizIdx];
    if (correct) _roundCorrect++;
    setState(() {
      _lastAnswerCorrect = correct;
      _feedbackText = correct ? '✨' : '💔';
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _quizIdx++;
      if (_quizIdx >= _quizLen) {
        _finishRound();
      } else {
        setState(() => _feedbackText = '');
      }
    });
  }

  void _finishRound() {
    final won = _roundCorrect >= _winPerRound;
    if (won) _roundsWon++;
    setState(() {
      _feedbackText = won
          ? '✨ $_roundCorrect/$_quizLen — Round win!'
          : '💔 $_roundCorrect/$_quizLen — Missed it!';
      _phase = _Phase.result;
    });
    if (won && _roundsWon >= _roundsToWin) {
      Future.delayed(const Duration(milliseconds: 1200), () => _endGame(true));
      return;
    }
    if (!won && (_roundsToWin - _roundsWon) > (_roundsToWin - 1)) {
      // ran out of winning possibilities (simple check: 2 more fails can't win)
    }
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      _startRound();
    });
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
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
                      color: i < _roundsWon ? color : Colors.white12,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: i < _roundsWon
                          ? [
                              BoxShadow(
                                color: color.withValues(alpha: 0.5),
                                blurRadius: 6,
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
              ),
              if (_phase == _Phase.questioning)
                Text(
                  '${_quizIdx + 1} / $_quizLen',
                  style: GoogleFonts.nunito(
                    color: Colors.white54,
                    fontSize: 14,
                  ),
                ),
            ],
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 16),

          // ── SHOWING phase ──────────────────────────────────────────
          if (_phase == _Phase.showing) ...[
            Text(
              'Remember these emojis!',
              style: GoogleFonts.pacifico(color: color, fontSize: 18),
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
                        color: color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: color, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.4),
                            blurRadius: 12,
                          ),
                        ],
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
              'Was this in the sequence?',
              style: GoogleFonts.pacifico(color: color, fontSize: 17),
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
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color, width: 2),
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
                style: GoogleFonts.pacifico(
                  color: _lastAnswerCorrect
                      ? Colors.greenAccent
                      : Colors.redAccent,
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
                  label: '✅  Yes!',
                  color: Colors.greenAccent,
                  onTap: () => _onAnswer(true),
                ),
                _AnswerButton(
                  label: '❌  No',
                  color: Colors.redAccent,
                  onTap: () => _onAnswer(false),
                ),
              ],
            ),
          ],

          // ── RESULT phase ──────────────────────────────────────────
          if (_phase == _Phase.result) ...[
            const Spacer(),
            Text(
              _feedbackText,
              style: GoogleFonts.pacifico(
                color: _feedbackText.startsWith('✨')
                    ? Colors.greenAccent
                    : Colors.redAccent,
                fontSize: 20,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(duration: 300.ms),
            const Spacer(),
          ],

          const Spacer(),
          Text(
            'Win $_roundsToWin rounds  •  Need $_winPerRound/$_quizLen per round',
            style: GoogleFonts.nunito(color: Colors.white38, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _AnswerButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _AnswerButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        height: 60,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 2),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 10),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.nunito(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

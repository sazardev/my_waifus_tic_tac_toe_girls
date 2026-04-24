import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

/// Word Scramble — rearrange scrambled letters to spell the correct kawaii word.
/// Win 5 words within 75 seconds.
class WordScrambleGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const WordScrambleGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<WordScrambleGame> createState() => _WordScrambleGameState();
}

class _WordScrambleGameState extends State<WordScrambleGame>
    with TickerProviderStateMixin {
  static const _winTarget = 5;
  static const _timeLimit = 75;

  static const _wordPool = [
    'SAKURA',
    'KAWAII',
    'BLOSSOM',
    'HEART',
    'LOVE',
    'DREAM',
    'STAR',
    'SMILE',
    'SUGAR',
    'PETAL',
    'ANGEL',
    'SWEET',
    'BLOOM',
    'SUNNY',
    'LUCKY',
  ];

  int _wordsWon = 0;
  int _timeLeft = _timeLimit;
  bool _ended = false;

  late List<String> _targetLetters; // correct order
  late List<String> _scrambled; // shuffled pool
  List<String> _picked = []; // player's chosen order
  String _feedback = '';
  bool _showFeedback = false;

  int _wordIndex = 0;
  late AnimationController _shakeCtrl;
  late AnimationController _timerCtrl;
  late AnimationController _glowCtrl;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _timerCtrl =
        AnimationController(
            vsync: this,
            duration: const Duration(seconds: _timeLimit),
          )
          ..addListener(() {
            final left = (_timeLimit * (1 - _timerCtrl.value)).round();
            if (left != _timeLeft && mounted) setState(() => _timeLeft = left);
            if (_timerCtrl.isCompleted && !_ended) _endGame(false);
          })
          ..forward();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _loadWord();
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    _timerCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  void _loadWord() {
    final word = _wordPool[_wordIndex % _wordPool.length];
    _targetLetters = word.split('');
    _scrambled = List<String>.from(_targetLetters)..shuffle(Random());
    // ensure it's actually scrambled
    while (_scrambled.join() == word && _scrambled.length > 1) {
      _scrambled.shuffle(Random());
    }
    _picked = [];
    _showFeedback = false;
    _feedback = '';
    if (mounted) setState(() {});
  }

  void _pickLetter(int idx) {
    if (_showFeedback) return;
    final letter = _scrambled[idx];
    setState(() {
      _picked.add(letter);
      _scrambled[idx] = '';
    });
    if (_picked.length == _targetLetters.length) {
      _checkAnswer();
    }
  }

  void _removeLast() {
    if (_picked.isEmpty || _showFeedback) return;
    final letter = _picked.removeLast();
    // put it back at the first empty slot
    final emptyIdx = _scrambled.indexOf('');
    if (emptyIdx != -1) {
      setState(() => _scrambled[emptyIdx] = letter);
    } else {
      setState(() => _scrambled.add(letter));
    }
  }

  void _checkAnswer() {
    final answer = _picked.join();
    final correct = answer == _targetLetters.join();
    setState(() {
      _feedback = correct ? '✨ Correct!' : '💔 Nope — ${_targetLetters.join()}';
      _showFeedback = true;
    });
    if (correct) {
      _glowCtrl.forward(from: 0);
      _wordsWon++;
      if (_wordsWon >= _winTarget) {
        Future.delayed(const Duration(milliseconds: 900), () => _endGame(true));
        return;
      }
    } else {
      _shakeCtrl.forward(from: 0);
    }
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      _wordIndex++;
      _loadWord();
    });
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    _timerCtrl.stop();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.waifu.primaryColor;
    final remaining = _scrambled.where((l) => l.isNotEmpty).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        children: [
          // ── Progress + timer ───────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: List.generate(
                  _winTarget,
                  (i) => Container(
                    width: 24,
                    height: 8,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: i < _wordsWon ? color : Colors.white12,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: i < _wordsWon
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
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _timeLeft <= 10
                      ? Colors.red.withValues(alpha: 0.3)
                      : Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '⏱ $_timeLeft s',
                  style: GoogleFonts.nunito(
                    color: _timeLeft <= 10 ? Colors.redAccent : Colors.white70,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 20),

          // ── Word hint (blank slots) ────────────────────────────────────
          AnimatedBuilder(
            animation: _shakeCtrl,
            builder: (_, child) {
              final offset = _shakeCtrl.value < 0.5
                  ? Offset(_shakeCtrl.value * 20 - 5, 0)
                  : Offset((1 - _shakeCtrl.value) * -20 + 5, 0);
              return Transform.translate(offset: offset, child: child);
            },
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: List.generate(_targetLetters.length, (i) {
                final filled = i < _picked.length;
                final letter = filled ? _picked[i] : '';
                final isCorrect =
                    _showFeedback && filled && _picked[i] == _targetLetters[i];
                final isWrong =
                    _showFeedback && filled && _picked[i] != _targetLetters[i];
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isCorrect
                        ? Colors.greenAccent.withValues(alpha: 0.25)
                        : isWrong
                        ? Colors.redAccent.withValues(alpha: 0.25)
                        : filled
                        ? color.withValues(alpha: 0.2)
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isCorrect
                          ? Colors.greenAccent
                          : isWrong
                          ? Colors.redAccent
                          : filled
                          ? color
                          : Colors.white24,
                      width: filled ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      letter,
                      style: GoogleFonts.nunito(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 16),

          // ── Feedback ──────────────────────────────────────────────────
          if (_showFeedback)
            Text(
              _feedback,
              style: GoogleFonts.pacifico(
                color: _feedback.startsWith('✨')
                    ? Colors.greenAccent
                    : Colors.redAccent,
                fontSize: 18,
              ),
            ).animate().fadeIn(duration: 200.ms)
          else
            const SizedBox(height: 24),

          const SizedBox(height: 16),

          // ── Letter tiles ─────────────────────────────────────────────
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: List.generate(_scrambled.length, (i) {
              final letter = _scrambled[i];
              final isEmpty = letter.isEmpty;
              return GestureDetector(
                onTap: isEmpty ? null : () => _pickLetter(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 52,
                  height: 58,
                  decoration: BoxDecoration(
                    color: isEmpty
                        ? Colors.transparent
                        : color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isEmpty ? Colors.transparent : color,
                      width: 2,
                    ),
                    boxShadow: isEmpty
                        ? null
                        : [
                            BoxShadow(
                              color: color.withValues(alpha: 0.3),
                              blurRadius: 8,
                            ),
                          ],
                  ),
                  child: Center(
                    child: Text(
                      isEmpty ? '' : letter,
                      style: GoogleFonts.nunito(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 16),

          // ── Backspace + clear ─────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton.icon(
                onPressed: _removeLast,
                icon: const Icon(
                  Icons.backspace_outlined,
                  color: Colors.white54,
                  size: 20,
                ),
                label: Text(
                  'Undo',
                  style: GoogleFonts.nunito(color: Colors.white54),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'Spell ${_targetLetters.length} letters  •  $_wordsWon/$_winTarget words',
                style: GoogleFonts.nunito(color: Colors.white38, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

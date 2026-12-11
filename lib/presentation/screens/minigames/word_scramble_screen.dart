import 'dart:math';
import 'package:flutter/material.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';

/// Word Scramble — rearrange scrambled letters to spell the correct kawaii word.
/// Words to win and the time limit scale with [Difficulty]: easy is a calm
/// 3 short words / 90 s, normal is the former easy, hard is the former
/// normal; words are drawn at random, shortest first.
class WordScrambleGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const WordScrambleGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<WordScrambleGame> createState() => _WordScrambleGameState();
}

class _WordScrambleGameState extends State<WordScrambleGame>
    with TickerProviderStateMixin {
  final _rnd = Random();

  int get _winTarget => switch (widget.difficulty) {
    Difficulty.easy => 3,
    Difficulty.normal => 4,
    Difficulty.hard => 5,
  };
  int get _timeLimit => switch (widget.difficulty) {
    Difficulty.easy => 90,
    Difficulty.normal => 80,
    Difficulty.hard => 70,
  };
  // Word pools per locale, bucketed by word length (shortest first):
  // easy draws only the shortest length, normal the two shortest, hard the
  // full pool. For the Latin pools (4/5/6 letters) this matches the former
  // ≤4 / ≤5 / full filter; for Chinese (2/3/4 hanzi) it keeps the same
  // escalation. Length is String.length (UTF-16 units): BMP hanzi are one
  // unit each, so split('') tiles stay whole characters. Unknown locales
  // fall back to 'en'.
  static const _poolsByLocale = <String, List<String>>{
    // English (original pool, unchanged).
    'en': [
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
      'MOON',
      'PINK',
      'WISH',
      'SNOW',
    ],
    // Español: románticas/comunes, solo A-Z (sin acentos ni ñ); 4/5/6 letras.
    'es': [
      'AMOR',
      'ROSA',
      'LUNA',
      'FLOR',
      'BESO',
      'VIDA',
      'ALMA',
      'NUBE',
      'CIELO',
      'DULCE',
      'PERLA',
      'FUEGO',
      'BRISA',
      'VUELO',
      'LLAMA',
      'GOTAS',
      'PASION',
      'ABRAZO',
      'BRILLO',
      'JARDIN',
      'LLUVIA',
      'VIENTO',
      'TIERNA',
      'ETERNO',
    ],
    // Français: romantiques/courants, A-Z uniquement (sans accents) ; 4/5/6.
    'fr': [
      'ROSE',
      'LUNE',
      'NUIT',
      'JOIE',
      'CIEL',
      'VENT',
      'PAIX',
      'AUBE',
      'COEUR',
      'AMOUR',
      'FLEUR',
      'JOLIE',
      'DOUCE',
      'BELLE',
      'PLUIE',
      'VERTE',
      'ETOILE',
      'SOLEIL',
      'TENDRE',
      'PASTEL',
      'AMANTS',
      'BISOUS',
      'ROSIER',
      'SUCREE',
    ],
    // Italiano: romantiche/comuni, solo A-Z (senza accenti); 4/5/6 lettere.
    'it': [
      'ROSA',
      'LUNA',
      'ALBA',
      'VITA',
      'MARE',
      'SOLE',
      'NEVE',
      'LUCE',
      'AMORE',
      'CUORE',
      'FIORE',
      'DOLCE',
      'BELLA',
      'SOGNO',
      'LIEVE',
      'PRIMA',
      'STELLA',
      'NUVOLA',
      'BRILLA',
      'AMANTI',
      'INTIMA',
      'FRESCO',
      'SERENO',
      'VELUTO',
    ],
    // 中文：2/3/4 个汉字的浪漫/常用词（按字数分桶，easy=2、normal=2-3、hard=全部）。
    'zh': [
      '爱心',
      '月亮',
      '花瓣',
      '星星',
      '彩虹',
      '糖果',
      '樱花',
      '甜蜜',
      '巧克力',
      '向日葵',
      '流星雨',
      '许愿星',
      '玫瑰花',
      '康乃馨',
      '满天星',
      '小幸运',
      '心心相印',
      '花好月圆',
      '比翼双飞',
      '天长地久',
      '海誓山盟',
      '朝朝暮暮',
      '卿卿我我',
      '情意绵绵',
    ],
  };

  List<String> _localePool = _poolsByLocale['en']!;
  bool _poolSelected = false;

  List<String> get _pool {
    final lengths = _localePool.map((w) => w.length).toSet().toList()..sort();
    final allowed = switch (widget.difficulty) {
      Difficulty.easy => lengths.take(1).toSet(),
      Difficulty.normal => lengths.take(2).toSet(),
      Difficulty.hard => lengths.toSet(),
    };
    return _localePool.where((w) => allowed.contains(w.length)).toList();
  }

  int _wordsWon = 0;
  int _streak = 0;
  int _wrongStreak = 0; // words missed in a row
  late int _timeLeft;
  bool _ended = false;

  late List<String> _targetLetters; // correct order
  late List<String> _scrambled; // shuffled pool
  List<String> _picked = []; // player's chosen order
  // Semantic feedback (localized in build, where l10n is available).
  bool _lastAnswerCorrect = false;
  int _feedbackStreak = 0;
  String _feedbackWord = '';
  bool _showFeedback = false;

  List<String> _wordBag = [];
  String _lastWord = '';
  late AnimationController _shakeCtrl;
  late AnimationController _timerCtrl;
  late AnimationController _glowCtrl;

  @override
  void initState() {
    super.initState();
    _timeLeft = _timeLimit;
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _timerCtrl =
        AnimationController(
            vsync: this,
            duration: Duration(seconds: _timeLimit),
          )
          ..addListener(() {
            final left = (_timeLimit * (1 - _timerCtrl.value)).round();
            if (left != _timeLeft && mounted) setState(() => _timeLeft = left);
            if (_timerCtrl.isCompleted && !_ended && mounted) {
              _endGame(false);
            }
          })
          ..forward();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    // First word loads in didChangeDependencies, once the locale pool is
    // selected (Localizations is not available reliably in initState).
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_poolSelected) return;
    _poolSelected = true;
    final code = Localizations.localeOf(context).languageCode;
    _localePool = _poolsByLocale[code] ?? _poolsByLocale['en']!;
    _loadWord();
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    _timerCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  void _refillBag() {
    // Shuffle within each length group, then order groups shortest-first:
    // early words are short, later words grow longer (escalation).
    final byLength = <int, List<String>>{};
    for (final word in _pool) {
      byLength.putIfAbsent(word.length, () => []).add(word);
    }
    final lengths = byLength.keys.toList()..sort();
    _wordBag = [
      for (final len in lengths) ...([...byLength[len]!]..shuffle(_rnd)),
    ];
    // Never serve the same word twice in a row across a refill.
    if (_wordBag.length > 1 && _wordBag.first == _lastWord) {
      final first = _wordBag.removeAt(0);
      _wordBag.add(first);
    }
  }

  String _nextWord() {
    if (_wordBag.isEmpty) _refillBag();
    return _wordBag.removeAt(0);
  }

  void _loadWord() {
    if (_ended) return;
    final word = _nextWord();
    _lastWord = word;
    _targetLetters = word.split('');
    _scrambled = List<String>.from(_targetLetters)..shuffle(_rnd);
    // Ensure it's actually scrambled (bounded retries, then a rotation).
    var attempts = 0;
    while (_scrambled.join() == word &&
        _scrambled.length > 1 &&
        attempts < 12) {
      _scrambled.shuffle(_rnd);
      attempts++;
    }
    if (_scrambled.join() == word && _scrambled.length > 1) {
      final first = _scrambled.removeAt(0);
      _scrambled.add(first);
    }
    _picked = [];
    _showFeedback = false;
    _lastAnswerCorrect = false;
    _feedbackStreak = 0;
    _feedbackWord = '';
    if (mounted) setState(() {});
  }

  void _pickLetter(int idx) {
    if (_showFeedback || _ended) return;
    final letter = _scrambled[idx];
    if (letter.isEmpty) return;
    setState(() {
      _picked.add(letter);
      _scrambled[idx] = '';
    });
    if (_picked.length == _targetLetters.length) {
      _checkAnswer();
    }
  }

  void _removeLast() {
    if (_picked.isEmpty || _showFeedback || _ended) return;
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
    if (_ended) return;
    final answer = _picked.join();
    final correct = answer == _targetLetters.join();
    if (correct) {
      _streak++;
      _wrongStreak = 0;
      AppHaptics.light();
    } else {
      _streak = 0;
      _wrongStreak++;
      AppHaptics.medium();
      // Two words missed in a row: encouragement.
      if (_wrongStreak == 2) {
        widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
      }
    }
    setState(() {
      _lastAnswerCorrect = correct;
      _feedbackStreak = _streak;
      _feedbackWord = _targetLetters.join();
      _showFeedback = true;
    });
    if (correct) {
      _glowCtrl.forward(from: 0);
      _wordsWon++;
      // Milestones: word streak of 3+, or one word from winning.
      if (_wordsWon < _winTarget &&
          (_streak >= 3 || _wordsWon == _winTarget - 1)) {
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      }
      if (_wordsWon >= _winTarget) {
        Future.delayed(const Duration(milliseconds: 900), () {
          if (mounted) _endGame(true);
        });
        return;
      }
    } else {
      _shakeCtrl.forward(from: 0);
    }
    // Shorter beat after a miss so retries stay snappy.
    Future.delayed(Duration(milliseconds: correct ? 700 : 650), () {
      if (!mounted || _ended) return;
      _loadWord();
    });
  }

  void _endGame(bool won) {
    if (_ended || !mounted) return;
    _ended = true;
    _timerCtrl.stop();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;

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
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 24,
                    height: 8,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: i < _wordsWon ? color : AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(4),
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
                  color: _timeLeft <= (_timeLimit * 0.15).ceil()
                      ? AppColors.danger.withValues(alpha: 0.14)
                      : AppColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(AppColors.radiusLg),
                ),
                child: Text(
                  '⏱ $_timeLeft s',
                  style: GoogleFonts.plusJakartaSans(
                    color: _timeLeft <= (_timeLimit * 0.15).ceil()
                        ? AppColors.danger
                        : AppColors.textSecondary,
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
                  ),
                  child: Center(
                    child: Text(
                      letter,
                      style: GoogleFonts.plusJakartaSans(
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
              _lastAnswerCorrect
                  ? (_feedbackStreak >= 2
                        ? l10n.mg1_wordCorrectStreak(_feedbackStreak)
                        : l10n.mg1_wordCorrect)
                  : l10n.mg1_wordWrong(_feedbackWord),
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                color: _lastAnswerCorrect
                    ? AppColors.success
                    : AppColors.danger,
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
                  ),
                  child: Center(
                    child: Text(
                      isEmpty ? '' : letter,
                      style: GoogleFonts.plusJakartaSans(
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
                // UI button: guarantee a ≥44 px tall touch target.
                style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
                icon: const Icon(
                  Icons.backspace_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                label: Text(
                  l10n.mg1_wordUndo,
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Flexible(
                child: Text(
                  l10n.mg1_wordProgress(
                    _targetLetters.length,
                    _picked.length,
                    _wordsWon,
                    _winTarget,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textLight,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

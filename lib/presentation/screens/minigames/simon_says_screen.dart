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

/// Yuki's mini-game: watch the colour sequence, then repeat it exactly.
/// Each won round extends the sequence by one; win [_winLength] rounds.
/// Difficulty scales rounds needed, starting length and playback speed:
/// easy is a slow 6-round game with one retry, normal is the former easy
/// pace, hard is the former normal pace.
class SimonSaysGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const SimonSaysGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<SimonSaysGame> createState() => _SimonSaysGameState();
}

class _SimonSaysGameState extends State<SimonSaysGame> {
  final _rnd = Random();

  // Rounds to win / starting length / flash+gap pace per difficulty.
  // Playback also speeds up a little every won round (see _playSequence).
  int get _winLength => switch (widget.difficulty) {
    Difficulty.easy => 6,
    Difficulty.normal => 7,
    Difficulty.hard => 8,
  };
  int get _startLength => switch (widget.difficulty) {
    Difficulty.easy => 1,
    Difficulty.normal => 1,
    Difficulty.hard => 2,
  };
  int get _flashMs => switch (widget.difficulty) {
    Difficulty.easy => 650,
    Difficulty.normal => 560,
    Difficulty.hard => 480,
  };
  int get _gapMs => switch (widget.difficulty) {
    Difficulty.easy => 260,
    Difficulty.normal => 220,
    Difficulty.hard => 180,
  };
  // Easy grants one extra life: a wrong tap replays the same round once
  // instead of ending the game. Normal/hard keep the sudden-death rule.
  int get _maxMistakes => switch (widget.difficulty) {
    Difficulty.easy => 1,
    Difficulty.normal => 0,
    Difficulty.hard => 0,
  };

  static const _colors = [
    Color(0xFF7EC8E3), // ice blue  (Yuki)
    Color(0xFFFF8FAB), // pink
    Color(0xFFE3B959), // gold
    Color(0xFF66C7A5), // mint
  ];

  late List<int> _sequence;
  List<int> _playerInput = [];
  bool _showingSequence = false;
  int _highlightIndex = -1;
  bool _waiting = false;
  bool _failed = false;
  bool _ended = false;
  int _level = 0; // rounds won so far
  int _mistakesUsed = 0;
  int _tapFlash = -1; // brief highlight on the button the player just hit
  int _roundStreak = 0; // consecutive rounds won without a wrong tap
  // Hard, from round 5: some rounds must be repeated in reverse. Decided
  // when the round is set up so the banner can announce it on screen
  // before playback starts.
  bool _reverseRound = false;

  int _expectedAt(int pos) =>
      _reverseRound ? _sequence[_sequence.length - 1 - pos] : _sequence[pos];

  int _nextColor([int? avoid]) {
    var color = _rnd.nextInt(4);
    while (color == avoid) {
      color = _rnd.nextInt(4);
    }
    return color;
  }

  @override
  void initState() {
    super.initState();
    _sequence = [];
    for (var i = 0; i < _startLength; i++) {
      _sequence.add(_nextColor(_sequence.isEmpty ? null : _sequence.last));
    }
    Future.delayed(const Duration(milliseconds: 600), _playSequence);
  }

  Future<void> _playSequence() async {
    if (!mounted) return;
    setState(() {
      _showingSequence = true;
      _playerInput = [];
      _highlightIndex = -1;
    });

    await Future.delayed(const Duration(milliseconds: 400));

    // Escalation: every won round plays a touch faster than the previous.
    final flashMs = max(240, _flashMs - _level * 22);
    final gapMs = max(90, _gapMs - _level * 8);
    for (int i = 0; i < _sequence.length; i++) {
      if (!mounted) return;
      setState(() => _highlightIndex = _sequence[i]);
      await Future.delayed(Duration(milliseconds: flashMs));
      if (!mounted) return;
      setState(() => _highlightIndex = -1);
      await Future.delayed(Duration(milliseconds: gapMs));
    }

    if (!mounted) return;
    setState(() {
      _showingSequence = false;
      _waiting = true;
    });
  }

  void _onButtonTap(int colorIndex) {
    if (_showingSequence || !_waiting || _ended) return;

    setState(() {
      _playerInput.add(colorIndex);
      _tapFlash = colorIndex;
    });
    Future.delayed(const Duration(milliseconds: 180), () {
      if (!mounted || _tapFlash != colorIndex) return;
      setState(() => _tapFlash = -1);
    });

    final pos = _playerInput.length - 1;
    if (_playerInput[pos] != _expectedAt(pos)) {
      // Wrong!
      _roundStreak = 0;
      AppHaptics.medium();
      setState(() {
        _failed = true;
        _waiting = false;
      });
      final hasRetry = _mistakesUsed < _maxMistakes;
      if (hasRetry) _mistakesUsed++;
      // Easy second chance: a word of encouragement instead of a loss line.
      // (Normal/hard end here, so no mid-game line — the shell closes.)
      if (hasRetry) {
        widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
      }
      Future.delayed(const Duration(milliseconds: 650), () {
        if (!mounted || _ended) return;
        if (hasRetry) {
          // Easy second chance: replay the same round from scratch.
          setState(() {
            _failed = false;
            _playerInput = [];
            _tapFlash = -1;
          });
          _playSequence();
        } else {
          _endGame(false);
        }
      });
      return;
    }

    AppHaptics.light();

    // Correct so far
    if (_playerInput.length == _sequence.length) {
      // Completed this round
      _roundStreak++;
      setState(() => _level++);
      if (_level >= _winLength) {
        _endGame(true);
        return;
      }
      // Milestones: 3-round streak, or one round from winning the game.
      if (_roundStreak >= 3 || _level == _winLength - 1) {
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      }
      // Extend sequence by one random colour (never repeating the last one,
      // so consecutive flashes stay distinguishable).
      final next = [..._sequence, _nextColor(_sequence.last)];
      setState(() {
        _sequence = next;
        _waiting = false;
        // Hard twist from round 5: this next round may be reversed. Picked
        // now, so the status banner announces it before playback.
        _reverseRound =
            widget.difficulty == Difficulty.hard &&
            _level >= 4 &&
            _rnd.nextBool();
      });
      Future.delayed(const Duration(milliseconds: 550), () {
        if (mounted) _playSequence();
      });
    }
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  // Pad identity for semantics: same order/names as [_colors] above, reusing
  // the existing mg2 colour getters (no new strings).
  String _colorName(AppLocalizations l10n, int idx) => [
    l10n.mg2_colorIceBlue,
    l10n.mg2_colorPink,
    l10n.mg2_colorGold,
    l10n.mg2_colorMint,
  ][idx % 4];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final waifu = widget.waifu;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        children: [
          // ── Progress bar ──────────────────────────────────────────────────
          Row(
            children: List.generate(_winLength, (i) {
              final done = i < _level;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: done ? waifu.primaryColor : AppColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 16),

          // ── Status text ───────────────────────────────────────────────────
          Text(
            _failed
                ? l10n.mg1_simonWrong
                : _reverseRound
                ? (_waiting
                      ? l10n.mg1_simonReverseYourTurn
                      : l10n.mg1_simonReverseWatch)
                : _showingSequence
                ? l10n.mg1_simonWatchCarefully
                : _waiting
                ? l10n.mg1_simonYourTurn
                : l10n.mg1_simonGetReady,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              color: _failed ? AppColors.danger : waifu.primaryColor,
              fontSize: 22,
            ),
          ).animate().fadeIn(duration: 250.ms),

          const SizedBox(height: 8),

          Text(
            l10n.mg1_simonRoundInfo(
              min(_level + 1, _winLength),
              _winLength,
              _sequence.length,
            ),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 32),

          // ── 4 colour buttons (2×2) ────────────────────────────────────────
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              physics: const NeverScrollableScrollPhysics(),
              children: List.generate(4, (i) {
                final isLit = _highlightIndex == i;
                final isTapped = _tapFlash == i;
                // Colour-only pads (no visible text): name the pad so screen
                // readers announce which colour button this is.
                return Semantics(
                  button: true,
                  label: _colorName(l10n, i),
                  child: GestureDetector(
                    onTap: () => _onButtonTap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: isLit
                            ? _colors[i]
                            : isTapped
                            ? _colors[i].withValues(alpha: 0.55)
                            : _colors[i].withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            _maxMistakes > 0
                ? (_maxMistakes - _mistakesUsed == 1
                      ? l10n.mg1_simonHintEasyOne
                      : l10n.mg1_simonHintEasyOther(
                          _maxMistakes - _mistakesUsed,
                        ))
                : widget.difficulty == Difficulty.hard
                ? l10n.mg1_simonHintHard
                : l10n.mg1_simonHintNormal,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textLight,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

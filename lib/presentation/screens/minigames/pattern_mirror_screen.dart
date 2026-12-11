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

/// Rei's mini-game: a 4×4 grid is lit up briefly, then hidden. Recreate the
/// pattern to win a round; win 3 rounds before running out of fails.
/// Lit count, memorise time and the accuracy bar scale with [Difficulty]:
/// easy is gentle (6 lit cells, 3.4 s, 55% bar, 5 misses), normal is the
/// former easy, hard is the former normal.
class PatternMirrorGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const PatternMirrorGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<PatternMirrorGame> createState() => _PatternMirrorGameState();
}

enum _Phase { showing, hidden, result }

class _PatternMirrorGameState extends State<PatternMirrorGame> {
  static const _gridSize = 4;
  static const _totalCells = _gridSize * _gridSize;
  static const _roundsNeeded = 3;
  final _rnd = Random();

  double get _winThreshold => switch (widget.difficulty) {
    Difficulty.easy => 0.55,
    Difficulty.normal => 0.65,
    Difficulty.hard => 0.7,
  };
  int get _maxFails => switch (widget.difficulty) {
    Difficulty.easy => 5,
    Difficulty.normal => 4,
    Difficulty.hard => 3,
  };
  int get _baseLit => switch (widget.difficulty) {
    Difficulty.easy => 6,
    Difficulty.normal => 7,
    Difficulty.hard => 8,
  };
  int get _showMsBase => switch (widget.difficulty) {
    Difficulty.easy => 3400,
    Difficulty.normal => 3200,
    Difficulty.hard => 3000,
  };

  // Escalation: each won round lights one extra cell (cap 11) and shows
  // the pattern for a little less time.
  int get _litCount => min(_baseLit + _roundsWon, 11);
  Duration get _showDuration =>
      Duration(milliseconds: max(1600, _showMsBase - _roundsWon * 250));

  late List<bool> _target;
  late List<bool> _player;
  _Phase _phase = _Phase.showing;
  int _roundsWon = 0;
  int _fails = 0;
  bool _ended = false;
  double _accuracy = 0;
  Timer? _phaseTimer;
  Timer? _countdownTimer;
  // Visible memorise countdown, in tenths of a second, derived from the
  // same deadline the phase timer fires at. Rebuilds only when the shown
  // tenth changes (≈ every 100 ms, and only during the showing phase).
  int _showTenths = 0;
  int _winStreak = 0;
  int _failStreak = 0;

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  @override
  void dispose() {
    _phaseTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startRound() {
    _phaseTimer?.cancel();
    _countdownTimer?.cancel();
    final indices = List.generate(_totalCells, (i) => i)..shuffle(_rnd);
    _target = List.filled(_totalCells, false);
    for (int i = 0; i < _litCount; i++) {
      _target[indices[i]] = true;
    }
    _player = List.filled(_totalCells, false);

    _showTenths = _showDuration.inMilliseconds ~/ 100;
    setState(() => _phase = _Phase.showing);

    final deadline = DateTime.now().add(_showDuration);
    _countdownTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || _ended || _phase != _Phase.showing) return;
      final ms = deadline.difference(DateTime.now()).inMilliseconds;
      final tenths = ms <= 0 ? 0 : (ms / 100).ceil();
      if (tenths != _showTenths) setState(() => _showTenths = tenths);
    });

    _phaseTimer = Timer(_showDuration, () {
      if (!mounted || _ended) return;
      _countdownTimer?.cancel();
      setState(() => _phase = _Phase.hidden);
    });
  }

  void _onCellTap(int index) {
    if (_phase != _Phase.hidden || _ended) return;
    AppHaptics.light();
    setState(() => _player[index] = !_player[index]);
  }

  void _submit() {
    if (_phase != _Phase.hidden || _ended) return;
    _phaseTimer?.cancel();
    _countdownTimer?.cancel();

    // Score against the union of target and player picks (Jaccard):
    // extra wrong cells count against you, so selecting the whole grid
    // can no longer score 100%.
    var correct = 0;
    var wrongPicks = 0;
    for (int i = 0; i < _totalCells; i++) {
      if (_player[i] && _target[i]) correct++;
      if (_player[i] && !_target[i]) wrongPicks++;
    }
    final acc = correct / (_litCount + wrongPicks);
    final passed = acc >= _winThreshold;

    if (passed) {
      AppHaptics.light();
    } else {
      AppHaptics.medium();
    }

    if (passed) {
      _winStreak++;
      _failStreak = 0;
    } else {
      _failStreak++;
      _winStreak = 0;
    }

    setState(() {
      _accuracy = acc;
      _phase = _Phase.result;
      if (passed) {
        _roundsWon++;
      } else {
        _fails++;
      }
    });

    // Milestones (non-terminal only — the shell closes the game): back-to-
    // back wins or one round from the match = threat; two fails in a row
    // = encouragement.
    if (passed &&
        _roundsWon < _roundsNeeded &&
        (_winStreak >= 2 || _roundsWon == _roundsNeeded - 1)) {
      widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
    } else if (!passed && _fails < _maxFails && _failStreak == 2) {
      widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
    }

    if (passed && _roundsWon >= _roundsNeeded) {
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) _endGame(true);
      });
      return;
    }
    if (!passed && _fails >= _maxFails) {
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) _endGame(false);
      });
      return;
    }

    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted || _ended) return;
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
    final l10n = AppLocalizations.of(context)!;
    final waifu = widget.waifu;
    final color = waifu.primaryColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(
        children: [
          // ── Rounds bar ────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_roundsNeeded, (i) {
              final done = i < _roundsWon;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 32,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: done ? color : AppColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 8),

          // ── Phase label ───────────────────────────────────────────────────
          Text(
            _phase == _Phase.showing
                ? l10n.mg1_patternMemoriseHint(
                    (_showTenths / 10).toStringAsFixed(1),
                  )
                : _phase == _Phase.hidden
                ? l10n.mg1_patternRecreate
                : _accuracy >= _winThreshold
                ? l10n.mg1_patternCorrect((_accuracy * 100).round())
                : l10n.mg1_patternTryAgain((_accuracy * 100).round()),
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              color: _phase == _Phase.result
                  ? (_accuracy >= _winThreshold
                        ? AppColors.success
                        : AppColors.danger)
                  : color,
              fontSize: 18,
            ),
            textAlign: TextAlign.center,
          ).animate(key: ValueKey(_phase)).fadeIn(duration: 250.ms),

          const SizedBox(height: 4),

          // Always-visible scoreboard: rounds won and misses left are part
          // of the rules, so they must never be hidden behind the grid.
          Text(
            l10n.mg1_patternScoreboard(
              _roundsWon,
              _roundsNeeded,
              _fails,
              _maxFails,
              (_winThreshold * 100).round(),
            ),
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          // ── Grid (flexible: shrinks instead of overflowing short screens)
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _gridSize,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                  ),
                  itemCount: _totalCells,
                  itemBuilder: (_, i) {
                    final showTarget = _phase == _Phase.showing;
                    final showResult = _phase == _Phase.result;

                    final lit = showTarget
                        ? _target[i]
                        : showResult
                        ? _target[i]
                        : _player[i];

                    final correct = showResult && _target[i] && _player[i];
                    final wrong = showResult && !_target[i] && _player[i];
                    final missed = showResult && _target[i] && !_player[i];

                    Color cellColor;
                    if (correct) {
                      cellColor = Colors.greenAccent.withValues(alpha: 0.6);
                    } else if (wrong) {
                      cellColor = Colors.redAccent.withValues(alpha: 0.5);
                    } else if (missed) {
                      cellColor = Colors.orange.withValues(alpha: 0.4);
                    } else if (lit) {
                      cellColor = color.withValues(alpha: 0.7);
                    } else {
                      cellColor = Colors.white.withValues(alpha: 0.06);
                    }

                    return GestureDetector(
                      onTap: () => _onCellTap(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: cellColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Submit button (only in hidden phase) ──────────────────────────
          if (_phase == _Phase.hidden)
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: color.withValues(alpha: 0.14),
                foregroundColor: color,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppColors.radiusXl),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 36,
                  vertical: 14,
                ),
              ),
              child: Text(
                l10n.mg1_patternSubmit,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ).animate().fadeIn(duration: 300.ms)
          else
            Text(
              l10n.mg1_patternHint(
                _roundsNeeded,
                (_winThreshold * 100).round(),
                _maxFails,
              ),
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

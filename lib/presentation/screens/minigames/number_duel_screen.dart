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

/// Number Duel 🔢
/// 3×3 grid of numbers 1–9. A target is shown. Tap it before the waifu.
/// Her delay by difficulty: easy 950–1350ms, normal 780–1080ms,
/// hard 600–880ms, minus 15–18ms per completed round. 10 rounds, win 5
/// on easy, win 6 on normal/hard. A tie at the final whistle is a loss.
///
/// Humanized rival: bell-shaped draw (most rounds near her typical time,
/// occasional tails) scaled by personality traits and — normal/hard only —
/// a subtle rubber-band, always clamped inside the difficulty floor/ceiling.
class NumberDuelGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const NumberDuelGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<NumberDuelGame> createState() => _NumberDuelGameState();
}

enum _NumberOutcome { none, playerWon, waifuWon }

class _NumberDuelGameState extends State<NumberDuelGame> {
  static const _totalRounds = 10;

  /// Round wins that end the duel: easy is decided sooner (first to 5).
  int get _winsNeeded => widget.difficulty == Difficulty.easy ? 5 : 6;

  int _round = 0;
  int _playerWins = 0;
  int _waifuWins = 0;
  int _playerStreak = 0;
  bool _ended = false;
  bool _roundActive = false;
  int _target = 1;
  int _waifuDelayMs = 0;
  int? _tapResult; // index tapped (or -1 for waifu)
  _NumberOutcome _resultOutcome = _NumberOutcome.none;
  int _resultMs = 0;
  int _resultStreak = 0;
  DateTime? _roundStart;

  final Random _rnd = Random();
  late List<int> _grid; // shuffled 1-9
  Timer? _waifuTimer;
  Timer? _pendingTimer;

  @override
  void initState() {
    super.initState();
    // La rejilla existe desde el primer frame (build la lee antes de la
    // primera ronda): se inicializa aquí y _nextRound la rebaraja.
    _grid = List.generate(9, (i) => i + 1)..shuffle(_rnd);
    _pendingTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted || _ended) return;
      _nextRound();
    });
  }

  @override
  void dispose() {
    _waifuTimer?.cancel();
    _pendingTimer?.cancel();
    super.dispose();
  }

  /// Bell-shaped draw in [0,1): mean of [samples] uniforms, so most rounds
  /// land near the centre with occasional tails, instead of a flat uniform.
  double _bell01(int samples) {
    var sum = 0.0;
    for (var i = 0; i < samples; i++) {
      sum += _rnd.nextDouble();
    }
    return sum / samples;
  }

  /// Samples behind the bell: more = tighter around her typical time.
  /// Easy always uses the plain 3-sample bell (generous and predictable).
  int get _bellSamples {
    if (widget.difficulty == Difficulty.easy) return 3;
    return switch (widget.waifu.personality) {
      WaifuPersonality.mysterious => 5, // very low variance
      WaifuPersonality.cheerful => 4, // low variance
      WaifuPersonality.tsundere || WaifuPersonality.flirty => 2, // high
      WaifuPersonality.shy => 3,
    };
  }

  /// Personality trait + occasional hesitation/burst, and (normal/hard only)
  /// a subtle rubber-band: trailing by 2+ she sharpens ×0.94, leading by 2+
  /// she relaxes ×1.06. Easy only honours shy ×1.08 — no sudden speed.
  double _humanMultiplier() {
    final p = widget.waifu.personality;
    if (widget.difficulty == Difficulty.easy) {
      return p == WaifuPersonality.shy ? 1.08 : 1.0;
    }
    var m = switch (p) {
      WaifuPersonality.shy => 1.08,
      WaifuPersonality.tsundere => 0.94,
      WaifuPersonality.flirty => 1.0,
      WaifuPersonality.cheerful => 0.98,
      WaifuPersonality.mysterious => 1.0,
    };
    final roll = _rnd.nextDouble();
    switch (p) {
      case WaifuPersonality.shy:
        if (roll < 0.08) m *= 1.35; // hesitation
      case WaifuPersonality.tsundere:
        if (roll < 0.15) m *= 0.82; // burst
      case WaifuPersonality.flirty:
        if (_waifuWins - _playerWins >= 2 && roll < 0.20) {
          m *= 1.25; // theatrical pause while ahead
        }
      case WaifuPersonality.cheerful:
        if (roll < 0.10) m *= 0.88; // energy burst
      case WaifuPersonality.mysterious:
        // Late surge: −2% per round after halfway, capped at −12%.
        final lateSteps = (_round - _totalRounds ~/ 2).clamp(0, 6);
        m *= 1 - 0.02 * lateSteps;
    }
    final diff = _playerWins - _waifuWins;
    if (diff >= 2) {
      m *= 0.94;
    } else if (diff <= -2) {
      m *= 1.06;
    }
    return m;
  }

  /// One waifu delay per round (the single draw behind both her timer and
  /// the round comparison): bell draw over easy 950–1350ms, normal
  /// 780–1080ms, hard 600–880ms, minus a per-round step, times the human
  /// multiplier, clamped inside [floorMs, hi] (780/620/500ms floors) so
  /// every difficulty stays beatable.
  int _drawWaifuDelayMs() {
    final (lo, hi, floorMs, stepMs) = switch (widget.difficulty) {
      Difficulty.easy => (950, 1350, 780, 15),
      Difficulty.normal => (780, 1080, 620, 18),
      Difficulty.hard => (600, 880, 500, 18),
    };
    final bell = lo + _bell01(_bellSamples) * (hi - lo);
    final human = (bell - _round * stepMs) * _humanMultiplier();
    final rounded = human.round();
    if (rounded < floorMs) return floorMs;
    return rounded > hi ? hi : rounded;
  }

  /// Rival won the round → onAIWin. Player ahead by 2+ or on match point →
  /// onPlayerThreat. (No pity line when the player is losing.)
  void _announceRound({required bool waifuWonRound}) {
    final cb = widget.onDialogue;
    if (cb == null) return;
    if (waifuWonRound) {
      cb(DialogueTrigger.onAIWin);
    } else if (_playerWins - _waifuWins >= 2 ||
        _playerWins == _winsNeeded - 1) {
      cb(DialogueTrigger.onPlayerThreat);
    }
  }

  void _nextRound() {
    if (!mounted || _ended) return;
    _waifuTimer?.cancel();
    _grid = List.generate(9, (i) => i + 1)..shuffle(_rnd);
    _target = 1 + _rnd.nextInt(9);
    _waifuDelayMs = _drawWaifuDelayMs();

    setState(() {
      _roundActive = true;
      _tapResult = null;
      _resultOutcome = _NumberOutcome.none;
      _resultMs = 0;
      _resultStreak = 0;
      _roundStart = DateTime.now();
    });

    _waifuTimer = Timer(Duration(milliseconds: _waifuDelayMs), () {
      if (_roundActive && mounted && !_ended) {
        _resolveRound(playerWon: false, elapsedMs: _waifuDelayMs);
      }
    });
  }

  void _onCellTap(int idx) {
    if (!_roundActive || _ended || !mounted) return;
    if (_grid[idx] != _target) {
      // Wrong number — no effect on the round, just tactile feedback.
      unawaited(AppHaptics.selection());
      return;
    }
    _waifuTimer?.cancel();
    final start = _roundStart;
    final elapsed = start == null
        ? _waifuDelayMs
        : DateTime.now().difference(start).inMilliseconds;
    _resolveRound(playerWon: true, elapsedMs: elapsed);
  }

  void _resolveRound({required bool playerWon, required int elapsedMs}) {
    if (!mounted || !_roundActive || _ended) return;
    unawaited(playerWon ? AppHaptics.light() : AppHaptics.medium());
    setState(() {
      _roundActive = false;
      _tapResult = playerWon ? _grid.indexOf(_target) : -1;
      _resultMs = elapsedMs;
      if (playerWon) {
        _playerWins++;
        _playerStreak++;
        _resultOutcome = _NumberOutcome.playerWon;
        _resultStreak = _playerStreak;
      } else {
        _waifuWins++;
        _playerStreak = 0;
        _resultOutcome = _NumberOutcome.waifuWon;
        _resultStreak = 0;
      }
    });
    _announceRound(waifuWonRound: !playerWon);
    _round++;
    _pendingTimer?.cancel();
    if (_playerWins >= _winsNeeded ||
        _waifuWins >= _winsNeeded ||
        _round >= _totalRounds) {
      _ended = true;
      _waifuTimer?.cancel();
      final won = _playerWins >= _winsNeeded || _playerWins > _waifuWins;
      _pendingTimer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        widget.onGameEnd(won);
      });
    } else {
      _pendingTimer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted || _ended) return;
        _nextRound();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;
    final resultText = switch (_resultOutcome) {
      _NumberOutcome.none => '',
      _NumberOutcome.playerWon =>
        '${l10n.mg4_numberYouGotIt(_resultMs)}'
            '${_resultStreak >= 2 ? ' 🔥$_resultStreak' : ''}',
      _NumberOutcome.waifuWon => l10n.mg4_numberWaifuFaster(
        widget.waifu.name,
        _resultMs,
      ),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NDChip(label: '👤 $_playerWins', color: color),
              Text(
                l10n.roundOf(_round + 1, _totalRounds),
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textLight,
                  fontSize: 13,
                ),
              ),
              _NDChip(
                label: '${widget.waifu.emoji} $_waifuWins',
                color: AppColors.primary,
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 14),

          // Target
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child:
                Container(
                  key: ValueKey(_target + _round * 100),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppColors.radiusLg),
                  ),
                  child: Text(
                    l10n.mg4_tapTarget(_target),
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      fontSize: 26,
                    ),
                  ),
                ).animate().scaleXY(
                  begin: 0.7,
                  end: 1.0,
                  duration: 200.ms,
                  curve: Curves.elasticOut,
                ),
          ),
          const SizedBox(height: 10),

          // Result
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _resultOutcome != _NumberOutcome.none
                ? Text(
                    resultText,
                    key: ValueKey(resultText + _round.toString()),
                    style: GoogleFonts.plusJakartaSans(
                      color: _resultOutcome == _NumberOutcome.playerWon
                          ? AppColors.success
                          : AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ).animate().fadeIn().slideY(begin: -0.3, end: 0)
                : const SizedBox(key: ValueKey('e'), height: 20),
          ),
          const SizedBox(height: 8),

          // Grid
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: 9,
                  itemBuilder: (ctx, i) {
                    final val = _grid[i];
                    final isTarget = val == _target;
                    final wasHit = _tapResult == i;
                    final isWaifuHit =
                        _tapResult == -1 && isTarget && !_roundActive;

                    return GestureDetector(
                      onTap: () => _onCellTap(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          color: wasHit
                              ? AppColors.success.withValues(alpha: 0.35)
                              : isWaifuHit
                              ? AppColors.primary.withValues(alpha: 0.35)
                              : isTarget && _roundActive
                              ? color.withValues(alpha: 0.15)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(
                            AppColors.radiusMd,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$val',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              color: (wasHit || isWaifuHit)
                                  ? Colors.white
                                  : isTarget && _roundActive
                                  ? color
                                  : Colors.white60,
                              fontSize: 26,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.mg4_findTapTarget,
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

class _NDChip extends StatelessWidget {
  final String label;
  final Color color;
  const _NDChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

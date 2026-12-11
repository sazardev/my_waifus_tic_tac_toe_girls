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

/// Reaction Duel ⚔️
/// 5 rounds. A "TAP!" signal appears after a random delay.
/// Player must tap before the waifu auto-reacts.
/// Each round draws ONE waifu reaction time ([_waifuReactMs]) used both for
/// her timer and to judge the player's tap. Ties go to the waifu, except on
/// easy where an exact tie counts as a player win. Win 2 rounds on easy,
/// 3 rounds on normal/hard.
///
/// Humanized rival: her time comes from a bell-shaped draw (mean of several
/// uniforms, most rounds near her typical time, occasional tails) scaled by
/// personality traits and — on normal/hard only — a subtle rubber-band.
/// The per-difficulty floor/ceiling still clamp every draw.
class ReactionDuelGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const ReactionDuelGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<ReactionDuelGame> createState() => _ReactionDuelGameState();
}

enum _Phase { waiting, ready, result }

enum _DuelMessage { getReady, waiting, tapNow }

enum _RoundOutcome { none, tooEarly, playerWon, waifuWon }

class _ReactionDuelGameState extends State<ReactionDuelGame> {
  static const _totalRounds = 5;

  /// Round wins that end the duel: easy is decided sooner (first to 2).
  int get _winsNeeded => widget.difficulty == Difficulty.easy ? 2 : 3;

  int _round = 0;
  int _playerWins = 0;
  int _waifuWins = 0;
  _Phase _phase = _Phase.waiting;
  _DuelMessage _message = _DuelMessage.getReady;
  _RoundOutcome _roundOutcome = _RoundOutcome.none;
  int _resultStreak = 0;
  int _playerMs = 0;
  int _waifuMs = 0;
  int _waifuReactMs = 0;
  int _playerStreak = 0;
  bool _ended = false;
  bool _playerTapped = false;

  final Random _rnd = Random();
  Timer? _delayTimer;
  Timer? _waifuTimer;
  Timer? _pendingTimer;
  DateTime? _goTime;

  @override
  void initState() {
    super.initState();
    _pendingTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted || _ended) return;
      _startRound();
    });
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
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
  /// a subtle rubber-band: trailing by 2+ rounds she sharpens ×0.94, leading
  /// by 2+ she relaxes ×1.06. Easy only honours shy ×1.08 — no sudden speed.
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

  /// Single waifu reaction time for the round, drawn once in [_startRound].
  /// Bell draw over easy 620–1200ms (−15ms/round, floor 500ms), normal
  /// 480–980ms and hard 400–850ms (−25ms/round, floors 380/330ms), then the
  /// human multiplier — finally clamped inside [floorMs, hi] so traits can
  /// never push her below her difficulty floor or above its ceiling.
  int _drawWaifuReactMs() {
    final (lo, hi, floorMs, stepMs) = switch (widget.difficulty) {
      Difficulty.easy => (620, 1200, 500, 15),
      Difficulty.normal => (480, 980, 380, 25),
      Difficulty.hard => (400, 850, 330, 25),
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

  int _drawGoDelayMs() => switch (widget.difficulty) {
    Difficulty.easy => 1100 + _rnd.nextInt(1401), // 1.1–2.5s
    Difficulty.normal => 1000 + _rnd.nextInt(1401), // 1.0–2.4s
    Difficulty.hard => 900 + _rnd.nextInt(1301), // 0.9–2.2s
  };

  void _startRound() {
    if (!mounted || _ended) return;
    _delayTimer?.cancel();
    _waifuTimer?.cancel();
    final delay = _drawGoDelayMs();
    _waifuReactMs = _drawWaifuReactMs();

    setState(() {
      _phase = _Phase.waiting;
      _message = _DuelMessage.waiting;
      _playerTapped = false;
      _roundOutcome = _RoundOutcome.none;
      _resultStreak = 0;
      _playerMs = 0;
      _waifuMs = _waifuReactMs;
      _goTime = null;
    });

    _delayTimer = Timer(Duration(milliseconds: delay), () {
      if (!mounted || _ended || _phase != _Phase.waiting) return;
      setState(() {
        _phase = _Phase.ready;
        _message = _DuelMessage.tapNow;
        _goTime = DateTime.now();
      });
      // Waifu auto-reacts after the same single drawn time.
      _waifuTimer = Timer(Duration(milliseconds: _waifuReactMs), () {
        if (!mounted || _ended || _phase != _Phase.ready || _playerTapped) {
          return;
        }
        final go = _goTime;
        final elapsed = go == null
            ? _waifuReactMs
            : DateTime.now().difference(go).inMilliseconds;
        _resolveRound(playerWon: false, pMs: elapsed, wMs: _waifuReactMs);
      });
    });
  }

  void _onPlayerTap() {
    if (_phase != _Phase.ready || _playerTapped || _ended || !mounted) return;
    final go = _goTime;
    if (go == null) return;
    _playerTapped = true;
    _waifuTimer?.cancel();
    final elapsed = DateTime.now().difference(go).inMilliseconds;
    // Tie (elapsed == _waifuReactMs) goes to the waifu, except on easy
    // where an exact tie counts as a player win.
    final playerWon = widget.difficulty == Difficulty.easy
        ? elapsed <= _waifuReactMs
        : elapsed < _waifuReactMs;
    _resolveRound(playerWon: playerWon, pMs: elapsed, wMs: _waifuReactMs);
  }

  void _onEarlyTap() {
    if (_phase != _Phase.waiting || _ended) return;
    _delayTimer?.cancel();
    _waifuTimer?.cancel();
    unawaited(AppHaptics.medium());
    setState(() {
      _playerMs = 0;
      _waifuMs = _waifuReactMs;
      _roundOutcome = _RoundOutcome.tooEarly;
      _resultStreak = 0;
      _phase = _Phase.result;
      _waifuWins++;
      _playerStreak = 0;
    });
    _announceRound(waifuWonRound: true);
    _afterRound();
  }

  void _resolveRound({
    required bool playerWon,
    required int pMs,
    required int wMs,
  }) {
    if (!mounted) return;
    unawaited(playerWon ? AppHaptics.light() : AppHaptics.medium());
    setState(() {
      _playerMs = pMs;
      _waifuMs = wMs;
      _phase = _Phase.result;
      if (playerWon) {
        _playerWins++;
        _playerStreak++;
        _roundOutcome = _RoundOutcome.playerWon;
        _resultStreak = _playerStreak;
      } else {
        _waifuWins++;
        _playerStreak = 0;
        _roundOutcome = _RoundOutcome.waifuWon;
        _resultStreak = 0;
      }
    });
    _announceRound(waifuWonRound: !playerWon);
    _afterRound();
  }

  void _afterRound() {
    _round++;
    if (_playerWins >= _winsNeeded ||
        _waifuWins >= _winsNeeded ||
        _round >= _totalRounds) {
      _ended = true;
      _delayTimer?.cancel();
      _waifuTimer?.cancel();
      final won = _playerWins >= _winsNeeded;
      _pendingTimer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        widget.onGameEnd(won);
      });
    } else {
      _pendingTimer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted || _ended) return;
        _startRound();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;
    final isReady = _phase == _Phase.ready;
    final isWaiting = _phase == _Phase.waiting;
    final messageText = switch (_message) {
      _DuelMessage.getReady => l10n.mg4_getReady,
      _DuelMessage.waiting => l10n.mg4_waitForIt,
      _DuelMessage.tapNow => l10n.mg4_tapNow,
    };
    final roundResultText = switch (_roundOutcome) {
      _RoundOutcome.none => '',
      _RoundOutcome.tooEarly => l10n.mg4_tooEarlyRound,
      _RoundOutcome.playerWon =>
        '${l10n.mg4_youWinRound}${_resultStreak >= 2 ? ' 🔥$_resultStreak' : ''}',
      _RoundOutcome.waifuWon => l10n.mg4_nameWins(widget.waifu.name),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          // Score bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _DuelChip(
                label: '👤 ${l10n.mg4_you}: $_playerWins',
                color: color,
              ),
              Text(
                l10n.roundOf(_round + 1, _totalRounds),
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              _DuelChip(
                label:
                    '${widget.waifu.emoji} ${widget.waifu.name}: $_waifuWins',
                color: AppColors.primary,
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 24),

          // Main tap area
          Expanded(
            child: GestureDetector(
              onTap: isReady ? _onPlayerTap : (isWaiting ? _onEarlyTap : null),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isReady
                      ? AppColors.success.withValues(alpha: 0.18)
                      : isWaiting
                      ? color.withValues(alpha: 0.06)
                      : color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppColors.radiusXl),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                            isReady
                                ? '⚡'
                                : (isWaiting ? '⏳' : widget.waifu.emoji),
                            style: const TextStyle(fontSize: 64),
                          )
                          .animate(target: isReady ? 1 : 0)
                          .scaleXY(begin: 0.7, end: 1.0, duration: 200.ms),
                      const SizedBox(height: 12),
                      Text(
                        messageText,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          color: isReady
                              ? AppColors.success
                              : AppColors.textSecondary,
                          fontSize: isReady ? 28 : 20,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Round result
          if (_roundOutcome != _RoundOutcome.none)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                roundResultText,
                style: GoogleFonts.plusJakartaSans(
                  color: _roundOutcome == _RoundOutcome.playerWon
                      ? AppColors.success
                      : AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.3, end: 0),
            ),

          // Both real times for the round (drawn waifu time + measured tap).
          if (_phase == _Phase.result && _waifuMs > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _playerTapped
                    ? l10n.mg4_reactionBoth(
                        _playerMs,
                        widget.waifu.name,
                        _waifuMs,
                      )
                    : _playerMs > 0
                    ? l10n.mg4_reactionWaifuNotTapped(
                        widget.waifu.name,
                        _waifuMs,
                      )
                    : l10n.mg4_reactionWaifuTooEarly(
                        widget.waifu.name,
                        _waifuMs,
                      ),
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

          const SizedBox(height: 8),
          Text(
            l10n.mg4_reactionInstruction,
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

class _DuelChip extends StatelessWidget {
  final String label;
  final Color color;
  const _DuelChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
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

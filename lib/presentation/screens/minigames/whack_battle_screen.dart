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

/// Whack Battle 🐹
/// 3×3 grid. Hearts pop up for ~1.2s each. Tap to score. Per heart the waifu
/// either claims it after a drawn delay (chance/delay by difficulty: easy
/// 30% / 950–1250ms, normal 40% / 800–1050ms, hard 50% / 650–900ms) or lets it
/// expire after [_heartDuration]. She gets sharper as hearts spawn.
/// 30s timer. Win if player score > waifu score at the end (tie = loss).
///
/// Humanized rival: her claim chance oscillates between focus and lapse
/// segments (by personality), her claim delay carries personality traits
/// (hesitations/bursts) and a normal/hard-only rubber-band, and spawn jitter
/// widens to ±30% on normal/hard. Difficulty floors still clamp her delay.
class WhackBattleGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const WhackBattleGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<WhackBattleGame> createState() => _WhackBattleGameState();
}

class _WhackBattleGameState extends State<WhackBattleGame> {
  static const _cells = 9;
  static const _heartDuration = Duration(milliseconds: 1200);

  // Which cells are currently showing a heart
  final List<bool> _active = List.filled(_cells, false);
  final List<bool> _waifuClaimed = List.filled(_cells, false); // hit by waifu
  int _playerScore = 0;
  int _waifuScore = 0;
  int _timeLeft = 30;
  bool _ended = false;
  int _spawnCount = 0;
  int _playerStreak = 0;
  bool _saidAiLead = false;
  bool _saidPlayerLead = false;

  final Random _rnd = Random();
  // Per-cell resolution timers + generation tokens: a stale timer from a
  // previous heart in a reused cell can never kill/claim the new heart.
  final List<Timer?> _heartTimers = List.filled(_cells, null);
  final List<Timer?> _flashTimers = List.filled(_cells, null);
  final List<int> _heartGen = List.filled(_cells, 0);

  Timer? _spawnTimer;
  Timer? _countTimer;
  Timer? _endTimer;

  /// Full heart lifetime when the waifu doesn't claim it: [_heartDuration]
  /// scaled slightly per difficulty.
  Duration get _heartLifetime {
    final factor = switch (widget.difficulty) {
      Difficulty.easy => 1.15,
      Difficulty.normal => 1.08,
      Difficulty.hard => 1.0,
    };
    return Duration(
      milliseconds: (_heartDuration.inMilliseconds * factor).round(),
    );
  }

  int get _baseSpawnMs => switch (widget.difficulty) {
    Difficulty.easy => 700,
    Difficulty.normal => 650,
    Difficulty.hard => 600,
  };

  /// Escalation bucket: every 6 spawned hearts she sharpens a step.
  int get _escalationBucket => _spawnCount ~/ 6;

  /// Focus/lapse oscillation of her claim chance, in ~4s segments by
  /// personality. Mysterious never lapses; easy never gets the focus boost.
  double get _attentionFactor {
    if (widget.difficulty == Difficulty.easy) return 1.0;
    final focus = ((30 - _timeLeft) ~/ 4).isEven;
    return switch (widget.waifu.personality) {
      WaifuPersonality.tsundere => focus ? 1.25 : 0.75,
      WaifuPersonality.flirty => focus ? 1.20 : 0.80,
      WaifuPersonality.cheerful => focus ? 1.15 : 0.85,
      WaifuPersonality.shy => focus ? 1.05 : 0.90,
      WaifuPersonality.mysterious => 1.0,
    };
  }

  double get _waifuClaimChance {
    final base = switch (widget.difficulty) {
      Difficulty.easy => 0.30,
      Difficulty.normal => 0.40,
      Difficulty.hard => 0.50,
    };
    var chance = (base + 0.03 * _escalationBucket) * _attentionFactor;
    if (widget.difficulty != Difficulty.easy) {
      // Rubber-band on claim sharpness (normal/hard only).
      final diff = _playerScore - _waifuScore;
      if (diff >= 2) {
        chance *= 1.10;
      } else if (diff <= -2) {
        chance *= 0.92;
      }
    }
    if (chance > 0.85) return 0.85;
    return chance < 0.05 ? 0.05 : chance;
  }

  /// Personality trait + hesitation/burst for her claim delay, mysterious
  /// late surge by elapsed time, and the normal/hard rubber-band. Easy only
  /// honours shy ×1.08 — nothing suddenly speeds her up there.
  double _humanDelayMultiplier() {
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
        if (roll < 0.08) m *= 1.35;
      case WaifuPersonality.tsundere:
        if (roll < 0.15) m *= 0.82;
      case WaifuPersonality.flirty:
        if (_waifuScore - _playerScore >= 2 && roll < 0.20) m *= 1.25;
      case WaifuPersonality.cheerful:
        if (roll < 0.10) m *= 0.88;
      case WaifuPersonality.mysterious:
        final elapsed = 30 - _timeLeft;
        final lateSteps = ((elapsed - 15) ~/ 5).clamp(0, 6);
        m *= 1 - 0.02 * lateSteps;
    }
    final diff = _playerScore - _waifuScore;
    if (diff >= 2) {
      m *= 0.94;
    } else if (diff <= -2) {
      m *= 1.06;
    }
    return m;
  }

  int _drawWaifuDelayMs() {
    final (lo, hi, floorMs) = switch (widget.difficulty) {
      Difficulty.easy => (950, 1250, 800),
      Difficulty.normal => (800, 1050, 650),
      Difficulty.hard => (650, 900, 500),
    };
    final base = lo + _rnd.nextInt(hi - lo + 1);
    final human = (base - _escalationBucket * 25) * _humanDelayMultiplier();
    final rounded = human.round();
    if (rounded < floorMs) return floorMs;
    return rounded > hi ? hi : rounded;
  }

  /// Fires once per crossing of a 3-point lead: rival ahead by 3+ →
  /// onAIWin, player ahead by 3+ → onPlayerThreat. Re-arms inside the band.
  void _announceLeads() {
    final cb = widget.onDialogue;
    if (cb == null) return;
    final diff = _playerScore - _waifuScore;
    if (diff >= 3 && !_saidPlayerLead) {
      _saidPlayerLead = true;
      cb(DialogueTrigger.onPlayerThreat);
    } else if (diff <= -3 && !_saidAiLead) {
      _saidAiLead = true;
      cb(DialogueTrigger.onAIWin);
    }
    if (diff < 3) _saidPlayerLead = false;
    if (diff > -3) _saidAiLead = false;
  }

  @override
  void initState() {
    super.initState();
    _scheduleNextSpawn();
    _countTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _ended) return;
      setState(() {
        if (_timeLeft > 0) _timeLeft--;
      });
      if (_timeLeft <= 0) _end();
    });
  }

  @override
  void dispose() {
    _spawnTimer?.cancel();
    _countTimer?.cancel();
    _endTimer?.cancel();
    for (final timer in _heartTimers) {
      timer?.cancel();
    }
    for (final timer in _flashTimers) {
      timer?.cancel();
    }
    super.dispose();
  }

  /// Chained spawn timer: base interval per difficulty, jitter drawn once
  /// per spawn (±15% on easy, ±30% on normal/hard), shrinking with escalation.
  void _scheduleNextSpawn() {
    if (_ended || !mounted) return;
    _spawnTimer?.cancel();
    final shrink = (1 - 0.02 * _escalationBucket).clamp(0.75, 1.0);
    final spread = widget.difficulty == Difficulty.easy ? 0.15 : 0.30;
    final jitter = 1 - spread + _rnd.nextDouble() * 2 * spread;
    final delayMs = (_baseSpawnMs * shrink * jitter).round();
    _spawnTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted || _ended) return;
      _spawnHeart();
      _scheduleNextSpawn();
    });
  }

  void _spawnHeart() {
    if (_ended || !mounted) return;
    final inactive = [
      for (int i = 0; i < _cells; i++)
        if (!_active[i]) i,
    ];
    if (inactive.isEmpty) return;
    final cell = inactive[_rnd.nextInt(inactive.length)];

    // One outcome drawn per heart, used by its single resolution timer.
    final willClaim = _rnd.nextDouble() < _waifuClaimChance;
    final delay = willClaim
        ? Duration(milliseconds: _drawWaifuDelayMs())
        : _heartLifetime;
    _spawnCount++;
    final gen = ++_heartGen[cell];
    _heartTimers[cell]?.cancel();
    _flashTimers[cell]?.cancel();

    setState(() {
      _active[cell] = true;
      _waifuClaimed[cell] = false;
    });
    _heartTimers[cell] = Timer(delay, () {
      _resolveHeart(cell, gen, willClaim);
    });
  }

  void _resolveHeart(int cell, int gen, bool willClaim) {
    if (!mounted || _ended || gen != _heartGen[cell] || !_active[cell]) {
      return;
    }
    if (!willClaim) {
      setState(() => _active[cell] = false);
      return;
    }
    setState(() {
      _active[cell] = false;
      _waifuClaimed[cell] = true;
      _waifuScore++;
      _playerStreak = 0;
    });
    _announceLeads();
    _flashTimers[cell] = Timer(const Duration(milliseconds: 300), () {
      if (!mounted || _ended || gen != _heartGen[cell] || _active[cell]) {
        return;
      }
      setState(() => _waifuClaimed[cell] = false);
    });
  }

  void _onTap(int cell) {
    if (_ended || !mounted || !_active[cell]) return;
    // Invalidate + cancel this heart's pending resolution.
    _heartGen[cell]++;
    _heartTimers[cell]?.cancel();
    _heartTimers[cell] = null;
    _flashTimers[cell]?.cancel();
    unawaited(AppHaptics.light());
    setState(() {
      _active[cell] = false;
      _playerScore++;
      _playerStreak++;
    });
    _announceLeads();
  }

  void _end() {
    if (_ended) return;
    _ended = true;
    _spawnTimer?.cancel();
    _countTimer?.cancel();
    for (final timer in _heartTimers) {
      timer?.cancel();
    }
    for (final timer in _flashTimers) {
      timer?.cancel();
    }
    // Tie on score counts as a loss.
    final won = _playerScore > _waifuScore;
    _endTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      widget.onGameEnd(won);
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
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _WBChip(
                label:
                    '👤 $_playerScore'
                    '${_playerStreak >= 3 ? ' 🔥$_playerStreak' : ''}',
                color: color,
              ),
              _WBChip(
                label: '⏱ ${_timeLeft}s',
                color: _timeLeft <= 10
                    ? AppColors.danger
                    : AppColors.textSecondary,
              ),
              _WBChip(
                label: '${widget.waifu.emoji} $_waifuScore',
                color: AppColors.primary,
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 6),
          Text(
            l10n.mg4_tapHeartsBeforeName(widget.waifu.name),
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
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
                  itemCount: _cells,
                  itemBuilder: (ctx, i) {
                    final isActive = _active[i];
                    final isWaifu = _waifuClaimed[i];

                    return GestureDetector(
                      onTap: () => _onTap(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          color: isActive
                              ? color.withValues(alpha: 0.22)
                              : isWaifu
                              ? Colors.pinkAccent.withValues(alpha: 0.22)
                              : Colors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 150),
                            child: isActive
                                ? Text(
                                    '❤️',
                                    key: const ValueKey('h'),
                                    style: const TextStyle(fontSize: 36),
                                  ).animate().scaleXY(
                                    begin: 0.5,
                                    end: 1.0,
                                    duration: 200.ms,
                                    curve: Curves.elasticOut,
                                  )
                                : isWaifu
                                ? Text(
                                    widget.waifu.emoji,
                                    key: const ValueKey('w'),
                                    style: const TextStyle(fontSize: 28),
                                  )
                                : const SizedBox.shrink(key: ValueKey('e')),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WBChip extends StatelessWidget {
  final String label;
  final Color color;
  const _WBChip({required this.label, required this.color});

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

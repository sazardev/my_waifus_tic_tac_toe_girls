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

/// Color Territory 🗺️
/// 5×5 grid. Tap unclaimed cells (pink = yours). Waifu auto-claims on an
/// interval by difficulty (easy ≈950ms, normal ≈750ms, hard ≈600ms, jitter
/// ±15% easy / ±30% normal-hard) that shrinks as she claims more cells.
/// 25-second timer. Most cells when time runs out wins; a tie counts as a loss.
///
/// Humanized rival: per-tick personality traits (hesitations, bursts,
/// theatrical pauses, a mysterious late surge), a fast double-step after an
/// occasional pause, and a normal/hard-only rubber-band by cell lead.
/// Every tick is clamped to [55%, 180%] of the difficulty base interval.
class ColorTerritoryGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const ColorTerritoryGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<ColorTerritoryGame> createState() => _ColorTerritoryGameState();
}

enum _Owner { none, player, waifu }

class _ColorTerritoryGameState extends State<ColorTerritoryGame> {
  static const _size = 5;
  static const _total = _size * _size; // 25

  late List<_Owner> _grid;
  int _timeLeft = 25;
  bool _ended = false;
  int _playerStreak = 0;
  bool _justPaused = false;
  bool _saidAiLead = false;
  bool _saidPlayerLead = false;

  final Random _rnd = Random();
  Timer? _waifuTimer;
  Timer? _countTimer;
  Timer? _endTimer;

  int get _baseWaifuMs => switch (widget.difficulty) {
    Difficulty.easy => 950,
    Difficulty.normal => 750,
    Difficulty.hard => 600,
  };

  @override
  void initState() {
    super.initState();
    _grid = List.filled(_total, _Owner.none);
    _scheduleWaifuClaim();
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
    _waifuTimer?.cancel();
    _countTimer?.cancel();
    _endTimer?.cancel();
    super.dispose();
  }

  /// Per-tick human multiplier: personality trait + hesitation/burst event,
  /// a fast double-step (×0.85) right after a pause tick, mysterious late
  /// surge by elapsed time, and the normal/hard rubber-band by cell lead.
  /// Easy only honours shy ×1.08 — no bursts, no band.
  double _tickMultiplier(int playerCells, int waifuCells) {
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
    var paused = false;
    final roll = _rnd.nextDouble();
    switch (p) {
      case WaifuPersonality.shy:
        if (roll < 0.08) {
          m *= 1.35;
          paused = true;
        }
      case WaifuPersonality.tsundere:
        if (roll < 0.15) m *= 0.82;
      case WaifuPersonality.flirty:
        if (waifuCells - playerCells >= 2 && roll < 0.20) {
          m *= 1.25;
          paused = true;
        }
      case WaifuPersonality.cheerful:
        if (roll < 0.10) m *= 0.88;
      case WaifuPersonality.mysterious:
        final elapsed = 25 - _timeLeft;
        final lateSteps = ((elapsed - 12) ~/ 4).clamp(0, 6);
        m *= 1 - 0.02 * lateSteps;
    }
    final diff = playerCells - waifuCells;
    if (diff >= 2) {
      m *= 0.94;
    } else if (diff <= -2) {
      m *= 1.06;
    }
    if (_justPaused) m *= 0.85; // quick double-step after a pause
    _justPaused = paused;
    return m;
  }

  /// Fires once per crossing of a 3-cell lead (rival → onAIWin, player →
  /// onPlayerThreat); re-arms when the lead drops back under 3.
  void _announceLeads(int playerCells, int waifuCells) {
    final cb = widget.onDialogue;
    if (cb == null) return;
    final diff = playerCells - waifuCells;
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

  /// Next rival tick: base interval per difficulty, jitter drawn once for
  /// this tick (±15% easy, ±30% normal/hard), shrinking 2.5% per cell she
  /// already owns (floor 70%), times the human tick multiplier and clamped
  /// to [55%, 180%] of the base interval.
  void _scheduleWaifuClaim() {
    if (_ended || !mounted) return;
    _waifuTimer?.cancel();
    final waifuCount = _grid.where((c) => c == _Owner.waifu).length;
    final playerCount = _grid.where((c) => c == _Owner.player).length;
    final escalation = (1 - 0.025 * waifuCount).clamp(0.7, 1.0);
    final spread = widget.difficulty == Difficulty.easy ? 0.15 : 0.30;
    final jitter = 1 - spread + _rnd.nextDouble() * 2 * spread;
    final rawMs =
        _baseWaifuMs *
        escalation *
        jitter *
        _tickMultiplier(playerCount, waifuCount);
    final minMs = _baseWaifuMs * 0.55;
    final maxMs = _baseWaifuMs * 1.8;
    final delayMs = rawMs < minMs
        ? minMs.round()
        : rawMs > maxMs
        ? maxMs.round()
        : rawMs.round();
    _waifuTimer = Timer(Duration(milliseconds: delayMs), _waifuClaim);
  }

  void _waifuClaim() {
    if (_ended || !mounted) return;
    final unclaimed = [
      for (int i = 0; i < _total; i++)
        if (_grid[i] == _Owner.none) i,
    ];
    if (unclaimed.isEmpty) {
      _end();
      return;
    }
    final pick = unclaimed[_rnd.nextInt(unclaimed.length)];
    setState(() {
      _grid[pick] = _Owner.waifu;
      _playerStreak = 0;
    });
    _announceLeads(
      _grid.where((c) => c == _Owner.player).length,
      _grid.where((c) => c == _Owner.waifu).length,
    );
    if (!_grid.contains(_Owner.none)) {
      _end();
    } else {
      _scheduleWaifuClaim();
    }
  }

  void _onTap(int idx) {
    if (_ended || !mounted || _grid[idx] != _Owner.none) return;
    unawaited(AppHaptics.light());
    setState(() {
      _grid[idx] = _Owner.player;
      _playerStreak++;
    });
    _announceLeads(
      _grid.where((c) => c == _Owner.player).length,
      _grid.where((c) => c == _Owner.waifu).length,
    );
    // Check if all claimed
    if (!_grid.contains(_Owner.none)) _end();
  }

  void _end() {
    if (_ended) return;
    _ended = true;
    _waifuTimer?.cancel();
    _countTimer?.cancel();
    final playerCount = _grid.where((c) => c == _Owner.player).length;
    final waifuCount = _grid.where((c) => c == _Owner.waifu).length;
    // Tie on cells counts as a loss.
    final won = playerCount > waifuCount;
    _endTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;
    final playerCount = _grid.where((c) => c == _Owner.player).length;
    final waifuCount = _grid.where((c) => c == _Owner.waifu).length;
    final unclaimed = _total - playerCount - waifuCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _TerChip(
                label:
                    '🟣 ${l10n.mg4_you}: $playerCount'
                    '${_playerStreak >= 3 ? ' 🔥$_playerStreak' : ''}',
                color: color,
              ),
              _TerChip(
                label: '⏱ ${_timeLeft}s',
                color: _timeLeft <= 8
                    ? AppColors.danger
                    : AppColors.textSecondary,
              ),
              _TerChip(
                label:
                    '${widget.waifu.emoji} ${widget.waifu.name}: $waifuCount',
                color: AppColors.primary,
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 6),
          Text(
            l10n.mg4_cellsLeftClaimMore(unclaimed, widget.waifu.name),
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
                    crossAxisCount: _size,
                    crossAxisSpacing: 5,
                    mainAxisSpacing: 5,
                  ),
                  itemCount: _total,
                  itemBuilder: (ctx, idx) {
                    final owner = _grid[idx];
                    final isPlayer = owner == _Owner.player;
                    final isWaifu = owner == _Owner.waifu;
                    final cellColor = isPlayer
                        ? color
                        : isWaifu
                        ? AppColors.primary
                        : AppColors.surface;

                    return GestureDetector(
                      onTap: () => _onTap(idx),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        decoration: BoxDecoration(
                          color: cellColor.withValues(
                            alpha: isPlayer || isWaifu ? 0.55 : 1.0,
                          ),
                          borderRadius: BorderRadius.circular(
                            AppColors.radiusSm,
                          ),
                        ),
                        child: isPlayer
                            ? const Center(
                                child: Text(
                                  '💜',
                                  style: TextStyle(fontSize: 18),
                                ),
                              )
                            : isWaifu
                            ? Center(
                                child: Text(
                                  widget.waifu.emoji,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              )
                            : null,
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

class _TerChip extends StatelessWidget {
  final String label;
  final Color color;
  const _TerChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppColors.radiusSm),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

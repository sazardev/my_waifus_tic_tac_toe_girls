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

/// Tile Race 🏁
/// 8 tiles labeled 1–8, scrambled. Tap them in order 1→8.
/// Waifu advances 1 step per interval by difficulty (easy 3.2s, normal 2.6s,
/// hard 2.1s, jitter ±15% easy / ±30% normal-hard), accelerating as she
/// progresses. Race to finish all 8 first.
///
/// Humanized rival: per-step personality traits (hesitations, bursts,
/// theatrical pauses, a mysterious surge after halfway), a quick double-step
/// after an occasional pause, and a normal/hard-only rubber-band by progress
/// lead. Every step is clamped to [55%, 180%] of the difficulty base step.
class TileRaceGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const TileRaceGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<TileRaceGame> createState() => _TileRaceGameState();
}

class _TileRaceGameState extends State<TileRaceGame> {
  static const _count = 8;

  int get _baseWaifuStepMs => switch (widget.difficulty) {
    Difficulty.easy => 3200,
    Difficulty.normal => 2600,
    Difficulty.hard => 2100,
  };

  late List<int> _tiles; // shuffled 1-8
  int _nextTap = 1; // player's next expected number
  int _waifuProgress = 0; // how many steps waifu has done (0-8)
  bool _ended = false;
  int? _wrongFlash; // tile value that was wrong-tapped
  int _playerStreak = 0;
  bool _justPaused = false;
  bool _saidAiMatchPoint = false;
  bool _saidPlayerThreat = false;

  final Random _rnd = Random();
  Timer? _waifuTimer;
  Timer? _wrongTimer;
  Timer? _endTimer;

  @override
  void initState() {
    super.initState();
    _tiles = List.generate(_count, (i) => i + 1)..shuffle(_rnd);
    _scheduleWaifuStep();
  }

  @override
  void dispose() {
    _waifuTimer?.cancel();
    _wrongTimer?.cancel();
    _endTimer?.cancel();
    super.dispose();
  }

  /// Per-step human multiplier: personality trait + hesitation/burst event,
  /// a quick double-step (×0.85) right after a pause step, mysterious surge
  /// after halfway (her own progress), and the normal/hard rubber-band by
  /// progress lead. Easy only honours shy ×1.08 — no bursts, no band.
  double _stepMultiplier() {
    final p = widget.waifu.personality;
    if (widget.difficulty == Difficulty.easy) {
      return p == WaifuPersonality.shy ? 1.08 : 1.0;
    }
    final playerProgress = _nextTap - 1;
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
        if (_waifuProgress - playerProgress >= 2 && roll < 0.20) {
          m *= 1.25;
          paused = true;
        }
      case WaifuPersonality.cheerful:
        if (roll < 0.10) m *= 0.88;
      case WaifuPersonality.mysterious:
        final lateSteps = (_waifuProgress - _count ~/ 2).clamp(0, 6);
        m *= 1 - 0.02 * lateSteps;
    }
    final diff = playerProgress - _waifuProgress;
    if (diff >= 2) {
      m *= 0.94;
    } else if (diff <= -2) {
      m *= 1.06;
    }
    if (_justPaused) m *= 0.85; // quick double-step after a pause
    _justPaused = paused;
    return m;
  }

  /// Next rival step: base interval per difficulty, shrunk 4% per step she
  /// has already taken (floor 70%), with jitter drawn once per step (±15%
  /// easy, ±30% normal/hard), times the human step multiplier and clamped
  /// to [55%, 180%] of the base step. The progress shown is exactly the
  /// steps whose timers have fired.
  void _scheduleWaifuStep() {
    if (_ended || !mounted) return;
    _waifuTimer?.cancel();
    final shrink = (1 - 0.04 * _waifuProgress).clamp(0.7, 1.0);
    final spread = widget.difficulty == Difficulty.easy ? 0.15 : 0.30;
    final jitter = 1 - spread + _rnd.nextDouble() * 2 * spread;
    final rawMs = _baseWaifuStepMs * shrink * jitter * _stepMultiplier();
    final minMs = _baseWaifuStepMs * 0.55;
    final maxMs = _baseWaifuStepMs * 1.8;
    final delayMs = rawMs < minMs
        ? minMs.round()
        : rawMs > maxMs
        ? maxMs.round()
        : rawMs.round();
    _waifuTimer = Timer(Duration(milliseconds: delayMs), () {
      if (_ended || !mounted) return;
      setState(() => _waifuProgress++);
      // Rival on match point (6/8): one gloat line.
      if (_waifuProgress >= 6 && !_saidAiMatchPoint) {
        _saidAiMatchPoint = true;
        widget.onDialogue?.call(DialogueTrigger.onAIWin);
      }
      if (_waifuProgress >= _count) {
        _end(won: false);
      } else {
        _scheduleWaifuStep();
      }
    });
  }

  void _onTap(int val) {
    if (_ended || !mounted) return;
    if (val == _nextTap) {
      unawaited(AppHaptics.light());
      setState(() {
        _nextTap++;
        _wrongFlash = null;
        _playerStreak++;
      });
      // Player ahead by 2+ steps or on match point (6/8): one threat line.
      final playerProgress = _nextTap - 1;
      if (!_saidPlayerThreat &&
          (playerProgress >= 6 || playerProgress - _waifuProgress >= 2)) {
        _saidPlayerThreat = true;
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      }
      if (_nextTap > _count) _end(won: true);
    } else {
      unawaited(AppHaptics.medium());
      setState(() {
        _wrongFlash = val;
        _playerStreak = 0;
      });
      _wrongTimer?.cancel();
      _wrongTimer = Timer(const Duration(milliseconds: 300), () {
        if (!mounted || _ended) return;
        setState(() => _wrongFlash = null);
      });
    }
  }

  void _end({required bool won}) {
    if (_ended) return;
    _ended = true;
    _waifuTimer?.cancel();
    _wrongTimer?.cancel();
    _endTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;
    final playerProgress = _nextTap - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          // Progress bars
          Row(
            children: [
              const SizedBox(width: 4),
              Text(
                '👤',
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  // Localized tween: the bar glides to each new step instead
                  // of snapping, without rebuilding the rest of the screen.
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: playerProgress / _count),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    builder: (ctx, value, _) => LinearProgressIndicator(
                      value: value,
                      backgroundColor: AppColors.surfaceRaised,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$playerProgress/$_count',
                style: GoogleFonts.plusJakartaSans(color: color, fontSize: 12),
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 6),
          Row(
            children: [
              const SizedBox(width: 4),
              Text(widget.waifu.emoji, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: _waifuProgress / _count),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    builder: (ctx, value, _) => LinearProgressIndicator(
                      value: value,
                      backgroundColor: AppColors.surfaceRaised,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                      minHeight: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$_waifuProgress/$_count',
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.primary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _nextTap <= _count
                ? '${l10n.mg4_tapTileNext(_nextTap)}'
                      '${_playerStreak >= 3 ? ' 🔥$_playerStreak' : ''}'
                : l10n.mg4_done,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          // Tiles grid
          Expanded(
            child: Center(
              child: SizedBox(
                width: 300,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1,
                  ),
                  itemCount: _count,
                  itemBuilder: (ctx, i) {
                    final val = _tiles[i];
                    final isDone = val < _nextTap;
                    final isNext = val == _nextTap;
                    final isWrong = _wrongFlash == val;

                    return GestureDetector(
                      onTap: () => _onTap(val),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        decoration: BoxDecoration(
                          color: isDone
                              ? Colors.greenAccent.withValues(alpha: 0.2)
                              : isWrong
                              ? Colors.redAccent.withValues(alpha: 0.35)
                              : isNext
                              ? color.withValues(alpha: 0.28)
                              : color.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: isDone
                              ? const Text('✅', style: TextStyle(fontSize: 26))
                              : Text(
                                  '$val',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w800,
                                    color: isWrong
                                        ? Colors.white
                                        : isNext
                                        ? Colors.white
                                        : Colors.white54,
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
            l10n.mg4_finishBeforeName(widget.waifu.name),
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

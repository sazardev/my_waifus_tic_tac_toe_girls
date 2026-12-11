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

/// Card Battle 🃏
/// 9 rounds. Player picks 1 of 3 emoji cards (each has a hidden value 1–5).
/// Waifu picks too: on easy she picks purely at random (never spots the best
/// card). On normal/hard she reads every value with perception error (noise
/// by personality — shy misreads most, mysterious least — slightly sharper
/// in late rounds and when trailing by 2+) and takes the best perceived
/// card, which keeps her overall strength near the previous rounds' levels.
/// Higher value wins the round, equal values draw. Win 4 on easy, 5 else.
///
/// Tell (normal/hard): while she is "choosing", her emoji turns 😏 when the
/// card she has settled on is a 5 — an attentive player can read her.
class CardBattleGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const CardBattleGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<CardBattleGame> createState() => _CardBattleGameState();
}

const _cardEmojis = ['🌸', '⭐', '🎀', '💫', '🌈', '🍬', '🐱', '🎵', '✨'];

enum _CardOutcome { none, playerWon, waifuWon, draw }

class _CardBattleGameState extends State<CardBattleGame> {
  static const _totalRounds = 9;

  /// Round wins that end the battle: easy is decided sooner (first to 4).
  int get _winsNeeded => widget.difficulty == Difficulty.easy ? 4 : 5;

  int _round = 0;
  int _playerWins = 0;
  int _waifuWins = 0;
  int _playerStreak = 0;
  bool _ended = false;
  bool _revealed = false;
  _CardOutcome _resultOutcome = _CardOutcome.none;
  int _resultStreak = 0;
  int _resultPlayerValue = 0;
  int _resultWaifuValue = 0;

  final Random _rnd = Random();
  Timer? _pendingTimer;

  late List<int> _handValues;
  late List<String> _handEmojis;
  int? _playerPick;
  int _waifuPick = 0;
  int _waifuValue = 0;

  @override
  void initState() {
    super.initState();
    _dealHand();
  }

  @override
  void dispose() {
    _pendingTimer?.cancel();
    super.dispose();
  }

  /// Perception-error amplitude for her card reading (normal/hard only).
  /// Base noise is calibrated by simulation so P(picking a best card) stays
  /// around the previous behaviour (normal ≈0.47, hard ≈0.57 averaged over
  /// personalities): shy ×1.6 misreads most, mysterious ×0.5 least. She
  /// reads slightly sharper in late rounds and when trailing by 2+ rounds.
  double get _perceptionNoise {
    final base = widget.difficulty == Difficulty.hard ? 7.0 : 10.0;
    final pers = switch (widget.waifu.personality) {
      WaifuPersonality.shy => 1.6,
      WaifuPersonality.tsundere => 1.25,
      WaifuPersonality.flirty => 1.0,
      WaifuPersonality.cheerful => 0.9,
      WaifuPersonality.mysterious => 0.5,
    };
    var k = base * pers;
    k *= 1 - 0.03 * _round.clamp(0, 8); // sharper as rounds advance
    final diff = _playerWins - _waifuWins;
    if (diff >= 2) {
      k *= 0.85; // trailing: concentrates
    } else if (diff <= -2) {
      k *= 1.15; // leading: relaxes / misreads more
    }
    return k;
  }

  /// Her pick for this hand, decided when the hand is dealt (so the 😏 tell
  /// below is reliable). Easy: pure random. Normal/hard: argmax of perceived
  /// values (true value ± perception noise).
  int _decideWaifuPick() {
    if (widget.difficulty == Difficulty.easy) {
      return _rnd.nextInt(3);
    }
    final noise = _perceptionNoise;
    var bestIdx = 0;
    var bestScore = double.negativeInfinity;
    for (var i = 0; i < _handValues.length; i++) {
      final perceived = _handValues[i] + (_rnd.nextDouble() * 2 - 1) * noise;
      if (perceived > bestScore) {
        bestScore = perceived;
        bestIdx = i;
      }
    }
    return bestIdx;
  }

  /// Smug tell while she "chooses": her settled card is a 5 (normal/hard).
  bool get _tellSmug =>
      widget.difficulty != Difficulty.easy && !_revealed && _waifuValue == 5;

  void _dealHand() {
    // 3 cards with values 1-5; re-deal an all-equal hand (a forced draw).
    do {
      _handValues = List.generate(3, (_) => 1 + _rnd.nextInt(5));
    } while (_handValues[0] == _handValues[1] &&
        _handValues[1] == _handValues[2]);
    // Pick 3 random emojis without repeating
    final shuffled = [..._cardEmojis]..shuffle(_rnd);
    _handEmojis = shuffled.take(3).toList();
    _playerPick = null;
    _revealed = false;
    _resultOutcome = _CardOutcome.none;
    _resultStreak = 0;
    // Her pick (and its hidden value) is settled now, before the reveal.
    _waifuPick = _decideWaifuPick();
    _waifuValue = _handValues[_waifuPick];
  }

  void _onCardTap(int cardIdx) {
    if (_revealed || _ended || _playerPick != null || !mounted) return;
    final playerValue = _handValues[cardIdx];
    final playerWon = playerValue > _waifuValue;
    final draw = playerValue == _waifuValue;

    unawaited(playerWon ? AppHaptics.light() : AppHaptics.medium());
    setState(() {
      _playerPick = cardIdx;
      _revealed = true;
      _resultPlayerValue = playerValue;
      _resultWaifuValue = _waifuValue;
      if (playerWon) {
        _playerWins++;
        _playerStreak++;
        _resultOutcome = _CardOutcome.playerWon;
        _resultStreak = _playerStreak;
      } else if (!draw) {
        _waifuWins++;
        _playerStreak = 0;
        _resultOutcome = _CardOutcome.waifuWon;
        _resultStreak = 0;
      } else {
        _playerStreak = 0;
        _resultOutcome = _CardOutcome.draw;
        _resultStreak = 0;
      }
    });

    // Rival took the round → onAIWin; player ahead by 2+ or on match point
    // → onPlayerThreat. Draws stay silent.
    final cb = widget.onDialogue;
    if (cb != null && !draw) {
      if (!playerWon) {
        cb(DialogueTrigger.onAIWin);
      } else if (_playerWins - _waifuWins >= 2 ||
          _playerWins == _winsNeeded - 1) {
        cb(DialogueTrigger.onPlayerThreat);
      }
    }

    _round++;
    _pendingTimer?.cancel();
    if (_playerWins >= _winsNeeded ||
        _waifuWins >= _winsNeeded ||
        _round >= _totalRounds) {
      _ended = true;
      final won = _playerWins >= _winsNeeded || _playerWins > _waifuWins;
      _pendingTimer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        widget.onGameEnd(won);
      });
    } else {
      _pendingTimer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted || _ended) return;
        setState(_dealHand);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;
    final resultText = switch (_resultOutcome) {
      _CardOutcome.none => '',
      _CardOutcome.playerWon =>
        '${l10n.mg4_youWinRound}${_resultStreak >= 2 ? ' 🔥$_resultStreak' : ''} '
            '${l10n.mg4_cardScore(_resultPlayerValue, _resultWaifuValue)}',
      _CardOutcome.waifuWon => l10n.mg4_cardWaifuWins(
        widget.waifu.name,
        _resultWaifuValue,
        _resultPlayerValue,
      ),
      _CardOutcome.draw =>
        '${l10n.drawResult}! 🤝 '
            '${l10n.mg4_cardScore(_resultPlayerValue, _resultWaifuValue)}',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          // Score bar
          Row(
            children: [
              _CardChip(label: '👤 $_playerWins', color: color),
              Expanded(
                child: Text(
                  l10n.roundOf(_round + 1, _totalRounds),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textLight,
                    fontSize: 13,
                  ),
                ),
              ),
              _CardChip(
                label: '${widget.waifu.emoji} $_waifuWins',
                color: AppColors.primary,
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 16),

          // Waifu section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppColors.radiusMd),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 😏 tell: while choosing, a smug face means her settled
                // card is a 5 (normal/hard only; never on easy).
                Text(
                  _tellSmug ? '😏' : widget.waifu.emoji,
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    _revealed
                        ? '${_handEmojis[_waifuPick]} '
                              '${l10n.mg4_cardValue(_waifuValue)}'
                        : l10n.mg4_isChoosing(widget.waifu.name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Result
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _resultOutcome != _CardOutcome.none
                ? Text(
                    resultText,
                    key: ValueKey(resultText),
                    style: GoogleFonts.plusJakartaSans(
                      color: _resultOutcome == _CardOutcome.playerWon
                          ? AppColors.success
                          : AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ).animate().fadeIn().slideY(begin: -0.3, end: 0)
                : const SizedBox(key: ValueKey('empty'), height: 20),
          ),
          const SizedBox(height: 12),

          // Player cards
          Text(
            _playerPick == null ? l10n.mg4_pickYourCard : l10n.mg4_youChose,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(3, (i) {
              final isPicked = _playerPick == i;
              final isWaifuPick = _revealed && _waifuPick == i;
              return GestureDetector(
                onTap: () => _onCardTap(i),
                child:
                    AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 90,
                          height: 120,
                          decoration: BoxDecoration(
                            color: isPicked
                                ? color.withValues(alpha: 0.35)
                                : isWaifuPick
                                ? AppColors.primary.withValues(alpha: 0.25)
                                : color.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(
                              AppColors.radiusMd,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _handEmojis[i],
                                style: const TextStyle(fontSize: 36),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _revealed ? '${_handValues[i]}' : '?',
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w800,
                                  color: _revealed
                                      ? Colors.white
                                      : Colors.white54,
                                  fontSize: 22,
                                ),
                              ),
                            ],
                          ),
                        )
                        .animate(target: isPicked ? 1 : 0)
                        .scaleXY(begin: 0.92, end: 1.0, duration: 150.ms),
              );
            }),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _CardChip extends StatelessWidget {
  final String label;
  final Color color;
  const _CardChip({required this.label, required this.color});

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

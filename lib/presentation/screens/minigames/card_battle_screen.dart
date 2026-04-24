import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Card Battle 🃏
/// 9 rounds. Player picks 1 of 3 emoji cards (each has a hidden value 1–5).
/// Waifu also picks randomly. Higher value wins the round. Win 5 rounds.
class CardBattleGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const CardBattleGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<CardBattleGame> createState() => _CardBattleGameState();
}

const _cardEmojis = ['🌸', '⭐', '🎀', '💫', '🌈', '🍬', '🐱', '🎵', '✨'];

class _CardBattleGameState extends State<CardBattleGame> {
  static const _totalRounds = 9;
  static const _winsNeeded = 5;

  int _round = 0;
  int _playerWins = 0;
  int _waifuWins = 0;
  bool _ended = false;
  bool _revealed = false;
  String _resultText = '';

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

  void _dealHand() {
    final rnd = Random();
    // 3 cards with values 1-5
    _handValues = List.generate(3, (_) => 1 + rnd.nextInt(5));
    // Pick 3 random emojis without repeating
    final shuffled = [..._cardEmojis]..shuffle(rnd);
    _handEmojis = shuffled.take(3).toList();
    _playerPick = null;
    _revealed = false;
    _resultText = '';
    _waifuValue = 0;
  }

  void _onCardTap(int cardIdx) {
    if (_revealed || _ended || _playerPick != null) return;
    final rnd = Random();
    _waifuPick = rnd.nextInt(3);
    _waifuValue = _handValues[_waifuPick];
    final playerValue = _handValues[cardIdx];

    setState(() {
      _playerPick = cardIdx;
      _revealed = true;
      if (playerValue > _waifuValue) {
        _playerWins++;
        _resultText = 'You win! 🎉 ($playerValue vs $_waifuValue)';
      } else if (_waifuValue > playerValue) {
        _waifuWins++;
        _resultText =
            '${widget.waifu.name} wins! 😏 ($_waifuValue vs $playerValue)';
      } else {
        _resultText = 'Draw! 🤝 ($playerValue vs $_waifuValue)';
      }
    });

    _round++;
    if (_playerWins >= _winsNeeded ||
        _waifuWins >= _winsNeeded ||
        _round >= _totalRounds) {
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) {
          _ended = true;
          widget.onGameEnd(
            _playerWins >= _winsNeeded || (_playerWins > _waifuWins),
          );
        }
      });
    } else {
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) setState(_dealHand);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.waifu.primaryColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          // Score bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _CardChip(label: '👤 $_playerWins', color: color),
              Text(
                'Round ${_round + 1}/$_totalRounds',
                style: GoogleFonts.nunito(color: Colors.white54, fontSize: 13),
              ),
              _CardChip(
                label: '${widget.waifu.emoji} $_waifuWins',
                color: Colors.pinkAccent,
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 16),

          // Waifu section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.pinkAccent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.pinkAccent.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(widget.waifu.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
                Text(
                  _revealed
                      ? '${_handEmojis[_waifuPick]} (value: $_waifuValue)'
                      : '${widget.waifu.name} is choosing... 🤔',
                  style: GoogleFonts.nunito(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Result
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _resultText.isNotEmpty
                ? Text(
                    _resultText,
                    key: ValueKey(_resultText),
                    style: GoogleFonts.nunito(
                      color: _resultText.startsWith('You')
                          ? Colors.greenAccent
                          : Colors.pinkAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ).animate().fadeIn().slideY(begin: -0.3, end: 0)
                : const SizedBox(key: ValueKey('empty'), height: 20),
          ),
          const SizedBox(height: 12),

          // Player cards
          Text(
            _playerPick == null ? 'Pick your card!' : 'You chose:',
            style: GoogleFonts.nunito(color: Colors.white60, fontSize: 13),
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
                                ? Colors.pinkAccent.withValues(alpha: 0.25)
                                : color.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isPicked
                                  ? color
                                  : isWaifuPick
                                  ? Colors.pinkAccent
                                  : color.withValues(alpha: 0.35),
                              width: isPicked ? 3 : 2,
                            ),
                            boxShadow: isPicked
                                ? [
                                    BoxShadow(
                                      color: color.withValues(alpha: 0.5),
                                      blurRadius: 14,
                                    ),
                                  ]
                                : null,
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
                                style: GoogleFonts.pacifico(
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
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: GoogleFonts.nunito(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

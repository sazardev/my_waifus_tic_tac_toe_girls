import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Number Duel 🔢
/// 3×3 grid of numbers 1–9. A target is shown. Tap it before the waifu (auto after 800ms).
/// 10 rounds. Win 6 rounds to win.
class NumberDuelGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const NumberDuelGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<NumberDuelGame> createState() => _NumberDuelGameState();
}

class _NumberDuelGameState extends State<NumberDuelGame> {
  static const _totalRounds = 10;
  static const _winsNeeded = 6;

  int _round = 0;
  int _playerWins = 0;
  int _waifuWins = 0;
  bool _ended = false;
  bool _roundActive = false;
  int _target = 1;
  int? _tapResult; // index tapped (or -1 for waifu)
  String _resultText = '';

  late List<int> _grid; // shuffled 1-9
  Timer? _waifuTimer;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 600), _nextRound);
  }

  @override
  void dispose() {
    _waifuTimer?.cancel();
    super.dispose();
  }

  void _nextRound() {
    if (!mounted || _ended) return;
    _waifuTimer?.cancel();
    final rnd = Random();
    _grid = List.generate(9, (i) => i + 1)..shuffle(rnd);
    _target = 1 + rnd.nextInt(9);
    final waifuDelay = 700 + rnd.nextInt(300); // 700–1000ms

    setState(() {
      _roundActive = true;
      _tapResult = null;
      _resultText = '';
    });

    _waifuTimer = Timer(Duration(milliseconds: waifuDelay), () {
      if (_roundActive && mounted) {
        _resolveRound(playerWon: false);
      }
    });
  }

  void _onCellTap(int idx) {
    if (!_roundActive || _ended) return;
    if (_grid[idx] != _target) return; // wrong number — no effect
    _waifuTimer?.cancel();
    _resolveRound(playerWon: true);
  }

  void _resolveRound({required bool playerWon}) {
    if (!mounted || !_roundActive) return;
    setState(() {
      _roundActive = false;
      _tapResult = playerWon ? _grid.indexOf(_target) : -1;
      if (playerWon) {
        _playerWins++;
        _resultText = 'You got it! 🎉';
      } else {
        _waifuWins++;
        _resultText = '${widget.waifu.name} was faster! 😤';
      }
    });
    _round++;
    if (_playerWins >= _winsNeeded ||
        _waifuWins >= _winsNeeded ||
        _round >= _totalRounds) {
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        _ended = true;
        widget.onGameEnd(
          _playerWins >= _winsNeeded || _playerWins > _waifuWins,
        );
      });
    } else {
      Future.delayed(const Duration(milliseconds: 1300), _nextRound);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.waifu.primaryColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NDChip(label: '👤 $_playerWins', color: color),
              Text(
                'Round ${_round + 1}/$_totalRounds',
                style: GoogleFonts.nunito(color: Colors.white54, fontSize: 13),
              ),
              _NDChip(
                label: '${widget.waifu.emoji} $_waifuWins',
                color: Colors.pinkAccent,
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
                    color: color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.4),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Text(
                    'Tap: $_target',
                    style: GoogleFonts.pacifico(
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
            child: _resultText.isNotEmpty
                ? Text(
                    _resultText,
                    key: ValueKey(_resultText + _round.toString()),
                    style: GoogleFonts.nunito(
                      color: _resultText.startsWith('You')
                          ? Colors.greenAccent
                          : Colors.pinkAccent,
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
                              ? Colors.greenAccent.withValues(alpha: 0.35)
                              : isWaifuHit
                              ? Colors.pinkAccent.withValues(alpha: 0.35)
                              : isTarget && _roundActive
                              ? color.withValues(alpha: 0.15)
                              : Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: wasHit
                                ? Colors.greenAccent
                                : isWaifuHit
                                ? Colors.pinkAccent
                                : isTarget && _roundActive
                                ? color.withValues(alpha: 0.6)
                                : Colors.white.withValues(alpha: 0.15),
                            width: (wasHit || isWaifuHit) ? 3 : 1.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$val',
                            style: GoogleFonts.pacifico(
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
            'Find & tap the target number first!',
            style: GoogleFonts.nunito(color: Colors.white30, fontSize: 11),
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

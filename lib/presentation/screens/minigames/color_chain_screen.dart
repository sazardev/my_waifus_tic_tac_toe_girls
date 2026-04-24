import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

/// Color Chain — all colors in the sequence are shown SIMULTANEOUSLY for 2.5 s,
/// then hidden. Player reproduces the order by tapping. Start 4 colors → 8.
/// Win 6 rounds = win. Wrong tap = round lost. 3 round losses = game lose.
class ColorChainGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const ColorChainGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<ColorChainGame> createState() => _ColorChainGameState();
}

enum _Phase { showing, inputting, result }

class _ColorChainGameState extends State<ColorChainGame> {
  static const _roundsToWin = 6;
  static const _maxFails = 3;
  static const _showDuration = Duration(milliseconds: 2500);
  static const _baseLength = 4;

  final _rnd = Random();
  final _palette = const [
    Color(0xFF7EC8E3), // ice blue
    Color(0xFFFF8FAB), // pink
    Color(0xFFFFD700), // gold
    Color(0xFF66C7A5), // mint
    Color(0xFF9B72CF), // purple
    Color(0xFFFF8C61), // orange
  ];

  int _round = 0;
  int _roundsWon = 0;
  int _fails = 0;
  _Phase _phase = _Phase.showing;
  List<int> _sequence = [];
  List<int> _playerInput = [];
  bool _ended = false;
  String _feedback = '';

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  void _startRound() {
    final len = _baseLength + _round;
    final capped = len.clamp(_baseLength, 8);
    _sequence = List.generate(capped, (_) => _rnd.nextInt(_palette.length));
    _playerInput = [];
    _feedback = '';
    setState(() => _phase = _Phase.showing);

    Timer(_showDuration, () {
      if (!mounted) return;
      setState(() => _phase = _Phase.inputting);
    });
  }

  void _onColorTap(int colorIdx) {
    if (_phase != _Phase.inputting || _ended) return;
    _playerInput.add(colorIdx);

    final pos = _playerInput.length - 1;
    if (_playerInput[pos] != _sequence[pos]) {
      // Wrong
      _fails++;
      setState(() {
        _feedback = '💔 Wrong! It was ${_colorName(_sequence[pos])}';
        _phase = _Phase.result;
      });
      if (_fails >= _maxFails) {
        Future.delayed(
          const Duration(milliseconds: 1000),
          () => _endGame(false),
        );
        return;
      }
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (!mounted) return;
        _round++;
        _startRound();
      });
      return;
    }

    if (_playerInput.length == _sequence.length) {
      _roundsWon++;
      setState(() {
        _feedback = '✨ Round $_roundsWon/$_roundsToWin!';
        _phase = _Phase.result;
      });
      if (_roundsWon >= _roundsToWin) {
        Future.delayed(
          const Duration(milliseconds: 1000),
          () => _endGame(true),
        );
        return;
      }
      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        _round++;
        _startRound();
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

  String _colorName(int idx) =>
      ['Ice Blue', 'Pink', 'Gold', 'Mint', 'Purple', 'Orange'][idx % 6];

  @override
  Widget build(BuildContext context) {
    final waifu = widget.waifu;
    final color = waifu.primaryColor;
    final seqLen = (_baseLength + _round).clamp(_baseLength, 8);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        children: [
          // ── Round progress ─────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: List.generate(
                  _roundsToWin,
                  (i) => Container(
                    width: 28,
                    height: 8,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: i < _roundsWon ? color : Colors.white12,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: i < _roundsWon
                          ? [
                              BoxShadow(
                                color: color.withValues(alpha: 0.5),
                                blurRadius: 6,
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
              ),
              Row(
                children: List.generate(
                  _maxFails,
                  (i) => Icon(
                    i < _fails ? Icons.favorite_border : Icons.favorite,
                    color: i < _fails ? Colors.white24 : Colors.redAccent,
                    size: 20,
                  ),
                ),
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 12),

          // ── Phase label ────────────────────────────────────────────
          AnimatedSwitcher(
            duration: 250.ms,
            child: Text(
              _phase == _Phase.showing
                  ? 'Remember the order! ($seqLen colors)'
                  : _phase == _Phase.inputting
                  ? 'Reproduce the sequence!'
                  : _feedback,
              key: ValueKey(_phase),
              style: GoogleFonts.pacifico(
                color: _phase == _Phase.result
                    ? (_feedback.startsWith('✨')
                          ? Colors.greenAccent
                          : Colors.redAccent)
                    : color,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 16),

          // ── Sequence display (during showing phase) ─────────────────
          if (_phase == _Phase.showing)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: List.generate(
                _sequence.length,
                (i) => Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _palette[_sequence[i]],
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: _palette[_sequence[i]].withValues(alpha: 0.5),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: GoogleFonts.nunito(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ).animate().fadeIn(duration: 300.ms),

          // ── Player input display ─────────────────────────────────────
          if (_phase == _Phase.inputting)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: List.generate(_sequence.length, (i) {
                final filled = i < _playerInput.length;
                return Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: filled
                        ? _palette[_playerInput[i]]
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: filled
                          ? _palette[_playerInput[i]]
                          : Colors.white24,
                    ),
                  ),
                );
              }),
            ),

          const SizedBox(height: 20),

          // ── Color buttons ─────────────────────────────────────────
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: List.generate(_palette.length, (i) {
                final isActive = _phase == _Phase.inputting;
                return GestureDetector(
                  onTap: isActive ? () => _onColorTap(i) : null,
                  child: AnimatedContainer(
                    duration: 200.ms,
                    decoration: BoxDecoration(
                      color: _palette[i].withValues(
                        alpha: isActive ? 0.6 : 0.25,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _palette[i],
                        width: isActive ? 2.5 : 1,
                      ),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: _palette[i].withValues(alpha: 0.3),
                                blurRadius: 10,
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        _colorName(i),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.nunito(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

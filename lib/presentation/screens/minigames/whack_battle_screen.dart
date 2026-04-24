import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Whack Battle 🐹
/// 3×3 grid. Hearts pop up for 1.2s each. Tap to score. Waifu auto-taps (50% chance)
/// after 700ms. 30s timer. Win if player score > waifu score at the end.
class WhackBattleGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const WhackBattleGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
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

  Timer? _spawnTimer;
  Timer? _countTimer;

  @override
  void initState() {
    super.initState();
    // Spawn a new heart every 600ms
    _spawnTimer = Timer.periodic(
      const Duration(milliseconds: 600),
      (_) => _spawnHeart(),
    );
    _countTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _timeLeft--);
      if (_timeLeft <= 0) _end();
    });
  }

  @override
  void dispose() {
    _spawnTimer?.cancel();
    _countTimer?.cancel();
    super.dispose();
  }

  void _spawnHeart() {
    if (_ended || !mounted) return;
    final inactive = [
      for (int i = 0; i < _cells; i++)
        if (!_active[i]) i,
    ];
    if (inactive.isEmpty) return;
    final cell = inactive[Random().nextInt(inactive.length)];
    setState(() {
      _active[cell] = true;
      _waifuClaimed[cell] = false;
    });

    // Waifu auto-tap: 50% chance after 700ms
    final willClaim = Random().nextBool();
    Timer(const Duration(milliseconds: 700), () {
      if (!mounted || !_active[cell]) return;
      if (willClaim) {
        setState(() {
          _active[cell] = false;
          _waifuClaimed[cell] = true;
          _waifuScore++;
        });
        // Brief waifu indicator
        Future.delayed(const Duration(milliseconds: 350), () {
          if (mounted) setState(() => _waifuClaimed[cell] = false);
        });
      } else {
        // Heart disappears after full duration
        Timer(const Duration(milliseconds: 500), () {
          if (mounted && _active[cell]) setState(() => _active[cell] = false);
        });
      }
    });
  }

  void _onTap(int cell) {
    if (_ended || !_active[cell]) return;
    setState(() {
      _active[cell] = false;
      _playerScore++;
    });
  }

  void _end() {
    if (_ended) return;
    _ended = true;
    _spawnTimer?.cancel();
    _countTimer?.cancel();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) widget.onGameEnd(_playerScore > _waifuScore);
    });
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
              _WBChip(label: '👤 $_playerScore', color: color),
              _WBChip(
                label: '⏱ ${_timeLeft}s',
                color: _timeLeft <= 10 ? Colors.redAccent : Colors.white70,
              ),
              _WBChip(
                label: '${widget.waifu.emoji} $_waifuScore',
                color: Colors.pinkAccent,
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 6),
          Text(
            'Tap hearts before ${widget.waifu.name} does!',
            style: GoogleFonts.nunito(color: Colors.white54, fontSize: 12),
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
                          border: Border.all(
                            color: isActive
                                ? color
                                : isWaifu
                                ? Colors.pinkAccent
                                : Colors.white.withValues(alpha: 0.1),
                            width: (isActive || isWaifu) ? 2.5 : 1.0,
                          ),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.5),
                                    blurRadius: 14,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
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
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: GoogleFonts.nunito(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

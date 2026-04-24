import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Reaction Duel ⚔️
/// 5 rounds. A "TAP!" signal appears after a random delay.
/// Player must tap before the waifu auto-reacts. Win 3 rounds to win.
class ReactionDuelGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const ReactionDuelGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<ReactionDuelGame> createState() => _ReactionDuelGameState();
}

enum _Phase { waiting, ready, result }

class _ReactionDuelGameState extends State<ReactionDuelGame> {
  static const _totalRounds = 5;
  static const _winsNeeded = 3;

  int _round = 0;
  int _playerWins = 0;
  int _waifuWins = 0;
  _Phase _phase = _Phase.waiting;
  String _message = 'Get ready...';
  String _roundResult = '';
  int _playerMs = 0;
  int _waifuMs = 0;
  bool _ended = false;
  bool _playerTapped = false;

  Timer? _delayTimer;
  Timer? _waifuTimer;
  DateTime? _goTime;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 600), _startRound);
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _waifuTimer?.cancel();
    super.dispose();
  }

  void _startRound() {
    if (!mounted || _ended) return;
    final delay = 1200 + Random().nextInt(2000); // 1.2s–3.2s
    final waifuReact = 450 + Random().nextInt(500); // 450–950ms after GO

    setState(() {
      _phase = _Phase.waiting;
      _message = 'Wait for it... 👀';
      _playerTapped = false;
      _roundResult = '';
    });

    _delayTimer = Timer(Duration(milliseconds: delay), () {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.ready;
        _message = 'TAP NOW! ⚡';
        _goTime = DateTime.now();
      });
      // Waifu auto-reacts
      _waifuTimer = Timer(Duration(milliseconds: waifuReact), () {
        if (_phase == _Phase.ready && !_playerTapped) {
          _resolveRound(
            playerWon: false,
            pMs: waifuReact + 50,
            wMs: waifuReact,
          );
        }
      });
    });
  }

  void _onPlayerTap() {
    if (_phase != _Phase.ready || _playerTapped || _ended) return;
    _playerTapped = true;
    _waifuTimer?.cancel();
    final elapsed = DateTime.now().difference(_goTime!).inMilliseconds;
    final waifuMs = 450 + Random().nextInt(500);
    _resolveRound(playerWon: elapsed < waifuMs, pMs: elapsed, wMs: waifuMs);
  }

  void _onEarlyTap() {
    if (_phase != _Phase.waiting || _ended) return;
    _delayTimer?.cancel();
    setState(() {
      _roundResult = 'Too early! 😤 Round to waifu';
      _phase = _Phase.result;
      _waifuWins++;
    });
    _afterRound();
  }

  void _resolveRound({
    required bool playerWon,
    required int pMs,
    required int wMs,
  }) {
    if (!mounted) return;
    setState(() {
      _playerMs = pMs;
      _waifuMs = wMs;
      _phase = _Phase.result;
      if (playerWon) {
        _playerWins++;
        _roundResult = 'You win! 🎉 ${pMs}ms vs ${wMs}ms';
      } else {
        _waifuWins++;
        _roundResult = '${widget.waifu.name} wins! 😏 ${wMs}ms vs ${pMs}ms';
      }
    });
    _afterRound();
  }

  void _afterRound() {
    _round++;
    if (_playerWins >= _winsNeeded ||
        _waifuWins >= _winsNeeded ||
        _round >= _totalRounds) {
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        _ended = true;
        widget.onGameEnd(_playerWins >= _winsNeeded);
      });
    } else {
      Future.delayed(const Duration(milliseconds: 1400), _startRound);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.waifu.primaryColor;
    final isReady = _phase == _Phase.ready;
    final isWaiting = _phase == _Phase.waiting;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          // Score bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _DuelChip(label: '👤 You: $_playerWins', color: color),
              Text(
                'Round ${_round + 1}/$_totalRounds',
                style: GoogleFonts.nunito(color: Colors.white54, fontSize: 13),
              ),
              _DuelChip(
                label:
                    '${widget.waifu.emoji} ${widget.waifu.name}: $_waifuWins',
                color: Colors.pinkAccent,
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
                      ? Colors.greenAccent.withValues(alpha: 0.18)
                      : isWaiting
                      ? color.withValues(alpha: 0.06)
                      : color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isReady
                        ? Colors.greenAccent
                        : color.withValues(alpha: 0.35),
                    width: isReady ? 3 : 1.5,
                  ),
                  boxShadow: isReady
                      ? [
                          BoxShadow(
                            color: Colors.greenAccent.withValues(alpha: 0.4),
                            blurRadius: 24,
                            spreadRadius: 4,
                          ),
                        ]
                      : null,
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
                        _message,
                        style: GoogleFonts.pacifico(
                          color: isReady ? Colors.greenAccent : Colors.white70,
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
          if (_roundResult.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _roundResult,
                style: GoogleFonts.nunito(
                  color: _roundResult.startsWith('You')
                      ? Colors.greenAccent
                      : Colors.pinkAccent,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.3, end: 0),
            ),

          const SizedBox(height: 8),
          Text(
            'Tap when you see ⚡ TAP NOW!',
            style: GoogleFonts.nunito(color: Colors.white30, fontSize: 11),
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
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5)),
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

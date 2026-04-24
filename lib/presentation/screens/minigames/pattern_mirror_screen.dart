import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

/// Rei's mini-game: a 4×4 grid is lit up for 3 seconds, then hidden.
/// Recreate ≥70% of the lit cells to win. 3 rounds in a row = win.
class PatternMirrorGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const PatternMirrorGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
  });

  @override
  State<PatternMirrorGame> createState() => _PatternMirrorGameState();
}

enum _Phase { showing, hidden, result }

class _PatternMirrorGameState extends State<PatternMirrorGame> {
  static const _gridSize = 4;
  static const _totalCells = _gridSize * _gridSize;
  static const _showDuration = Duration(seconds: 3);
  static const _litCount = 8; // cells lit per round
  static const _winThreshold = 0.7;
  static const _roundsNeeded = 3;

  late List<bool> _target;
  late List<bool> _player;
  _Phase _phase = _Phase.showing;
  int _roundsWon = 0;
  bool _ended = false;
  double _accuracy = 0;
  Timer? _phaseTimer;

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  @override
  void dispose() {
    _phaseTimer?.cancel();
    super.dispose();
  }

  void _startRound() {
    final rnd = Random();
    final indices = List.generate(_totalCells, (i) => i)..shuffle(rnd);
    _target = List.filled(_totalCells, false);
    for (int i = 0; i < _litCount; i++) {
      _target[indices[i]] = true;
    }
    _player = List.filled(_totalCells, false);

    setState(() => _phase = _Phase.showing);

    _phaseTimer = Timer(_showDuration, () {
      if (!mounted) return;
      setState(() => _phase = _Phase.hidden);
    });
  }

  void _onCellTap(int index) {
    if (_phase != _Phase.hidden || _ended) return;
    setState(() => _player[index] = !_player[index]);
  }

  void _submit() {
    if (_phase != _Phase.hidden || _ended) return;
    _phaseTimer?.cancel();

    int correct = 0;
    for (int i = 0; i < _totalCells; i++) {
      if (_player[i] && _target[i]) correct++;
    }
    final acc = correct / _litCount;

    setState(() {
      _accuracy = acc;
      _phase = _Phase.result;
    });

    if (acc >= _winThreshold) {
      _roundsWon++;
      if (_roundsWon >= _roundsNeeded) {
        Future.delayed(
          const Duration(milliseconds: 1200),
          () => _endGame(true),
        );
        return;
      }
    }

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      _startRound();
    });
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) widget.onGameEnd(won);
    });
  }

  @override
  Widget build(BuildContext context) {
    final waifu = widget.waifu;
    final color = waifu.primaryColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(
        children: [
          // ── Rounds bar ────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_roundsNeeded, (i) {
              final done = i < _roundsWon;
              return Container(
                width: 32,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: done ? color : Colors.white12,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: done
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.5),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
                ),
              );
            }),
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 8),

          // ── Phase label ───────────────────────────────────────────────────
          Text(
            _phase == _Phase.showing
                ? 'Memorise the pattern…'
                : _phase == _Phase.hidden
                ? 'Recreate it!'
                : _accuracy >= _winThreshold
                ? '✨ ${(_accuracy * 100).round()}% correct!'
                : '💔 ${(_accuracy * 100).round()}% — try again',
            style: GoogleFonts.pacifico(
              color: _phase == _Phase.result
                  ? (_accuracy >= _winThreshold
                        ? Colors.greenAccent
                        : Colors.redAccent)
                  : color,
              fontSize: 18,
            ),
            textAlign: TextAlign.center,
          ).animate(key: ValueKey(_phase)).fadeIn(duration: 250.ms),

          const SizedBox(height: 16),

          // ── Grid ─────────────────────────────────────────────────────────
          AspectRatio(
            aspectRatio: 1,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _gridSize,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
              ),
              itemCount: _totalCells,
              itemBuilder: (_, i) {
                final showTarget = _phase == _Phase.showing;
                final showResult = _phase == _Phase.result;

                final lit = showTarget
                    ? _target[i]
                    : showResult
                    ? _target[i]
                    : _player[i];

                final correct = showResult && _target[i] && _player[i];
                final wrong = showResult && !_target[i] && _player[i];
                final missed = showResult && _target[i] && !_player[i];

                Color cellColor;
                if (correct) {
                  cellColor = Colors.greenAccent.withValues(alpha: 0.6);
                } else if (wrong) {
                  cellColor = Colors.redAccent.withValues(alpha: 0.5);
                } else if (missed) {
                  cellColor = Colors.orange.withValues(alpha: 0.4);
                } else if (lit) {
                  cellColor = color.withValues(alpha: 0.7);
                } else {
                  cellColor = Colors.white.withValues(alpha: 0.06);
                }

                return GestureDetector(
                  onTap: () => _onCellTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: cellColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: lit
                            ? color.withValues(alpha: 0.6)
                            : Colors.white12,
                      ),
                      boxShadow: lit && !showResult
                          ? [
                              BoxShadow(
                                color: color.withValues(alpha: 0.4),
                                blurRadius: 8,
                              ),
                            ]
                          : null,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // ── Submit button (only in hidden phase) ──────────────────────────
          if (_phase == _Phase.hidden)
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 36,
                  vertical: 14,
                ),
              ),
              child: Text(
                'Submit',
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ).animate().fadeIn(duration: 300.ms)
          else
            Text(
              'Win $_roundsNeeded rounds with ≥${(_winThreshold * 100).round()}% accuracy.',
              style: GoogleFonts.nunito(color: Colors.white38, fontSize: 12),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}

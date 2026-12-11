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

/// Color Chain — all colors in the sequence are shown SIMULTANEOUSLY, then
/// hidden. Player reproduces the order by tapping. Sequence grows each round.
/// Win [_roundsToWin] rounds = win. Wrong tap = round lost.
/// [_maxFails] round losses = game lose.
class ColorChainGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const ColorChainGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<ColorChainGame> createState() => _ColorChainGameState();
}

enum _Phase { showing, inputting, result }

class _ColorChainGameState extends State<ColorChainGame> {
  // Difficulty scaling (ronda 2): easy claramente amable (3 rondas, 6 fallos,
  // 5.2 s, secuencias de 3→4); normal = easy anterior; hard = normal anterior.
  int get _roundsToWin => switch (widget.difficulty) {
    Difficulty.easy => 3,
    Difficulty.normal => 4,
    Difficulty.hard => 4,
  };
  int get _maxFails => switch (widget.difficulty) {
    Difficulty.easy => 6,
    Difficulty.normal => 5,
    Difficulty.hard => 4,
  };
  Duration get _showDuration => switch (widget.difficulty) {
    Difficulty.easy => const Duration(milliseconds: 5200),
    Difficulty.normal => const Duration(milliseconds: 4400),
    Difficulty.hard => const Duration(milliseconds: 3600),
  };
  int get _baseLength => switch (widget.difficulty) {
    Difficulty.easy => 3,
    Difficulty.normal => 3,
    Difficulty.hard => 3,
  };
  int get _maxLength => switch (widget.difficulty) {
    Difficulty.easy => 4,
    Difficulty.normal => 5,
    Difficulty.hard => 6,
  };

  int get _seqLength => (_baseLength + _round).clamp(_baseLength, _maxLength);

  final _rnd = Random();
  final _palette = const [
    Color(0xFF7EC8E3), // ice blue
    Color(0xFFFF8FAB), // pink
    Color(0xFFE3B959), // gold
    Color(0xFF66C7A5), // mint
    Color(0xFF9B72CF), // purple
    Color(0xFFFF8C61), // orange
  ];

  int _round = 0;
  int _roundsWon = 0;
  int _fails = 0;
  // Rondas seguidas ganadas / perdidas, para las reacciones de la waifu.
  int _roundWinStreak = 0;
  int _roundFailStreak = 0;
  _Phase _phase = _Phase.showing;
  List<int> _sequence = [];
  List<int> _playerInput = [];
  bool _ended = false;
  String _feedback = '';

  Timer? _showTimer;
  Timer? _pendingTimer;

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  @override
  void dispose() {
    _showTimer?.cancel();
    _pendingTimer?.cancel();
    super.dispose();
  }

  /// Single cancellable delayed transition (next round / end of game).
  void _schedule(Duration delay, VoidCallback action) {
    _pendingTimer?.cancel();
    _pendingTimer = Timer(delay, () {
      if (!mounted) return;
      action();
    });
  }

  void _startRound() {
    // No immediate repeats: a repeated colour would make positions ambiguous.
    _sequence = [];
    for (var i = 0; i < _seqLength; i++) {
      var idx = _rnd.nextInt(_palette.length);
      while (_sequence.isNotEmpty && idx == _sequence.last) {
        idx = _rnd.nextInt(_palette.length);
      }
      _sequence.add(idx);
    }
    _playerInput = [];
    _feedback = '';
    setState(() => _phase = _Phase.showing);

    _showTimer?.cancel();
    _showTimer = Timer(_showDuration, () {
      if (!mounted || _ended) return;
      setState(() => _phase = _Phase.inputting);
    });
  }

  void _onColorTap(AppLocalizations l10n, int colorIdx) {
    if (_phase != _Phase.inputting || _ended) return;
    _playerInput.add(colorIdx);

    final pos = _playerInput.length - 1;
    if (_playerInput[pos] != _sequence[pos]) {
      // Wrong
      AppHaptics.medium();
      _fails++;
      _roundWinStreak = 0;
      _roundFailStreak++;
      setState(() {
        _feedback =
            '💔 ${l10n.mg2_colorWrongItWas(_colorName(l10n, _sequence[pos]))}';
        _phase = _Phase.result;
      });
      if (_fails >= _maxFails) {
        _schedule(const Duration(milliseconds: 650), () => _endGame(false));
        return;
      }
      // Dos rondas perdidas seguidas: la waifu anima (el shell throttlea).
      if (_roundFailStreak == 2) {
        widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
      }
      _schedule(const Duration(milliseconds: 650), () {
        if (_ended) return;
        _round++;
        _startRound();
      });
      return;
    }

    AppHaptics.light();
    if (_playerInput.length == _sequence.length) {
      _roundsWon++;
      _roundFailStreak = 0;
      _roundWinStreak++;
      setState(() {
        _feedback = '✨ ${l10n.roundOf(_roundsWon, _roundsToWin)}!';
        _phase = _Phase.result;
      });
      if (_roundsWon >= _roundsToWin) {
        _schedule(const Duration(milliseconds: 700), () => _endGame(true));
        return;
      }
      // Racha ≥ 3 o a una ronda de ganar la partida (sin ser la ronda final:
      // el diálogo de victoria lo pone el shell al terminar).
      if (_roundWinStreak >= 3 || _roundsWon == _roundsToWin - 1) {
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      }
      _schedule(const Duration(milliseconds: 700), () {
        if (_ended) return;
        _round++;
        _startRound();
      });
    }
  }

  void _endGame(bool won) {
    if (_ended) return;
    _ended = true;
    _showTimer?.cancel();
    _schedule(const Duration(milliseconds: 300), () => widget.onGameEnd(won));
  }

  String _colorName(AppLocalizations l10n, int idx) => [
    l10n.mg2_colorIceBlue,
    l10n.mg2_colorPink,
    l10n.mg2_colorGold,
    l10n.mg2_colorMint,
    l10n.mg2_colorPurple,
    l10n.mg2_colorOrange,
  ][idx % 6];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final waifu = widget.waifu;
    final color = waifu.primaryColor;
    final seqLen = _seqLength;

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
                      color: i < _roundsWon ? color : AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              Row(
                children: List.generate(
                  _maxFails,
                  (i) => Icon(
                    i < _fails ? Icons.favorite_border : Icons.favorite,
                    color: i < _fails ? AppColors.textLight : AppColors.danger,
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
                  ? l10n.mg2_colorRememberOrder(seqLen)
                  : _phase == _Phase.inputting
                  ? l10n.mg2_colorReproduceSequence
                  : _feedback,
              key: ValueKey(_phase),
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                color: _phase == _Phase.result
                    ? (_feedback.startsWith('✨')
                          ? AppColors.success
                          : AppColors.danger)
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
                    borderRadius: BorderRadius.circular(AppColors.radiusSm),
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: GoogleFonts.plusJakartaSans(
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
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: filled
                        ? _palette[_playerInput[i]]
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppColors.radiusSm),
                  ),
                );
              }),
            ),

          const SizedBox(height: 20),

          // ── Color buttons ─────────────────────────────────────────
          // Bloqueados fuera de `inputting` (onTap null + AbsorbPointer) y
          // atenuados extra durante `showing`, para que se vea que aún no
          // se puede tocar.
          Expanded(
            child: AbsorbPointer(
              absorbing: _phase != _Phase.inputting,
              child: GridView.count(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: List.generate(_palette.length, (i) {
                  final isActive = _phase == _Phase.inputting;
                  return GestureDetector(
                    onTap: isActive ? () => _onColorTap(l10n, i) : null,
                    child: AnimatedContainer(
                      duration: 200.ms,
                      decoration: BoxDecoration(
                        color: _palette[i].withValues(
                          alpha: isActive
                              ? 0.6
                              : _phase == _Phase.showing
                              ? 0.15
                              : 0.25,
                        ),
                        borderRadius: BorderRadius.circular(AppColors.radiusMd),
                      ),
                      child: Center(
                        child: Text(
                          _colorName(l10n, i),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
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
          ),
        ],
      ),
    );
  }
}

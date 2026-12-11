import 'dart:math';
import 'package:flutter/material.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';

/// Color Paint 🖌️
/// Zones in a 2-column grid are each labeled 1–3. Three color buttons at bottom.
/// Select a color and tap zones to paint them. Win when every zone matches
/// its target color. Zone count scales with [Difficulty] with a calibration
/// shift: normal is the original 6 zones, hard matches the former normal,
/// and the new easy keeps 6 zones plus a hint (see below). Zone rule:
/// label 1 = pink, 2 = blue, 3 = yellow.
class ColorPaintGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;
  final Difficulty difficulty;
  final ValueChanged<DialogueTrigger>? onDialogue;

  const ColorPaintGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
    this.difficulty = Difficulty.normal,
    this.onDialogue,
  });

  @override
  State<ColorPaintGame> createState() => _ColorPaintGameState();
}

class _ColorPaintGameState extends State<ColorPaintGame> {
  static const _palette = [
    Color(0xFFFF6B9D), // pink  → zone 1
    Color(0xFF6BC5FF), // blue  → zone 2
    Color(0xFFFFD86B), // yellow → zone 3
  ];
  // Cada zona tiene UN color objetivo (0/1/2) mostrado por su etiqueta
  // numerada; el reparto está balanceado y se baraja en cada partida,
  // así que ninguna zona queda ambigua ni repetida de forma trivial.
  static const _zoneEmojis = ['1️⃣', '2️⃣', '3️⃣'];

  // Desplazamiento: normal = easy anterior (6 zonas), hard = normal
  // anterior (8 zonas). El easy nuevo mantiene 6 zonas y compensa con
  // la ayuda de brillo (abajo), sin fallos penalizados.
  int get _zoneCount => switch (widget.difficulty) {
    Difficulty.easy => 6,
    Difficulty.normal => 6,
    Difficulty.hard => 8,
  };

  late List<int> _zoneTargets;
  // Current painted color per zone (-1 = unpainted)
  late List<int> _painted;
  int _selectedColor = 0;
  bool _ended = false;
  final _rnd = Random();

  // Ayuda de easy: fallos acumulados por zona y zona en brillo temporal.
  late List<int> _failCounts;
  int? _glowZone;
  int _glowToken = 0;

  // Aciertos y fallos de pintado seguidos: disparan el diálogo.
  int _streak = 0;
  int _wrongStreak = 0;

  List<int> _buildZoneTargets() {
    final multiset = switch (widget.difficulty) {
      Difficulty.easy => [0, 1, 2, 0, 1, 2],
      Difficulty.normal => [0, 1, 2, 0, 1, 2],
      Difficulty.hard => [0, 1, 2, 0, 1, 2, 0, 1],
    };
    return multiset..shuffle(_rnd);
  }

  @override
  void initState() {
    super.initState();
    _zoneTargets = _buildZoneTargets();
    _painted = List.filled(_zoneCount, -1);
    _failCounts = List.filled(_zoneCount, 0);
  }

  void _selectColor(int i) {
    if (_ended || i == _selectedColor) return;
    AppHaptics.selection();
    setState(() => _selectedColor = i);
  }

  void _paintZone(int zoneIdx) {
    if (_ended) return;
    if (_painted[zoneIdx] == _selectedColor) return;
    setState(() => _painted[zoneIdx] = _selectedColor);
    final isCorrect = _painted[zoneIdx] == _zoneTargets[zoneIdx];
    if (isCorrect) {
      AppHaptics.light();
      _failCounts[zoneIdx] = 0;
      _streak++;
      _wrongStreak = 0;
    } else {
      AppHaptics.medium();
      _wrongStreak++;
      _streak = 0;
      // Ayuda easy: 3 fallos en la misma zona hacen brillar esa zona
      // 300 ms para invitar a releer su etiqueta. Sin penalización.
      if (widget.difficulty == Difficulty.easy) {
        _failCounts[zoneIdx]++;
        if (_failCounts[zoneIdx] >= 3) {
          _failCounts[zoneIdx] = 0;
          final token = ++_glowToken;
          setState(() => _glowZone = zoneIdx);
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted && token == _glowToken) {
              setState(() => _glowZone = null);
            }
          });
        }
      }
    }
    // Reacciones en hitos (el shell pone throttle). Repintar el MISMO
    // color ya sale por el return de arriba, así que el contador de
    // fallos del glow easy solo crece con pintados realmente distintos
    // (y el glow no revela el color correcto: no hay nada que
    // explotar). En la zona que completa el cuadro manda la victoria.
    if (isCorrect) {
      final correctCount = _painted
          .asMap()
          .entries
          .where((e) => e.value == _zoneTargets[e.key])
          .length;
      if (correctCount < _zoneTargets.length &&
          (_streak >= 3 || correctCount == _zoneTargets.length - 1)) {
        widget.onDialogue?.call(DialogueTrigger.onPlayerThreat);
      }
    } else if (_wrongStreak >= 2) {
      widget.onDialogue?.call(DialogueTrigger.onMiniGameIdle);
    }
    _checkWin();
  }

  void _checkWin() {
    if (_ended) return;
    final allCorrect = List.generate(
      _zoneTargets.length,
      (i) => _painted[i] == _zoneTargets[i],
    ).every((b) => b);
    if (allCorrect) {
      _ended = true;
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) widget.onGameEnd(true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paletteLabels = [
      '💗 ${l10n.mg3_colorPink}',
      '💙 ${l10n.mg3_colorBlue}',
      '💛 ${l10n.mg3_colorYellow}',
    ];
    final color = widget.waifu.primaryColor;
    final correct = List.generate(
      _zoneTargets.length,
      (i) => _painted[i] == _zoneTargets[i],
    ).where((b) => b).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(AppColors.radiusLg),
                ),
                child: Text(
                  '🎨 ${l10n.mg3_correctOfTotal(correct, _zoneTargets.length)}',
                  style: GoogleFonts.plusJakartaSans(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 12),
          Text(
            l10n.mg3_paintEachZoneInstruction,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  children: [
                    Text(_zoneEmojis[i], style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 4),
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: _palette[i],
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          // Zone grid (2 columns). El aspect ratio se deriva del espacio
          // disponible para que las 6/8 zonas quepan siempre sin overflow.
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                const cols = 2;
                const spacing = 12.0;
                final rows = (_zoneTargets.length / cols).ceil();
                final cellW =
                    (constraints.maxWidth - spacing * (cols - 1)) / cols;
                final cellH =
                    (constraints.maxHeight - spacing * (rows - 1)) / rows;
                final aspect = cellH > 0 ? cellW / cellH : 1.3;
                final emojiSize = cellH < 56 ? 22.0 : 30.0;
                return GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                    childAspectRatio: aspect,
                  ),
                  itemCount: _zoneTargets.length,
                  itemBuilder: (context, i) {
                    final targetIdx = _zoneTargets[i];
                    final paintedIdx = _painted[i];
                    final isCorrect = paintedIdx == targetIdx;
                    final isGlow = _glowZone == i;
                    final paintedColor = paintedIdx == -1
                        ? null
                        : _palette[paintedIdx];

                    return GestureDetector(
                      onTap: () => _paintZone(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        decoration: BoxDecoration(
                          color: paintedColor != null
                              ? paintedColor.withValues(
                                  alpha: isGlow
                                      ? 0.65
                                      : isCorrect
                                      ? 0.45
                                      : 0.25,
                                )
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(
                            AppColors.radiusLg,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Flexible: at large text scales the emoji text
                            // grows taller than a short cell; let it shrink
                            // instead of overflowing the cell.
                            Flexible(
                              child: Text(
                                isCorrect && paintedIdx != -1
                                    ? '✅'
                                    : _zoneEmojis[targetIdx],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: emojiSize),
                              ),
                            ),
                            if (paintedIdx == -1 && cellH >= 56)
                              Flexible(
                                child: Text(
                                  l10n.mg3_tapToPaint,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: AppColors.textLight,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          // Color palette buttons (flexibles: nunca desbordan en pantallas estrechas)
          Row(
            children: List.generate(3, (i) {
              final isSelected = _selectedColor == i;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => _selectColor(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: _palette[i].withValues(
                          alpha: isSelected ? 0.4 : 0.15,
                        ),
                        borderRadius: BorderRadius.circular(AppColors.radiusXl),
                      ),
                      child: Text(
                        paletteLabels[i],
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

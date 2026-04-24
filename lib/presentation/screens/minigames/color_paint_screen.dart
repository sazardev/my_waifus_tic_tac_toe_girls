import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Color Paint 🖌️
/// 6 zones in a 2×3 grid are each labeled 1–3. Three color buttons at bottom.
/// Select a color and tap zones to paint them. Win when all 6 zones match the target color.
/// Zone rule: label 1 = pink, 2 = blue, 3 = yellow.
class ColorPaintGame extends StatefulWidget {
  final WaifuModel waifu;
  final void Function(bool won) onGameEnd;

  const ColorPaintGame({
    super.key,
    required this.waifu,
    required this.onGameEnd,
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
  static const _paletteLabels = ['💗 Pink', '💙 Blue', '💛 Yellow'];

  // 6 zones, each assigned a target color index (0/1/2)
  // pattern: 1,2,3,2,1,3 → indices 0,1,2,1,0,2
  static const _zoneTargets = [0, 1, 2, 1, 0, 2];
  static const _zoneEmojis = ['1️⃣', '2️⃣', '3️⃣'];

  // Current painted color per zone (-1 = unpainted)
  late List<int> _painted;
  int _selectedColor = 0;
  bool _ended = false;

  @override
  void initState() {
    super.initState();
    _painted = List.filled(6, -1);
  }

  void _paintZone(int zoneIdx) {
    if (_ended) return;
    setState(() => _painted[zoneIdx] = _selectedColor);
    _checkWin();
  }

  void _checkWin() {
    final allCorrect = List.generate(
      6,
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
    final color = widget.waifu.primaryColor;
    final painted = _painted.where((p) => p != -1).length;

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
                  color: Colors.white.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '🎨 $painted / 6 painted',
                  style: GoogleFonts.nunito(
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
            'Paint each zone its correct color!',
            style: GoogleFonts.nunito(color: Colors.white54, fontSize: 13),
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
          // 2×3 zone grid
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: List.generate(6, (i) {
                final targetIdx = _zoneTargets[i];
                final paintedIdx = _painted[i];
                final isCorrect = paintedIdx == targetIdx;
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
                              alpha: isCorrect ? 0.45 : 0.25,
                            )
                          : Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isCorrect && paintedIdx != -1
                            ? Colors.greenAccent
                            : paintedColor ?? Colors.white24,
                        width: isCorrect && paintedIdx != -1 ? 3 : 2,
                      ),
                      boxShadow: isCorrect && paintedIdx != -1
                          ? [
                              BoxShadow(
                                color: _palette[targetIdx].withValues(
                                  alpha: 0.5,
                                ),
                                blurRadius: 12,
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isCorrect && paintedIdx != -1
                              ? '✅'
                              : _zoneEmojis[targetIdx],
                          style: const TextStyle(fontSize: 30),
                        ),
                        if (paintedIdx == -1)
                          Text(
                            'Tap to paint',
                            style: GoogleFonts.nunito(
                              color: Colors.white38,
                              fontSize: 10,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 10),
          // Color palette buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(3, (i) {
              final isSelected = _selectedColor == i;
              return GestureDetector(
                onTap: () => setState(() => _selectedColor = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _palette[i].withValues(
                      alpha: isSelected ? 0.4 : 0.15,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: _palette[i],
                      width: isSelected ? 3 : 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: _palette[i].withValues(alpha: 0.5),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    _paletteLabels[i],
                    style: GoogleFonts.nunito(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w400,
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

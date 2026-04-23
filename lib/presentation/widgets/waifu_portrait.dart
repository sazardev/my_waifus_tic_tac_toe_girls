import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

class WaifuPortrait extends StatelessWidget {
  final WaifuModel waifu;
  final double size;
  final bool glowing;
  final bool speaking;

  const WaifuPortrait({
    super.key,
    required this.waifu,
    this.size = 120,
    this.glowing = false,
    this.speaking = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget portrait = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            waifu.primaryColor.withAlpha(200),
            waifu.secondaryColor,
          ],
        ),
        border: Border.all(
          color: waifu.primaryColor,
          width: 3,
        ),
        boxShadow: glowing
            ? [
                BoxShadow(
                  color: waifu.primaryColor.withAlpha(120),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
              ]
            : null,
      ),
      child: ClipOval(
        child: Image.asset(
          waifu.portraitPath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholder(),
        ),
      ),
    );

    if (speaking) {
      portrait = portrait
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scale(
            begin: const Offset(1.0, 1.0),
            end: const Offset(1.04, 1.04),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
          );
    }

    return portrait;
  }

  Widget _placeholder() {
    return Container(
      color: waifu.primaryColor.withAlpha(80),
      child: Center(
        child: Text(
          waifu.emoji,
          style: TextStyle(fontSize: size * 0.45),
        ),
      ),
    );
  }
}


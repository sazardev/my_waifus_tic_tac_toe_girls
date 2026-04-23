import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/app_colors.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

class AnimatedBackground extends StatelessWidget {
  final WaifuModel? waifu;
  final Widget child;

  const AnimatedBackground({super.key, this.waifu, required this.child});

  @override
  Widget build(BuildContext context) {
    final c1 = waifu?.primaryColor ?? AppColors.primary;
    final c2 = waifu?.secondaryColor ?? AppColors.primaryLight;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Base gradient
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF1A0A15),
                const Color(0xFF2D1022),
                Color.lerp(const Color(0xFF0D0520), c1, 0.18)!,
              ],
            ),
          ),
        ),
        // Floating orbs
        ..._buildOrbs(c1, c2),
        // Stars
        _buildStars(),
        // Content
        child,
      ],
    );
  }

  List<Widget> _buildOrbs(Color c1, Color c2) => [
        Positioned(
          top: -80,
          right: -80,
          child: _Orb(color: c1.withAlpha(40), size: 300)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.15, 1.15),
                duration: const Duration(seconds: 4),
                curve: Curves.easeInOut,
              ),
        ),
        Positioned(
          bottom: -60,
          left: -60,
          child: _Orb(color: c2.withAlpha(50), size: 250)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.1, 1.1),
                duration: const Duration(seconds: 5),
                curve: Curves.easeInOut,
              ),
        ),
        Positioned(
          top: 200,
          left: 40,
          child: _Orb(color: c1.withAlpha(20), size: 150)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .move(
                begin: Offset.zero,
                end: const Offset(20, -30),
                duration: const Duration(seconds: 6),
                curve: Curves.easeInOut,
              ),
        ),
      ];

  Widget _buildStars() {
    return CustomPaint(
      painter: _StarPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _Orb extends StatelessWidget {
  final Color color;
  final double size;

  const _Orb({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, Colors.transparent],
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  static final _positions = List.generate(
    30,
    (i) => Offset(
      (i * 73 + 17) % 400 / 400,
      (i * 53 + 31) % 400 / 400,
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withAlpha(80);
    for (int i = 0; i < _positions.length; i++) {
      final radius = i % 3 == 0 ? 2.0 : 1.0;
      canvas.drawCircle(
        Offset(_positions[i].dx * size.width, _positions[i].dy * size.height),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => false;
}


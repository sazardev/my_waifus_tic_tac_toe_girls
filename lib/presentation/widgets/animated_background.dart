import 'package:flutter/material.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Fondo plano del sistema.
///
/// Color sólido apenas teñido por la waifu actual y una lluvia de
/// puntos casi imperceptible. Sin gradientes, sombras, bordes ni
/// animaciones continuas: no consume recursos mientras se lee o juega.
class AnimatedBackground extends StatelessWidget {
  final WaifuModel? waifu;
  final Widget child;

  const AnimatedBackground({super.key, this.waifu, required this.child});

  @override
  Widget build(BuildContext context) {
    final tint = waifu?.primaryColor ?? AppColors.primary;
    final base = Color.lerp(AppColors.bgDark, tint, 0.05)!;

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: base),
        const _StarField(),
        child,
      ],
    );
  }
}

/// Puntos diminutos y tenues, como polvo de estrellas. Estático.
class _StarField extends StatelessWidget {
  const _StarField();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _StarPainter(), child: const SizedBox.expand());
  }
}

class _StarPainter extends CustomPainter {
  static final _positions = List.generate(
    26,
    (i) => Offset(((i * 73 + 17) % 400) / 400, ((i * 53 + 31) % 400) / 400),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.10);
    for (var i = 0; i < _positions.length; i++) {
      final radius = i % 4 == 0 ? 1.3 : 0.8;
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

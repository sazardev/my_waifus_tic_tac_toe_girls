import 'package:flutter/material.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

/// Retrato circular sin aro ni resplandor: la propia foto define el
/// círculo y el énfasis lo da el tinte de la tarjeta contenedora.
///
/// Al hablar hace UN pulso suave (escala 1→1.03→1) por cambio de estado,
/// nunca una animación en bucle: el retrato no consume frames mientras
/// está en pantalla. La imagen se decodifica a su tamaño lógico
/// ([cacheWidth]) para no pagar el coste de assets a plena resolución.
class WaifuPortrait extends StatelessWidget {
  final WaifuModel waifu;
  final double size;
  final bool speaking;

  const WaifuPortrait({
    super.key,
    required this.waifu,
    this.size = 120,
    this.speaking = false,
  });

  @override
  Widget build(BuildContext context) {
    final portrait = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: waifu.primaryColor.withValues(alpha: 0.16),
      ),
      child: ClipOval(
        child: Image.asset(
          waifu.portraitPath,
          fit: BoxFit.cover,
          cacheWidth: (size * MediaQuery.of(context).devicePixelRatio).round(),
          errorBuilder: (_, _, _) => _placeholder(),
        ),
      ),
    );

    // Con movimiento reducido no hay pulso al hablar (escala fija 1.0).
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      // La clave reinicia la animación al cambiar el estado: un pulso
      // único por activación, sin bucles.
      key: ValueKey(speaking),
      tween: Tween<double>(
        begin: speaking && !reduceMotion ? 1.03 : 1.0,
        end: 1.0,
      ),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOut,
      child: portrait,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
    );
  }

  Widget _placeholder() {
    return Container(
      color: waifu.primaryColor.withValues(alpha: 0.16),
      child: Center(
        child: Text(waifu.emoji, style: TextStyle(fontSize: size * 0.42)),
      ),
    );
  }
}

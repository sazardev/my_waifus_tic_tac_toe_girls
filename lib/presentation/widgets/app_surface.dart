import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';

/// Tarjeta plana del sistema: superficie sólida y radio consistente.
/// Sin sombra, gradiente ni borde: la separación es solo por tono.
class CleanCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color color;
  final double radius;
  final VoidCallback? onTap;

  const CleanCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.color = AppColors.surface,
    this.radius = AppColors.radiusLg,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );

    final card = onTap == null
        ? content
        : Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(radius),
              splashColor: Colors.white.withValues(alpha: 0.05),
              highlightColor: Colors.transparent,
              child: content,
            ),
          );

    return margin == null ? card : Padding(padding: margin!, child: card);
  }
}

/// Etiqueta pequeña plana: tinte del color al 14% y texto del color.
/// Sin borde ni sombra.
class PillTag extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final double fontSize;

  const PillTag({
    super.key,
    required this.label,
    this.color = AppColors.primary,
    this.icon,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    // Los colores oscuros de waifu (p. ej. el morado de Rei) se aclaran
    // para que el texto sea legible sobre el fondo oscuro (mismo criterio
    // que el nodo actual del mapa: luminancia < 0.30 → +30% hacia blanco rosado).
    final textColor = color.computeLuminance() < 0.30
        ? Color.lerp(color, AppColors.primaryLight, 0.30)!
        : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: textColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Cabecera estándar de pantalla: botón volver discreto, título centrado
/// en sans semibold y hueco simétrico a la derecha (o acción opcional).
class ScreenHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final Color titleColor;

  const ScreenHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.titleColor = AppColors.textOnDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: onBack == null
                ? const SizedBox.shrink()
                : IconButton(
                    onPressed: onBack,
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                    ),
                    color: AppColors.textOnDark,
                    tooltip: 'Back',
                  ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                color: titleColor,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ),
          SizedBox(
            width: 44,
            height: 44,
            child: trailing ?? const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

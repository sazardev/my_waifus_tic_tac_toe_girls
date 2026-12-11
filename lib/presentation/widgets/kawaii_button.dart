import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';

/// Botón principal del sistema.
///
/// Plano y sobrio: color sólido, radio medio, sin sombra ni brillo
/// animado. Al pulsar se encoge ligeramente (0.97) como feedback táctil.
/// `onTap == null` lo muestra deshabilitado (superficie apagada).
class KawaiiButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final Color? textColor;
  final IconData? icon;
  final double? width;
  final bool outlined;
  final bool small;

  const KawaiiButton({
    super.key,
    required this.label,
    this.onTap,
    this.color,
    this.textColor,
    this.icon,
    this.width,
    this.outlined = false,
    this.small = false,
  });

  @override
  State<KawaiiButton> createState() => _KawaiiButtonState();
}

class _KawaiiButtonState extends State<KawaiiButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null;
    final accent = widget.color ?? AppColors.primary;

    // Sin bordes tampoco en la variante «outlined»: es un botón tonal
    // (superficie elevada con texto del color de acento).
    final Color bg;
    final Color fg;
    if (disabled) {
      bg = AppColors.surfaceRaised;
      fg = AppColors.textLight;
    } else if (widget.outlined) {
      bg = AppColors.surfaceRaised;
      fg = widget.textColor ?? accent;
    } else {
      bg = accent;
      fg = widget.textColor ?? Colors.white;
    }

    final height = widget.small ? 44.0 : 52.0;
    final fontSize = widget.small ? 14.0 : 15.0;
    final radius = BorderRadius.circular(AppColors.radiusMd);

    return Semantics(
      button: true,
      enabled: !disabled,
      label: widget.label,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: disabled ? null : () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: widget.width,
            height: height,
            decoration: BoxDecoration(color: bg, borderRadius: radius),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: radius,
                splashColor: fg.withValues(alpha: 0.12),
                highlightColor: Colors.transparent,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.small ? 18 : 24,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          color: fg,
                          size: widget.small ? 16 : 18,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            color: fg,
                            fontSize: fontSize,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

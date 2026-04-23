import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/app_colors.dart';

class KawaiiButton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final bg = color ?? AppColors.primary;
    final fg = textColor ?? Colors.white;
    final h = small ? 44.0 : 56.0;
    final fontSize = small ? 14.0 : 17.0;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: width,
        height: h,
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : bg,
          borderRadius: BorderRadius.circular(32),
          border: outlined ? Border.all(color: bg, width: 2) : null,
          boxShadow: outlined
              ? null
              : [
                  BoxShadow(
                    color: bg.withAlpha(100),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(32),
            splashColor: fg.withAlpha(40),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: small ? 20 : 28,
                vertical: 0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: outlined ? bg : fg, size: small ? 16 : 20),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: GoogleFonts.nunito(
                      color: outlined ? bg : fg,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      )
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .shimmer(
            delay: const Duration(seconds: 3),
            duration: const Duration(seconds: 1),
            color: Colors.white.withAlpha(30),
          ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';

/// Contador de monedas: píldora plana con borde hairline.
///
/// El número hace un pulso suave solo cuando el saldo cambia (antes la
/// animación se repetía en cada rebuild de la pantalla).
class CoinDisplay extends StatefulWidget {
  final int coins;
  final bool large;

  const CoinDisplay({super.key, required this.coins, this.large = false});

  @override
  State<CoinDisplay> createState() => _CoinDisplayState();
}

class _CoinDisplayState extends State<CoinDisplay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );

  @override
  void didUpdateWidget(CoinDisplay old) {
    super.didUpdateWidget(old);
    if (widget.coins != old.coins) _pulse.forward(from: 0);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coinSize = widget.large ? 22.0 : 18.0;
    final fontSize = widget.large ? 19.0 : 15.0;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.large ? 14 : 11,
        vertical: widget.large ? 7 : 5,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: coinSize,
            height: coinSize,
            decoration: const BoxDecoration(
              color: AppColors.gold,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.monetization_on_rounded,
              size: coinSize * 0.72,
              color: AppColors.bgDark,
            ),
          ),
          const SizedBox(width: 7),
          ScaleTransition(
            scale: TweenSequence([
              TweenSequenceItem(
                tween: Tween(begin: 1.0, end: 1.22),
                weight: 40,
              ),
              TweenSequenceItem(
                tween: Tween(begin: 1.22, end: 1.0),
                weight: 60,
              ),
            ]).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeOut)),
            child: Text(
              '${widget.coins}',
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textOnDark,
                fontSize: fontSize,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

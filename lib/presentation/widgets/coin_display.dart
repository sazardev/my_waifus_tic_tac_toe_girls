import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/app_colors.dart';

class CoinDisplay extends StatelessWidget {
  final int coins;
  final bool large;

  const CoinDisplay({super.key, required this.coins, this.large = false});

  @override
  Widget build(BuildContext context) {
    final size = large ? 22.0 : 16.0;
    final iconSize = large ? 28.0 : 20.0;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 16 : 10,
        vertical: large ? 8 : 5,
      ),
      decoration: BoxDecoration(
        color: const Color(0xCC1A0A15),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.gold.withAlpha(150), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withAlpha(40),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🪙', style: TextStyle(fontSize: iconSize)),
          const SizedBox(width: 6),
          Text(
            '$coins',
            style: GoogleFonts.nunito(
              color: AppColors.gold,
              fontSize: size,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: const Duration(milliseconds: 400))
        .slideX(begin: -0.2, end: 0);
  }
}


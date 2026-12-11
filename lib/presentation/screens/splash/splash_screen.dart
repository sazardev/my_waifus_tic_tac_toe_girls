import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';

/// Pantalla inicial sobria: fondo plano, logotipo en script (único uso
/// de Pacifico junto al menú) y avance automático a los 3,2 s.
/// Tocar en cualquier punto salta directamente al menú.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 3200), _goToMenu);
  }

  void _goToMenu() {
    if (_navigated || !mounted) return;
    _navigated = true;
    context.go('/menu');
  }

  @override
  Widget build(BuildContext context) {
    // Sin clave ARB de «tap to skip»: se reutiliza `continueAction`
    // (localizada) como etiqueta del toque de avance. Ver reporte.
    return Scaffold(
      body: AnimatedBackground(
        child: Semantics(
          button: true,
          label: AppLocalizations.of(context)!.continueAction,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _goToMenu,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 170,
                    height: 170,
                    child: LottieBuilder.asset(
                      'assets/lottie/splash.json',
                      // Con movimiento reducido no se repite.
                      repeat: !MediaQuery.of(context).disableAnimations,
                      errorBuilder: (_, _, _) => const _HeartMark(),
                    ),
                  ).animate().fadeIn(duration: 600.ms),
                  const SizedBox(height: 26),
                  Text(
                        'My Waifu',
                        style: GoogleFonts.pacifico(
                          color: AppColors.primary,
                          fontSize: 44,
                          height: 1.1,
                        ),
                      )
                      .animate()
                      .fadeIn(delay: 250.ms, duration: 550.ms)
                      .slideY(begin: 0.18, end: 0),
                  const SizedBox(height: 8),
                  Text(
                    'P L A Y G R O U N D',
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 3,
                    ),
                  ).animate().fadeIn(delay: 450.ms, duration: 550.ms),
                  const SizedBox(height: 52),
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary.withValues(alpha: 0.75),
                    ),
                  ).animate().fadeIn(delay: 700.ms, duration: 400.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeartMark extends StatelessWidget {
  const _HeartMark();

  @override
  Widget build(BuildContext context) {
    final heart = Center(
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.favorite_rounded,
          color: AppColors.primary,
          size: 36,
        ),
      ),
    );
    // Con movimiento reducido el corazón queda estático (sin pulso).
    if (MediaQuery.of(context).disableAnimations) return heart;
    return heart
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.07, 1.07),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeInOut,
        );
  }
}

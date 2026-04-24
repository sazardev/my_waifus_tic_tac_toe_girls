import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 3200), () {
      if (mounted) context.go('/menu');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background orbs
            Positioned(
              top: -100,
              left: -100,
              child:
                  Container(
                        width: 400,
                        height: 400,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.primary.withAlpha(50),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .scale(
                        begin: const Offset(1, 1),
                        end: const Offset(1.2, 1.2),
                        duration: const Duration(seconds: 3),
                      ),
            ),
            Positioned(
              bottom: -80,
              right: -80,
              child:
                  Container(
                        width: 350,
                        height: 350,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.secondary.withAlpha(50),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .scale(
                        begin: const Offset(1, 1),
                        end: const Offset(1.15, 1.15),
                        duration: const Duration(seconds: 4),
                      ),
            ),
            // Center content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Lottie with fallback
                  SizedBox(
                    width: 180,
                    height: 180,
                    child: LottieBuilder.asset(
                      'assets/lottie/splash.json',
                      repeat: true,
                      errorBuilder: (_, __, ___) => _HeartAnimation(),
                    ),
                  ).animate().fadeIn(
                    duration: const Duration(milliseconds: 600),
                  ),
                  const SizedBox(height: 24),
                  // Title
                  Text(
                        'My Waifu',
                        style: GoogleFonts.pacifico(
                          color: AppColors.primary,
                          fontSize: 42,
                          shadows: [
                            Shadow(
                              color: AppColors.primary.withAlpha(120),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                      )
                      .animate()
                      .fadeIn(
                        delay: const Duration(milliseconds: 300),
                        duration: const Duration(milliseconds: 600),
                      )
                      .slideY(begin: 0.3, end: 0),
                  Text(
                        'Playground',
                        style: GoogleFonts.nunito(
                          color: AppColors.secondary,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                        ),
                      )
                      .animate()
                      .fadeIn(
                        delay: const Duration(milliseconds: 500),
                        duration: const Duration(milliseconds: 600),
                      )
                      .slideY(begin: 0.3, end: 0),
                  const SizedBox(height: 48),
                  // Hearts row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      5,
                      (i) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child:
                            Text(
                                  '♡',
                                  style: TextStyle(
                                    color: AppColors.primary.withAlpha(
                                      150 + i * 20,
                                    ),
                                    fontSize: 18 + i.toDouble() * 2,
                                  ),
                                )
                                .animate(
                                  onPlay: (c) => c.repeat(reverse: true),
                                  delay: Duration(milliseconds: i * 150),
                                )
                                .moveY(
                                  begin: 0,
                                  end: -6,
                                  duration: const Duration(milliseconds: 700),
                                  curve: Curves.easeInOut,
                                ),
                      ),
                    ),
                  ).animate().fadeIn(
                    delay: const Duration(milliseconds: 700),
                    duration: const Duration(milliseconds: 600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeartAnimation extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Text('💕', style: const TextStyle(fontSize: 80))
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .scale(
              begin: const Offset(1, 1),
              end: const Offset(1.2, 1.2),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOut,
            )
            .shimmer(
              color: AppColors.primary,
              duration: const Duration(seconds: 2),
            ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/app_colors.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/services/sound_service.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/game_provider.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/progress_provider.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/animated_background.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/coin_display.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/kawaii_button.dart';

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(progressProvider);
    final coins = progressAsync.value?.coins ?? 0;
    final gameNotifier = ref.read(gameProvider.notifier);

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CoinDisplay(coins: coins),
                    IconButton(
                      onPressed: () => context.go('/progress'),
                      icon: const Icon(
                        Icons.bar_chart_rounded,
                        color: AppColors.textOnDark,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Logo section
              Column(
                children: [
                  // Floating hearts
                  _FloatingHearts(),
                  const SizedBox(height: 8),
                  Text(
                        'My Waifus',
                        style: GoogleFonts.pacifico(
                          color: AppColors.primary,
                          fontSize: 46,
                          shadows: [
                            Shadow(
                              color: AppColors.primary.withAlpha(120),
                              blurRadius: 24,
                            ),
                          ],
                        ),
                      )
                      .animate()
                      .fadeIn(duration: const Duration(milliseconds: 600))
                      .slideY(begin: -0.2, end: 0),
                  Text(
                    'Tic Tac Toe Girls',
                    style: GoogleFonts.nunito(
                      color: AppColors.secondary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 3,
                    ),
                  ).animate().fadeIn(
                    delay: const Duration(milliseconds: 200),
                    duration: const Duration(milliseconds: 500),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Menu buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    _menuButton(
                      label: '💖  Play',
                      onTap: () => context.go('/game/select'),
                      delay: 0,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 14),
                    _menuButton(
                      label: '▶  Continue',
                      onTap: gameNotifier.hasCurrentGame()
                          ? () {
                              gameNotifier.resumeFromSaved();
                              context.go('/game/play');
                            }
                          : null,
                      delay: 100,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(height: 14),
                    _menuButton(
                      label: '💖  Play',
                      onTap: () {
                        ref.read(soundProvider).play(SoundEffect.navigate);
                        context.go('/game/select');
                      },
                      delay: 0,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 14),
                    _menuButton(
                      label: '▶  Continue',
                      onTap: gameNotifier.hasCurrentGame()
                          ? () {
                              ref
                                  .read(soundProvider)
                                  .play(SoundEffect.navigate);
                              gameNotifier.resumeFromSaved();
                              context.go('/game/play');
                            }
                          : null,
                      delay: 100,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(height: 14),
                    _menuButton(
                      label: '🛞  Store',
                      onTap: () {
                        ref.read(soundProvider).play(SoundEffect.navigate);
                        context.go('/store');
                      },
                      delay: 200,
                      color: const Color(0xFFFF8C61),
                    ),
                    const SizedBox(height: 14),
                    _menuButton(
                      label: '📈  Progress',
                      onTap: () {
                        ref.read(soundProvider).play(SoundEffect.navigate);
                        context.go('/progress');
                      },
                      delay: 300,
                      color: const Color(0xFF66C7A5),
                    ),
                    const SizedBox(height: 14),
                    _menuButton(
                      label: '📖  History',
                      onTap: () {
                        ref.read(soundProvider).play(SoundEffect.navigate);
                        context.go('/history');
                      },
                      delay: 400,
                      color: const Color(0xFF9B72CF),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Version
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  '♡ v0.1.0 ♡',
                  style: GoogleFonts.nunito(
                    color: AppColors.textLight,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuButton({
    required String label,
    required VoidCallback? onTap,
    required int delay,
    required Color color,
  }) {
    return SizedBox(
          width: double.infinity,
          child: KawaiiButton(
            label: label,
            onTap: onTap,
            color: onTap == null ? const Color(0xFF555555) : color,
            width: double.infinity,
          ),
        )
        .animate()
        .fadeIn(
          delay: Duration(milliseconds: delay),
          duration: const Duration(milliseconds: 400),
        )
        .slideX(begin: -0.15, end: 0);
  }
}

class _FloatingHearts extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: List.generate(
          7,
          (i) => Positioned(
            left: 20.0 + i * 44.0,
            child:
                Text(
                      ['♡', '♥', '💕', '♡', '♥', '💖', '♡'][i],
                      style: TextStyle(
                        color: AppColors.primary.withAlpha(100 + i * 20),
                        fontSize: 14 + (i % 3) * 4.0,
                      ),
                    )
                    .animate(
                      onPlay: (c) => c.repeat(reverse: true),
                      delay: Duration(milliseconds: i * 200),
                    )
                    .moveY(
                      begin: 0,
                      end: -8,
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeInOut,
                    )
                    .fadeIn(),
          ),
        ),
      ),
    );
  }
}

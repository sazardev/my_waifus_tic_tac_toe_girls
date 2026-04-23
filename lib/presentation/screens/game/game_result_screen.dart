import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/app_colors.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_config.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_state.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/progress_provider.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/storage_provider.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/animated_background.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/coin_display.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/kawaii_button.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/waifu_portrait.dart';

class GameResultScreen extends ConsumerStatefulWidget {
  final GameState result;

  const GameResultScreen({super.key, required this.result});

  @override
  ConsumerState<GameResultScreen> createState() => _GameResultScreenState();
}

class _GameResultScreenState extends ConsumerState<GameResultScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final levelId = ref.read(currentStoryLevelProvider);
      if (levelId != null && widget.result.phase == GamePhase.playerWon) {
        ref.read(progressProvider.notifier).completeLevel(levelId);
      }
      ref.read(currentStoryLevelProvider.notifier).set(null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final playerWon = result.phase == GamePhase.playerWon;
    final isDraw = result.phase == GamePhase.draw;
    final coinsEarned = playerWon
        ? 10
        : isDraw
        ? 5
        : 2;

    final resultLabel = playerWon
        ? 'You Won! 🎉'
        : isDraw
        ? 'Draw! 🤝'
        : 'You Lost! 💔';

    final lottieFile = playerWon
        ? 'assets/lottie/win.json'
        : 'assets/lottie/lose.json';

    final resultColor = playerWon
        ? const Color(0xFFFFD700)
        : isDraw
        ? AppColors.secondary
        : result.primaryWaifu.primaryColor;

    return Scaffold(
      body: AnimatedBackground(
        waifu: result.primaryWaifu,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),

              // ── Lottie / fallback ───────────────────────────────────────────
              SizedBox(
                    width: 160,
                    height: 160,
                    child: LottieBuilder.asset(
                      lottieFile,
                      repeat: playerWon,
                      errorBuilder: (_, __, ___) => _ResultAnimation(
                        playerWon: playerWon,
                        isDraw: isDraw,
                        color: resultColor,
                      ),
                    ),
                  )
                  .animate()
                  .scale(
                    begin: const Offset(0.5, 0.5),
                    end: const Offset(1, 1),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.elasticOut,
                  )
                  .fadeIn(duration: const Duration(milliseconds: 300)),

              // ── Result label ───────────────────────────────────────────────
              Text(
                    resultLabel,
                    style: GoogleFonts.pacifico(
                      color: resultColor,
                      fontSize: 38,
                      shadows: [
                        Shadow(
                          color: resultColor.withAlpha(100),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                  )
                  .animate()
                  .fadeIn(
                    delay: const Duration(milliseconds: 300),
                    duration: const Duration(milliseconds: 400),
                  )
                  .slideY(begin: 0.2, end: 0),

              const SizedBox(height: 20),

              // ── Waifu reaction ──────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  WaifuPortrait(
                    waifu: result.primaryWaifu,
                    size: 80,
                    glowing: true,
                    speaking: true,
                  ),
                  const SizedBox(width: 16),
                  Flexible(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 220),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(10),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: result.primaryWaifu.primaryColor.withAlpha(80),
                        ),
                      ),
                      child: Text(
                        result.currentDialogue.isNotEmpty
                            ? result.currentDialogue
                            : (playerWon
                                  ? '${result.primaryWaifu.emoji} You are amazing!'
                                  : '${result.primaryWaifu.emoji} Better luck next time!'),
                        style: GoogleFonts.nunito(
                          color: AppColors.textOnDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(
                delay: const Duration(milliseconds: 500),
                duration: const Duration(milliseconds: 400),
              ),

              const SizedBox(height: 24),

              // ── Coins earned ────────────────────────────────────────────────
              Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '+$coinsEarned ',
                        style: GoogleFonts.nunito(
                          color: AppColors.gold,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      CoinDisplay(coins: coinsEarned, large: true),
                    ],
                  )
                  .animate()
                  .fadeIn(
                    delay: const Duration(milliseconds: 700),
                    duration: const Duration(milliseconds: 400),
                  )
                  .slideY(begin: 0.3, end: 0),

              const SizedBox(height: 16),

              // ── Score summary ───────────────────────────────────────────────
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withAlpha(20)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ScoreStat(
                      label: 'You',
                      value: '${result.playerScore}',
                      color: const Color(0xFFFF8FAB),
                    ),
                    _ScoreStat(
                      label: 'Draws',
                      value: '${result.drawScore}',
                      color: AppColors.secondary,
                    ),
                    _ScoreStat(
                      label: result.primaryWaifu.name,
                      value: '${result.aiScore}',
                      color: result.primaryWaifu.primaryColor,
                    ),
                  ],
                ),
              ).animate().fadeIn(
                delay: const Duration(milliseconds: 800),
                duration: const Duration(milliseconds: 400),
              ),

              const Spacer(),

              // ── Action buttons ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 20,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: KawaiiButton(
                        label: 'Menu',
                        onTap: () => context.go('/menu'),
                        outlined: true,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: KawaiiButton(
                        label: 'Play Again ♡',
                        onTap: () => context.go(
                          '/game/config',
                          extra: GameSetupConfig(
                            waifuId: result.primaryWaifu.id,
                            secondWaifuId: result.secondaryWaifu?.id,
                          ),
                        ),
                        color: result.primaryWaifu.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ScoreStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.nunito(
            color: color,
            fontSize: 28,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.nunito(color: AppColors.textLight, fontSize: 12),
        ),
      ],
    );
  }
}

class _ResultAnimation extends StatelessWidget {
  final bool playerWon;
  final bool isDraw;
  final Color color;

  const _ResultAnimation({
    required this.playerWon,
    required this.isDraw,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final emoji = playerWon
        ? '🏆'
        : isDraw
        ? '🤝'
        : '💔';
    return Center(
      child: Text(emoji, style: const TextStyle(fontSize: 80))
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scale(
            begin: const Offset(1, 1),
            end: const Offset(1.15, 1.15),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeInOut,
          )
          .shimmer(color: color, duration: const Duration(seconds: 2)),
    );
  }
}

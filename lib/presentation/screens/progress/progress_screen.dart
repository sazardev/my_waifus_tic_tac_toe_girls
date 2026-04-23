import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/app_colors.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/waifus.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/progress_state.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/progress_provider.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/animated_background.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/coin_display.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/waifu_portrait.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(progressProvider);

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.go('/menu'),
                      icon: const Icon(Icons.arrow_back_ios_rounded,
                          color: AppColors.textOnDark),
                    ),
                    Expanded(
                      child: Text(
                        '📈  Progreso',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.pacifico(
                          color: AppColors.primary,
                          fontSize: 24,
                        ),
                      ),
                    ),
                    progressAsync.when(
                      loading: () =>
                          const CoinDisplay(coins: 0),
                      error: (_, __) => const SizedBox(width: 48),
                      data: (p) => CoinDisplay(coins: p.coins),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: progressAsync.when(
                  loading: () => const Center(
                    child:
                        CircularProgressIndicator(color: AppColors.primary),
                  ),
                  error: (e, _) => Center(
                    child: Text('Error: $e',
                        style: const TextStyle(color: Colors.white70)),
                  ),
                  data: (progress) => ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: allWaifus.length,
                    itemBuilder: (context, i) {
                      final waifu = allWaifus[i];
                      final waifuProgress =
                          progress.waifuProgress[waifu.id] ??
                              WaifuProgress(waifuId: waifu.id);
                      return _WaifuProgressCard(
                        waifu: waifu,
                        progress: waifuProgress,
                      )
                          .animate()
                          .fadeIn(
                            delay: Duration(milliseconds: i * 80),
                            duration: const Duration(milliseconds: 400),
                          )
                          .slideX(begin: 0.1, end: 0);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WaifuProgressCard extends StatelessWidget {
  final WaifuModel waifu;
  final WaifuProgress progress;

  const _WaifuProgressCard(
      {required this.waifu, required this.progress});

  @override
  Widget build(BuildContext context) {
    final level = progress.level;
    final winsForNextLevel = 5 - (progress.wins % 5);
    final progressFraction = (progress.wins % 5) / 5.0;
    final total = progress.wins + progress.losses + progress.draws;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: waifu.primaryColor.withAlpha(12),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: waifu.primaryColor.withAlpha(60), width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              WaifuPortrait(
                  waifu: waifu, size: 70, glowing: progress.wins > 0),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          waifu.name,
                          style: GoogleFonts.pacifico(
                            color: waifu.primaryColor,
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(
                            color: waifu.primaryColor.withAlpha(40),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Lv. $level',
                            style: GoogleFonts.nunito(
                              color: waifu.primaryColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      total == 0
                          ? 'Sin partidas todavía'
                          : '$total partidas jugadas',
                      style: GoogleFonts.nunito(
                        color: AppColors.textLight,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatPill(
                  label: 'Victorias',
                  value: '${progress.wins}',
                  color: waifu.primaryColor),
              _StatPill(
                  label: 'Derrotas',
                  value: '${progress.losses}',
                  color: Colors.redAccent),
              _StatPill(
                  label: 'Empates',
                  value: '${progress.draws}',
                  color: AppColors.secondary),
            ],
          ),

          const SizedBox(height: 14),

          // Progress bar to next level
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Próximo nivel',
                    style: GoogleFonts.nunito(
                      color: AppColors.textLight,
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    '$winsForNextLevel victorias restantes',
                    style: GoogleFonts.nunito(
                      color: AppColors.textLight,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progressFraction,
                  minHeight: 8,
                  backgroundColor: Colors.white.withAlpha(20),
                  valueColor:
                      AlwaysStoppedAnimation<Color>(waifu.primaryColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatPill(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.nunito(
            color: color,
            fontSize: 26,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.nunito(
            color: AppColors.textLight,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

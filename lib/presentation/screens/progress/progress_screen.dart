import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/domain/entities/progress_state.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/presentation/widgets/coin_display.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final progressAsync = ref.watch(progressProvider);

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      onPressed: () => context.go('/menu'),
                      icon: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: AppColors.textOnDark,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        l10n.progress,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOnDark,
                          fontSize: 19,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    progressAsync.when(
                      loading: () => const CoinDisplay(coins: 0),
                      error: (_, _) => const SizedBox(width: 48),
                      data: (p) => CoinDisplay(coins: p.coins),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: progressAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                  error: (e, _) => Center(
                    child: Text(
                      l10n.errorWith(e.toString()),
                      style: const TextStyle(color: Colors.white70),
                    ),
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
                        l10n: l10n,
                      );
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
  final AppLocalizations l10n;

  const _WaifuProgressCard({
    required this.waifu,
    required this.progress,
    required this.l10n,
  });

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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
      ),
      child: Column(
        children: [
          Row(
            children: [
              WaifuPortrait(waifu: waifu, size: 70),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            waifu.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              color: waifu.primaryColor,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: waifu.primaryColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            l10n.levelShort(level),
                            style: GoogleFonts.plusJakartaSans(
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
                      total == 0 ? l10n.noGamesYet : l10n.gamesPlayed(total),
                      style: GoogleFonts.plusJakartaSans(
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
                label: l10n.winsLabel,
                value: '${progress.wins}',
                color: waifu.primaryColor,
              ),
              _StatPill(
                label: l10n.lossesLabel,
                value: '${progress.losses}',
                color: AppColors.danger,
              ),
              _StatPill(
                label: l10n.drawsLabel,
                value: '${progress.draws}',
                color: AppColors.secondary,
              ),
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
                  Flexible(
                    child: Text(
                      l10n.nextLevel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textLight,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      l10n.winsRemaining(winsForNextLevel),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textLight,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progressFraction,
                  minHeight: 6,
                  backgroundColor: AppColors.hairline,
                  valueColor: AlwaysStoppedAnimation<Color>(waifu.primaryColor),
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

  const _StatPill({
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
          style: GoogleFonts.plusJakartaSans(
            color: color,
            fontSize: 26,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            color: AppColors.textLight,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

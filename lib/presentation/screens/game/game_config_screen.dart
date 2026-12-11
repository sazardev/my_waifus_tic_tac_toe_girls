import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/presentation/widgets/app_surface.dart';
import 'package:my_waifu_playground/presentation/widgets/kawaii_button.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

class GameConfigScreen extends StatefulWidget {
  final GameSetupConfig setup;

  const GameConfigScreen({super.key, required this.setup});

  @override
  State<GameConfigScreen> createState() => _GameConfigScreenState();
}

class _GameConfigScreenState extends State<GameConfigScreen> {
  int _gridSize = 3;
  Difficulty _difficulty = Difficulty.normal;
  bool _timerMode = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final primaryWaifu = getWaifuById(widget.setup.waifuId);
    final secondWaifu = widget.setup.secondWaifuId != null
        ? getWaifuById(widget.setup.secondWaifuId!)
        : null;
    final mode = widget.setup.secondWaifuId != null
        ? GameMode.duo
        : GameMode.solo;

    return Scaffold(
      body: AnimatedBackground(
        waifu: primaryWaifu,
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              ScreenHeader(
                title: l10n.gameSetup,
                onBack: () => context.go('/game/select'),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Waifu preview
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(child: _WaifuChip(waifu: primaryWaifu)),
                          if (secondWaifu != null) ...[
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Text(
                                  l10n.vsLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textLight,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ),
                            Flexible(child: _WaifuChip(waifu: secondWaifu)),
                          ],
                          Flexible(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Text(
                                secondWaifu != null
                                    ? l10n.configTwoVsOne
                                    : l10n.configVsYou,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  color: AppColors.textLight,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          WaifuPortrait(waifu: getWaifuById(0), size: 56),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Grid size — fixed 3×3
                      _SectionCard(
                        title: l10n.boardSize,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              AppColors.radiusMd,
                            ),
                            color: primaryWaifu.primaryColor.withValues(
                              alpha: 0.10,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '3×3',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.boardClassic,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white.withAlpha(180),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(
                        delay: const Duration(milliseconds: 100),
                        duration: const Duration(milliseconds: 400),
                      ),

                      const SizedBox(height: 20),

                      // Difficulty
                      _SectionCard(
                        title: l10n.difficulty,
                        child: Column(
                          children: Difficulty.values.map((d) {
                            final selected = _difficulty == d;
                            return Semantics(
                              button: true,
                              selected: selected,
                              child: GestureDetector(
                                onTap: () => setState(() => _difficulty = d),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      AppColors.radiusMd,
                                    ),
                                    color: selected
                                        ? primaryWaifu.primaryColor.withValues(
                                            alpha: 0.10,
                                          )
                                        : AppColors.surfaceRaised.withValues(
                                            alpha: 0.45,
                                          ),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        _difficultyEmoji(d),
                                        style: const TextStyle(fontSize: 20),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _difficultyName(l10n, d),
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                    color: Colors.white,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                            Text(
                                              _difficultyDesc(l10n, d),
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                    color: AppColors.textLight,
                                                    fontSize: 12,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (selected)
                                        Icon(
                                          Icons.check_circle_rounded,
                                          color: primaryWaifu.primaryColor,
                                          size: 20,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ).animate().fadeIn(
                        delay: const Duration(milliseconds: 200),
                        duration: const Duration(milliseconds: 400),
                      ),

                      const SizedBox(height: 20),

                      // Timer Mode toggle
                      _SectionCard(
                        title: l10n.turnTimer,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.secondsPerTurn,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: AppColors.textOnDark,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    l10n.autoMoveHint,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: AppColors.textLight,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: _timerMode,
                              onChanged: (v) => setState(() => _timerMode = v),
                              activeThumbColor: primaryWaifu.primaryColor,
                              activeTrackColor: primaryWaifu.primaryColor
                                  .withAlpha(120),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(
                        delay: const Duration(milliseconds: 300),
                        duration: const Duration(milliseconds: 400),
                      ),
                    ],
                  ),
                ),
              ),

              // Start button
              Padding(
                padding: const EdgeInsets.all(20),
                child: KawaiiButton(
                  label: l10n.configPlay,
                  onTap: () => context.go(
                    '/game/play',
                    extra: GameConfig(
                      waifuId: widget.setup.waifuId,
                      secondWaifuId: widget.setup.secondWaifuId,
                      gridSize: _gridSize,
                      difficulty: _difficulty,
                      mode: mode,
                      timerMode: _timerMode,
                    ),
                  ),
                  color: primaryWaifu.primaryColor,
                  width: double.infinity,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _difficultyEmoji(Difficulty d) {
    switch (d) {
      case Difficulty.easy:
        return '🌸';
      case Difficulty.normal:
        return '⚡';
      case Difficulty.hard:
        return '🔥';
    }
  }

  String _difficultyName(AppLocalizations l10n, Difficulty d) {
    switch (d) {
      case Difficulty.easy:
        return l10n.configDifficultyEasyName;
      case Difficulty.normal:
        return l10n.configDifficultyNormalName;
      case Difficulty.hard:
        return l10n.configDifficultyHardName;
    }
  }

  String _difficultyDesc(AppLocalizations l10n, Difficulty d) {
    switch (d) {
      case Difficulty.easy:
        return l10n.configDifficultyEasyDesc;
      case Difficulty.normal:
        return l10n.configDifficultyNormalDesc;
      case Difficulty.hard:
        return l10n.configDifficultyHardDesc;
    }
  }
}

class _WaifuChip extends StatelessWidget {
  final dynamic waifu;
  const _WaifuChip({required this.waifu});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        WaifuPortrait(waifu: waifu, size: 56),
        const SizedBox(height: 4),
        Text(
          waifu.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            color: waifu.primaryColor as Color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textOnDark,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

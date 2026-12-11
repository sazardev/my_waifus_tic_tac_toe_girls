import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/presentation/widgets/app_surface.dart';
import 'package:my_waifu_playground/presentation/widgets/kawaii_button.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

class WaifuSelectScreen extends ConsumerStatefulWidget {
  const WaifuSelectScreen({super.key});

  @override
  ConsumerState<WaifuSelectScreen> createState() => _WaifuSelectScreenState();
}

class _WaifuSelectScreenState extends ConsumerState<WaifuSelectScreen> {
  int _selectedPrimary = 0;
  int? _selectedSecondary;
  bool _duoMode = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final progressAsync = ref.watch(progressProvider);
    final progress = progressAsync.value;

    return Scaffold(
      body: AnimatedBackground(
        waifu: getWaifuById(_selectedPrimary),
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              ScreenHeader(
                title: _duoMode ? l10n.chooseRivals : l10n.chooseWaifu,
                onBack: () => context.go('/menu'),
                trailing: Semantics(
                  button: true,
                  selected: _duoMode,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _duoMode = !_duoMode;
                        if (!_duoMode) _selectedSecondary = null;
                      });
                    },
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _duoMode
                            ? AppColors.primary
                            : AppColors.surfaceRaised,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.duo,
                        style: GoogleFonts.plusJakartaSans(
                          color: _duoMode
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Waifu grid
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.82,
                        ),
                    itemCount: allWaifus.length,
                    itemBuilder: (context, i) {
                      final waifu = allWaifus[i];
                      final wins = progress?.waifuProgress[waifu.id]?.wins ?? 0;
                      final level =
                          progress?.waifuProgress[waifu.id]?.level ?? 1;
                      final isPrimary = _selectedPrimary == waifu.id;
                      final isSecondary = _selectedSecondary == waifu.id;

                      return _WaifuCard(
                        waifu: waifu,
                        wins: wins,
                        level: level,
                        isPrimary: isPrimary,
                        isSecondary: isSecondary,
                        duoMode: _duoMode,
                        onTap: () {
                          setState(() {
                            if (_duoMode) {
                              if (isPrimary) return;
                              _selectedSecondary = isSecondary
                                  ? null
                                  : waifu.id;
                            } else {
                              _selectedPrimary = waifu.id;
                            }
                          });
                        },
                        onTapPrimary: _duoMode
                            ? null
                            : () => setState(() => _selectedPrimary = waifu.id),
                      );
                    },
                  ),
                ),
              ),

              // Confirm button
              Padding(
                padding: const EdgeInsets.all(20),
                child: KawaiiButton(
                  label: _duoMode
                      ? (_selectedSecondary != null
                            ? l10n.selectNextDuoVs1
                            : l10n.selectNextPickRival)
                      : l10n.selectNext,
                  onTap: _canProceed()
                      ? () => context.go(
                          '/game/config',
                          extra: GameSetupConfig(
                            waifuId: _selectedPrimary,
                            secondWaifuId: _duoMode ? _selectedSecondary : null,
                          ),
                        )
                      : null,
                  color: AppColors.primary,
                  width: double.infinity,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _canProceed() {
    if (_duoMode) return _selectedSecondary != null;
    return true;
  }
}

class _WaifuCard extends StatelessWidget {
  final WaifuModel waifu;
  final int wins;
  final int level;
  final bool isPrimary;
  final bool isSecondary;
  final bool duoMode;
  final VoidCallback onTap;
  final VoidCallback? onTapPrimary;

  const _WaifuCard({
    required this.waifu,
    required this.wins,
    required this.level,
    required this.isPrimary,
    required this.isSecondary,
    required this.duoMode,
    required this.onTap,
    this.onTapPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = isPrimary || isSecondary;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppColors.radiusLg),
            color: selected
                ? waifu.primaryColor.withValues(alpha: 0.17)
                : AppColors.surface,
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  children: [
                    WaifuPortrait(waifu: waifu, size: 80),
                    if (isPrimary && duoMode)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: waifu.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '1',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (isSecondary)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: waifu.accentColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '2',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                // Espaciados reducidos 2px: a 1.3× la columna desbordaba
                // por ~6px dentro de la celda fija del grid.
                const SizedBox(height: 6),
                Text(
                  waifu.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    color: selected ? waifu.primaryColor : AppColors.textOnDark,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.selectLevelWins(level, wins),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _personalityLabel(l10n, waifu.personality),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    color: waifu.primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    // Sin animación de entrada por ítem: en grids con scroll se
    // reproducía al reciclar cada tarjeta y daba tirones.
  }

  String _personalityLabel(AppLocalizations l10n, WaifuPersonality p) {
    switch (p) {
      case WaifuPersonality.shy:
        return l10n.selectPersonalityShy;
      case WaifuPersonality.tsundere:
        return l10n.selectPersonalityTsundere;
      case WaifuPersonality.flirty:
        return l10n.selectPersonalityFlirty;
      case WaifuPersonality.cheerful:
        return l10n.selectPersonalityCheerful;
      case WaifuPersonality.mysterious:
        return l10n.selectPersonalityMysterious;
    }
  }
}

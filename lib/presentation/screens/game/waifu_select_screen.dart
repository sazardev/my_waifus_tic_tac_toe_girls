import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/app_colors.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/waifus.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_config.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/progress_provider.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/animated_background.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/kawaii_button.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/waifu_portrait.dart';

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
    final progressAsync = ref.watch(progressProvider);
    final progress = progressAsync.value;

    return Scaffold(
      body: AnimatedBackground(
        waifu: getWaifuById(_selectedPrimary),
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
                      onPressed: () => context.go('/menu'),
                      icon: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: AppColors.textOnDark,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        _duoMode
                            ? 'Choose your rivals ♡'
                            : 'Choose your waifu ♡',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.pacifico(
                          color: AppColors.primary,
                          fontSize: 22,
                        ),
                      ),
                    ),
                    // Duo mode toggle
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _duoMode = !_duoMode;
                          if (!_duoMode) _selectedSecondary = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _duoMode
                              ? AppColors.primary
                              : Colors.white.withAlpha(20),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.primary.withAlpha(150),
                          ),
                        ),
                        child: Text(
                          'Duo',
                          style: GoogleFonts.nunito(
                            color: _duoMode
                                ? Colors.white
                                : AppColors.textOnDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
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
                      ? 'Next ♡  (${_selectedSecondary != null ? "2 vs 1" : "pick rival"})'
                      : 'Next ♡',
                  onTap: _canProceed()
                      ? () => context.go(
                          '/game/config',
                          extra: GameSetupConfig(
                            waifuId: _selectedPrimary,
                            secondWaifuId: _duoMode ? _selectedSecondary : null,
                          ),
                        )
                      : null,
                  color: _canProceed() ? AppColors.primary : AppColors.locked,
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
    final selected = isPrimary || isSecondary;
    return GestureDetector(
      onTap: onTap,
      child:
          AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: selected
                      ? waifu.primaryColor.withAlpha(30)
                      : Colors.white.withAlpha(8),
                  border: Border.all(
                    color: selected
                        ? waifu.primaryColor
                        : Colors.white.withAlpha(30),
                    width: selected ? 2.5 : 1,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: waifu.primaryColor.withAlpha(80),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        children: [
                          WaifuPortrait(
                            waifu: waifu,
                            size: 80,
                            glowing: selected,
                          ),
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
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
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
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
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
                      const SizedBox(height: 8),
                      Text(
                        waifu.name,
                        style: GoogleFonts.pacifico(
                          color: selected
                              ? waifu.primaryColor
                              : AppColors.textOnDark,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Lv.$level  •  $wins wins',
                        style: GoogleFonts.nunito(
                          color: AppColors.textLight,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _personalityLabel(waifu.personality),
                        style: GoogleFonts.nunito(
                          color: waifu.primaryColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .animate()
              .fadeIn(duration: const Duration(milliseconds: 400))
              .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1)),
    );
  }

  String _personalityLabel(WaifuPersonality p) {
    switch (p) {
      case WaifuPersonality.shy:
        return '🌸 Shy and sweet';
      case WaifuPersonality.tsundere:
        return '❄️ Tsundere';
      case WaifuPersonality.flirty:
        return '🌺 Flirty';
      case WaifuPersonality.cheerful:
        return '🌿 Cheerful';
      case WaifuPersonality.mysterious:
        return '🌙 Mysterious';
    }
  }
}

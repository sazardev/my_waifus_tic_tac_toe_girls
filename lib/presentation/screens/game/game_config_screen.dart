import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/app_colors.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/waifus.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_config.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_state.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/animated_background.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/kawaii_button.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/waifu_portrait.dart';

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
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.go('/game/select'),
                      icon: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: AppColors.textOnDark,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Game Setup',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.pacifico(
                          color: AppColors.primary,
                          fontSize: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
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
                          _WaifuChip(waifu: primaryWaifu),
                          if (secondWaifu != null) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                'VS',
                                style: GoogleFonts.pacifico(
                                  color: AppColors.textLight,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            _WaifuChip(waifu: secondWaifu),
                          ],
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              secondWaifu != null ? '2 vs 1 ♡' : 'vs you ♡',
                              style: GoogleFonts.nunito(
                                color: AppColors.textLight,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          WaifuPortrait(waifu: getWaifuById(0), size: 56),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Grid size
                      _SectionCard(
                        title: '📏 Board Size',
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [3, 4, 5, 6].map((size) {
                            final selected = _gridSize == size;
                            return GestureDetector(
                              onTap: () => setState(() => _gridSize = size),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: selected
                                      ? primaryWaifu.primaryColor
                                      : Colors.white.withAlpha(10),
                                  border: Border.all(
                                    color: selected
                                        ? primaryWaifu.primaryColor
                                        : Colors.white.withAlpha(40),
                                    width: 2,
                                  ),
                                  boxShadow: selected
                                      ? [
                                          BoxShadow(
                                            color: primaryWaifu.primaryColor
                                                .withAlpha(80),
                                            blurRadius: 12,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '$size×$size',
                                        style: GoogleFonts.nunito(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        '${GameState.winLengthForGrid(size)}-row',
                                        style: GoogleFonts.nunito(
                                          color: Colors.white.withAlpha(180),
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ).animate().fadeIn(
                        delay: const Duration(milliseconds: 100),
                        duration: const Duration(milliseconds: 400),
                      ),

                      const SizedBox(height: 20),

                      // Difficulty
                      _SectionCard(
                        title: '⚡ Difficulty',
                        child: Column(
                          children: Difficulty.values.map((d) {
                            final selected = _difficulty == d;
                            return GestureDetector(
                              onTap: () => setState(() => _difficulty = d),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  color: selected
                                      ? primaryWaifu.primaryColor.withAlpha(30)
                                      : Colors.white.withAlpha(6),
                                  border: Border.all(
                                    color: selected
                                        ? primaryWaifu.primaryColor
                                        : Colors.white.withAlpha(30),
                                    width: selected ? 2 : 1,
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
                                            _difficultyName(d),
                                            style: GoogleFonts.nunito(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          Text(
                                            _difficultyDesc(d),
                                            style: GoogleFonts.nunito(
                                              color: AppColors.textLight,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (selected)
                                      Icon(
                                        Icons.favorite,
                                        color: primaryWaifu.primaryColor,
                                        size: 20,
                                      ),
                                  ],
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
                        title: '⏱️ Turn Timer',
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '20 seconds per turn',
                                  style: GoogleFonts.nunito(
                                    color: AppColors.textOnDark,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Auto-moves when time runs out',
                                  style: GoogleFonts.nunito(
                                    color: AppColors.textLight,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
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
                  label: 'Play!  ♡',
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

  String _difficultyName(Difficulty d) {
    switch (d) {
      case Difficulty.easy:
        return 'Kawaii Easy';
      case Difficulty.normal:
        return 'Normal';
      case Difficulty.hard:
        return 'Tsundere Hard';
    }
  }

  String _difficultyDesc(Difficulty d) {
    switch (d) {
      case Difficulty.easy:
        return 'Relaxed and fun';
      case Difficulty.normal:
        return 'A balanced challenge';
      case Difficulty.hard:
        return 'No mercy — dare you?';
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
          style: GoogleFonts.nunito(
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
        color: Colors.white.withAlpha(6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlpha(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.nunito(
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

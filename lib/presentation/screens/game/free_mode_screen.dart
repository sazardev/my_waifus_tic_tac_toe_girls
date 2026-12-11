import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/core/services/sound_service.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/minigame_config.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/presentation/widgets/app_surface.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

/// Free Mode — pick a waifu then pick any mini-game to play for fun.
/// No story progression is recorded (levelId = 0).
class FreeModeScreen extends ConsumerStatefulWidget {
  const FreeModeScreen({super.key});

  @override
  ConsumerState<FreeModeScreen> createState() => _FreeModeScreenState();
}

class _FreeModeScreenState extends ConsumerState<FreeModeScreen> {
  int _waifuIdx = 0;

  WaifuModel get _waifu => getWaifuById(_waifuIdx);

  static const _games = [
    (type: MiniGameType.memoryMatch, emoji: '🃏'),
    (type: MiniGameType.simonSays, emoji: '🎵'),
    (type: MiniGameType.heartCatch, emoji: '♥'),
    (type: MiniGameType.tapRush, emoji: '⚡'),
    (type: MiniGameType.patternMirror, emoji: '🔮'),
    (type: MiniGameType.wordScramble, emoji: '🔤'),
    (type: MiniGameType.balloonPop, emoji: '🎈'),
    (type: MiniGameType.colorChain, emoji: '🎨'),
    (type: MiniGameType.mathSprint, emoji: '🔢'),
    (type: MiniGameType.emojiSequence, emoji: '😺'),
  ];

  String _gameLabel(AppLocalizations l10n, MiniGameType type) => switch (type) {
    MiniGameType.memoryMatch => l10n.freeMemoryMatch,
    MiniGameType.simonSays => l10n.freeSimonSays,
    MiniGameType.heartCatch => l10n.freeHeartCatch,
    MiniGameType.tapRush => l10n.freeTapRush,
    MiniGameType.patternMirror => l10n.freePatternMirror,
    MiniGameType.wordScramble => l10n.freeWordScramble,
    MiniGameType.balloonPop => l10n.freeBalloonPop,
    MiniGameType.colorChain => l10n.freeColorChain,
    MiniGameType.mathSprint => l10n.freeMathSprint,
    MiniGameType.emojiSequence => l10n.freeEmojiSequence,
    _ => type.name,
  };

  void _launch(MiniGameType type) {
    ref.read(soundProvider).play(SoundEffect.navigate);
    final config = MiniGameConfig(
      type: type,
      waifu: _waifu,
      levelId: 0,
      difficulty: Difficulty.normal,
    );
    context.go('/game/minigame', extra: config);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = _waifu.primaryColor;

    return Scaffold(
      body: AnimatedBackground(
        waifu: _waifu,
        child: SafeArea(
          child: Column(
            children: [
              // ── App bar ─────────────────────────────────────────────
              ScreenHeader(
                title: l10n.freeMode,
                onBack: () {
                  ref.read(soundProvider).play(SoundEffect.navigate);
                  context.go('/menu');
                },
              ).animate().fadeIn(duration: 300.ms),

              // ── Waifu selector ──────────────────────────────────────
              SizedBox(
                height: 90,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: 5,
                  itemBuilder: (_, i) {
                    final w = getWaifuById(i);
                    final selected = i == _waifuIdx;
                    return Semantics(
                      button: true,
                      selected: selected,
                      child: GestureDetector(
                        onTap: () {
                          ref.read(soundProvider).play(SoundEffect.tap);
                          setState(() => _waifuIdx = i);
                        },
                        child: AnimatedContainer(
                          duration: 250.ms,
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              AppColors.radiusLg,
                            ),
                            color: selected
                                ? w.primaryColor.withValues(alpha: 0.17)
                                : AppColors.surface,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              WaifuPortrait(waifu: w, size: 52),
                              const SizedBox(height: 2),
                              Text(
                                w.name,
                                style: GoogleFonts.plusJakartaSans(
                                  color: selected
                                      ? w.primaryColor
                                      : Colors.white54,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ).animate().fadeIn(duration: 300.ms, delay: 100.ms),

              const SizedBox(height: 16),

              Text(
                l10n.pickAMiniGame,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  letterSpacing: 0.2,
                ),
              ).animate().fadeIn(duration: 300.ms, delay: 150.ms),

              const SizedBox(height: 12),

              // ── Game grid ───────────────────────────────────────────
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.6,
                  ),
                  itemCount: _games.length,
                  itemBuilder: (_, i) {
                    final g = _games[i];
                    return _GameCard(
                      emoji: g.emoji,
                      label: _gameLabel(l10n, g.type),
                      color: color,
                      onTap: () => _launch(g.type),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _GameCard({
    required this.emoji,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppColors.radiusLg),
            color: AppColors.surface,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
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

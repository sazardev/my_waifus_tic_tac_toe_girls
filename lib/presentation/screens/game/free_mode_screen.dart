import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/app_colors.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/waifus.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/services/sound_service.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_config.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/minigame_config.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/animated_background.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/waifu_portrait.dart';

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
    (type: MiniGameType.memoryMatch, label: 'Memory Match', emoji: '🃏'),
    (type: MiniGameType.simonSays, label: 'Simon Says', emoji: '🎵'),
    (type: MiniGameType.heartCatch, label: 'Heart Catch', emoji: '♥'),
    (type: MiniGameType.tapRush, label: 'Tap Rush', emoji: '⚡'),
    (type: MiniGameType.patternMirror, label: 'Pattern Mirror', emoji: '🔮'),
    (type: MiniGameType.wordScramble, label: 'Word Scramble', emoji: '🔤'),
    (type: MiniGameType.balloonPop, label: 'Balloon Pop', emoji: '🎈'),
    (type: MiniGameType.colorChain, label: 'Color Chain', emoji: '🎨'),
    (type: MiniGameType.mathSprint, label: 'Math Sprint', emoji: '🔢'),
    (type: MiniGameType.emojiSequence, label: 'Emoji Sequence', emoji: '😺'),
  ];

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
    final color = _waifu.primaryColor;

    return Scaffold(
      body: AnimatedBackground(
        waifu: _waifu,
        child: SafeArea(
          child: Column(
            children: [
              // ── App bar ─────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        ref.read(soundProvider).play(SoundEffect.navigate);
                        context.go('/menu');
                      },
                      icon: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: AppColors.textOnDark,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '🎮 Free Mode',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.pacifico(color: color, fontSize: 22),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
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
                    return GestureDetector(
                      onTap: () {
                        ref.read(soundProvider).play(SoundEffect.tap);
                        setState(() => _waifuIdx = i);
                      },
                      child: AnimatedContainer(
                        duration: 250.ms,
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? w.primaryColor : Colors.white24,
                            width: selected ? 2.5 : 1,
                          ),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: w.primaryColor.withValues(
                                      alpha: 0.5,
                                    ),
                                    blurRadius: 12,
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            WaifuPortrait(
                              waifu: w,
                              size: 52,
                              glowing: selected,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              w.name,
                              style: GoogleFonts.nunito(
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
                    );
                  },
                ),
              ).animate().fadeIn(duration: 300.ms, delay: 100.ms),

              const SizedBox(height: 16),

              Text(
                'Pick a game to play ♡',
                style: GoogleFonts.pacifico(
                  color: Colors.white70,
                  fontSize: 16,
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
                      label: g.label,
                      color: color,
                      delay: i * 50,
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
  final int delay;
  final VoidCallback onTap;

  const _GameCard({
    required this.emoji,
    required this.label,
    required this.color,
    required this.delay,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: color.withValues(alpha: 0.12),
          border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.15), blurRadius: 10),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(
      duration: 300.ms,
      delay: Duration(milliseconds: delay),
    );
  }
}

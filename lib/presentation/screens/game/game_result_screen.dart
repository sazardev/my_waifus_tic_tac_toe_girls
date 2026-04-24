import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/domain/entities/level_data.dart';
import 'package:my_waifu_playground/domain/entities/play_result.dart';
import 'package:my_waifu_playground/domain/entities/store_item_model.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';
import 'package:my_waifu_playground/presentation/providers/storage_provider.dart';
import 'package:my_waifu_playground/presentation/providers/store_provider.dart';
import 'package:my_waifu_playground/presentation/screens/game/gift_box_screen.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/core/services/sound_service.dart';
import 'package:my_waifu_playground/presentation/widgets/coin_display.dart';
import 'package:my_waifu_playground/presentation/widgets/kawaii_button.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

class GameResultScreen extends ConsumerStatefulWidget {
  final PlayResult result;

  const GameResultScreen({super.key, required this.result});

  @override
  ConsumerState<GameResultScreen> createState() => _GameResultScreenState();
}

class _GameResultScreenState extends ConsumerState<GameResultScreen> {
  int? _completedLevelId;
  final GlobalKey _captureKey = GlobalKey();
  bool _isSharing = false;
  GalleryItem? _giftItem;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final levelId = ref.read(currentStoryLevelProvider);
      if (levelId != null) {
        setState(() => _completedLevelId = levelId);
        if (widget.result.playerWon) {
          ref.read(progressProvider.notifier).completeLevel(levelId);
        }
      }
      ref.read(currentStoryLevelProvider.notifier).set(null);

      // Unlock a random free gallery image on every win
      if (widget.result.playerWon) {
        Future.wait([
          ref.read(galleryItemsProvider.future),
          ref.read(storeProvider.future),
        ]).then((results) {
          if (!mounted) return;
          final items = results[0] as List<GalleryItem>;
          final storeState = results[1] as StoreState;
          if (items.isEmpty) return;
          final unowned = items
              .where((i) => !storeState.owns(i.purchaseKey))
              .toList();
          if (unowned.isEmpty) return;
          final gift = unowned[math.Random().nextInt(unowned.length)];
          ref.read(storeProvider.notifier).unlockGalleryItemFree(gift);
          if (mounted) setState(() => _giftItem = gift);
        });
      }
    });
  }

  void _goToNextLevel(BuildContext context) {
    final result = widget.result;
    final playerWon = result.playerWon;
    final isDraw = result.isDraw;

    // On win: show gift box screen first if a gift was unlocked
    if (playerWon && _giftItem != null) {
      context.push(
        '/game/gift',
        extra: GiftRouteData(item: _giftItem!, waifu: result.primaryWaifu),
      );
      return;
    }

    // On draw or loss: replay the same level/config
    if (isDraw || !playerWon) {
      final completedId = _completedLevelId;
      if (completedId != null) {
        final sameLevel = allLevels.firstWhere(
          (l) => l.id == completedId,
          orElse: () => allLevels.first,
        );
        ref.read(currentStoryLevelProvider.notifier).set(sameLevel.id);
        if (sameLevel.isMiniGame) {
          context.go('/game/minigame', extra: sameLevel.toMiniGameConfig());
        } else {
          context.go('/game/play', extra: sameLevel.toGameConfig());
        }
      } else {
        // Free-play draw/loss: replay with same config
        final cfg = result.gameConfig;
        if (cfg != null) {
          context.go('/game/play', extra: cfg);
        } else {
          context.go('/menu');
        }
      }
      return;
    }

    final completedId = _completedLevelId;
    if (completedId != null && completedId < allLevels.length) {
      final nextLevel = allLevels.firstWhere(
        (l) => l.id == completedId + 1,
        orElse: () => allLevels.last,
      );
      // Set the new story level before navigating
      ref.read(currentStoryLevelProvider.notifier).set(nextLevel.id);
      if (nextLevel.isMiniGame) {
        context.go('/game/minigame', extra: nextLevel.toMiniGameConfig());
      } else {
        context.go('/game/play', extra: nextLevel.toGameConfig());
      }
    } else {
      context.go('/menu');
    }
  }

  Future<void> _shareResult(BuildContext context) async {
    setState(() => _isSharing = true);
    try {
      final boundary =
          _captureKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final Uint8List pngBytes = byteData.buffer.asUint8List();

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/waifu_result.png');
      await file.writeAsBytes(pngBytes);

      final waifu = widget.result.primaryWaifu;
      final playerWon = widget.result.playerWon;
      final text = playerWon
          ? 'I just beat ${waifu.name} ${waifu.emoji} in My Waifu Playground! ♡'
          : 'Playing My Waifu Playground with ${waifu.name} ${waifu.emoji}! ♡';

      await Share.shareXFiles([XFile(file.path)], text: text);
    } catch (_) {
      // silently ignore share errors
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final playerWon = result.playerWon;
    final isDraw = result.isDraw;

    final coinsEarned = result.coinsEarned;

    final streakMultiplier = (playerWon && result.winStreak >= 3)
        ? 2.0
        : (playerWon && result.winStreak == 2)
        ? 1.5
        : 1.0;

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

    final hasNextLevel =
        _completedLevelId != null && _completedLevelId! < allLevels.length;

    final continueLabel = (isDraw || !playerWon)
        ? 'Try Again ↺'
        : hasNextLevel
        ? 'Continue ♡'
        : 'To Map ♡';

    return Scaffold(
      body: AnimatedBackground(
        waifu: result.primaryWaifu,
        child: SafeArea(
          child: RepaintBoundary(
            key: _captureKey,
            child: Stack(
              children: [
                // ── Full-screen scrollable content ──────────────────────────
                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),

                      // ── Top row: Map button + Share button ────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Map button
                          GestureDetector(
                            onTap: () {
                              ref
                                  .read(soundProvider)
                                  .play(SoundEffect.navigate);
                              context.go('/menu');
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.map_outlined,
                                    color: Colors.white70,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Map',
                                    style: GoogleFonts.nunito(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Share button
                          GestureDetector(
                            onTap: _isSharing
                                ? null
                                : () => _shareResult(context),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: result.primaryWaifu.primaryColor
                                    .withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: result.primaryWaifu.primaryColor
                                      .withValues(alpha: 0.4),
                                ),
                              ),
                              child: _isSharing
                                  ? const Padding(
                                      padding: EdgeInsets.all(10),
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white70,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.share_rounded,
                                      color: Colors.white70,
                                      size: 20,
                                    ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(
                        duration: const Duration(milliseconds: 300),
                      ),

                      const SizedBox(height: 20),

                      // ── Lottie / fallback ────────────────────────────────
                      SizedBox(
                            width: 140,
                            height: 140,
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

                      const SizedBox(height: 8),

                      // ── Result label ────────────────────────────────────
                      Text(
                            resultLabel,
                            style: GoogleFonts.pacifico(
                              color: resultColor,
                              fontSize: 40,
                              shadows: [
                                Shadow(
                                  color: resultColor.withValues(alpha: 0.5),
                                  blurRadius: 24,
                                ),
                              ],
                            ),
                          )
                          .animate()
                          .fadeIn(
                            delay: const Duration(milliseconds: 250),
                            duration: const Duration(milliseconds: 400),
                          )
                          .slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 8),

                      // ── Streak badge ─────────────────────────────────────
                      if (playerWon && result.winStreak >= 2)
                        Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF6B35).withAlpha(30),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFFFF6B35).withAlpha(120),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    '🔥',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${result.winStreak} Win Streak!',
                                    style: GoogleFonts.nunito(
                                      color: const Color(0xFFFF6B35),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  if (streakMultiplier > 1.0) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      '×${streakMultiplier == 2.0 ? '2.0' : '1.5'}',
                                      style: GoogleFonts.nunito(
                                        color: const Color(0xFFFFD700),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            )
                            .animate()
                            .fadeIn(
                              delay: const Duration(milliseconds: 300),
                              duration: const Duration(milliseconds: 400),
                            )
                            .slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 28),

                      // ── Waifu full portrait + speech bubble ──────────────
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Large portrait
                          WaifuPortrait(
                            waifu: result.primaryWaifu,
                            size: 110,
                            glowing: true,
                            speaking: true,
                          ),
                          const SizedBox(width: 14),
                          // Speech bubble
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(20),
                                  topRight: Radius.circular(20),
                                  bottomRight: Radius.circular(20),
                                ),
                                border: Border.all(
                                  color: result.primaryWaifu.primaryColor
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                              child: Text(
                                (result.dialogueLog.isNotEmpty
                                            ? result.dialogueLog.last
                                            : '')
                                        .isNotEmpty
                                    ? result.dialogueLog.last
                                    : (playerWon
                                          ? '${result.primaryWaifu.emoji} You\'re incredible! I\'ll get you next time... ♡'
                                          : isDraw
                                          ? '${result.primaryWaifu.emoji} A draw! We\'re perfectly matched~ ♡'
                                          : '${result.primaryWaifu.emoji} Better luck next time! I\'ll be waiting ♡'),
                                style: GoogleFonts.nunito(
                                  color: AppColors.textOnDark,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(
                        delay: const Duration(milliseconds: 450),
                        duration: const Duration(milliseconds: 400),
                      ),

                      const SizedBox(height: 28),

                      // ── Coins reward ────────────────────────────────────
                      Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.gold.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '+ $coinsEarned',
                                  style: GoogleFonts.nunito(
                                    color: AppColors.gold,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                if (streakMultiplier > 1.0) ...[
                                  const SizedBox(width: 4),
                                  Text(
                                    '(×${streakMultiplier == 2.0 ? '2' : '1.5'})',
                                    style: GoogleFonts.nunito(
                                      color: const Color(0xFFFF6B35),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                                const SizedBox(width: 8),
                                CoinDisplay(coins: coinsEarned, large: true),
                              ],
                            ),
                          )
                          .animate()
                          .fadeIn(
                            delay: const Duration(milliseconds: 650),
                            duration: const Duration(milliseconds: 400),
                          )
                          .slideY(begin: 0.3, end: 0),

                      // ── Gift earned banner ───────────────────────────────
                      if (_giftItem != null) ...[
                        const SizedBox(height: 16),
                        Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    result.primaryWaifu.primaryColor.withValues(
                                      alpha: 0.25,
                                    ),
                                    result.primaryWaifu.accentColor.withValues(
                                      alpha: 0.25,
                                    ),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: result.primaryWaifu.primaryColor
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    '🎁',
                                    style: TextStyle(fontSize: 22),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Gift earned! Tap Continue~',
                                    style: GoogleFonts.nunito(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .scaleXY(
                              begin: 1.0,
                              end: 1.04,
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.easeInOut,
                            )
                            .animate()
                            .fadeIn(
                              delay: const Duration(milliseconds: 700),
                              duration: const Duration(milliseconds: 400),
                            ),
                      ],

                      const SizedBox(height: 36),

                      // ── Continue button ─────────────────────────────────
                      SizedBox(
                            width: double.infinity,
                            child: KawaiiButton(
                              label: continueLabel,
                              onTap: () {
                                ref
                                    .read(soundProvider)
                                    .play(SoundEffect.navigate);
                                _goToNextLevel(context);
                              },
                              color: result.primaryWaifu.primaryColor,
                            ),
                          )
                          .animate()
                          .fadeIn(
                            delay: const Duration(milliseconds: 800),
                            duration: const Duration(milliseconds: 400),
                          )
                          .slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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

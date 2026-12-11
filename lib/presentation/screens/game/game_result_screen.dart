import 'dart:async';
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
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/core/services/notification_service.dart';
import 'package:my_waifu_playground/presentation/providers/locale_provider.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';
import 'package:my_waifu_playground/presentation/providers/storage_provider.dart';
import 'package:my_waifu_playground/presentation/providers/store_provider.dart';
import 'package:my_waifu_playground/presentation/screens/game/gift_box_screen.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/core/services/sound_service.dart';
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
      unawaited(_maybePromptNotifications());
    });
  }

  /// Prompt único (primera partida completada): ofrece activar los
  /// recordatorios de las waifus. No se repite nunca más.
  Future<void> _maybePromptNotifications() async {
    final prefs = ref.read(sharedPrefsProvider);
    if (prefs.getBool('notif_prompted') ?? false) return;
    final svc = ref.read(notificationServiceProvider);
    if (svc.enabled) {
      await prefs.setBool('notif_prompted', true);
      return;
    }
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final enable = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.notifPromptTitle),
        content: Text(l10n.notifPromptBody(widget.result.primaryWaifu.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.notifNotNow),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.notifEnable),
          ),
        ],
      ),
    );
    await prefs.setBool('notif_prompted', true);
    if (enable != true || !mounted) return;
    final granted = await svc.requestPermission();
    if (!mounted) return;
    if (granted) {
      await svc.setEnabled(
        true,
        localeCode: ref.read(localeProvider).languageCode,
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.notifDeniedBody)));
    }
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

  Future<void> _shareResult(AppLocalizations l10n) async {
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
          ? l10n.result_shareWinText(waifu.name, waifu.emoji)
          : l10n.result_sharePlayText(waifu.name, waifu.emoji);

      await Share.shareXFiles([XFile(file.path)], text: text);
    } catch (_) {
      // silently ignore share errors
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
        ? l10n.youWon
        : isDraw
        ? l10n.drawResult
        : l10n.youLost;

    final lottieFile = playerWon
        ? 'assets/lottie/win.json'
        : 'assets/lottie/lose.json';

    final resultColor = playerWon
        ? AppColors.gold
        : isDraw
        ? AppColors.secondary
        : result.primaryWaifu.primaryColor;

    final hasNextLevel =
        _completedLevelId != null && _completedLevelId! < allLevels.length;

    final continueLabel = (isDraw || !playerWon)
        ? l10n.tryAgain
        : hasNextLevel
        ? l10n.continueAction
        : l10n.backToMap;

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
                          Semantics(
                            button: true,
                            child: GestureDetector(
                              onTap: () {
                                ref
                                    .read(soundProvider)
                                    .play(SoundEffect.navigate);
                                context.go('/menu');
                              },
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 44,
                                  minWidth: 44,
                                ),
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceRaised,
                                      borderRadius: BorderRadius.circular(999),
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
                                          l10n.map,
                                          style: GoogleFonts.plusJakartaSans(
                                            color: Colors.white70,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Share button
                          Semantics(
                            button: true,
                            label: l10n.share,
                            child: GestureDetector(
                              onTap: _isSharing
                                  ? null
                                  : () => _shareResult(l10n),
                              child: SizedBox(
                                width: 44,
                                height: 44,
                                child: Center(
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceRaised,
                                      shape: BoxShape.circle,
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
                              // Con movimiento reducido no se repite.
                              repeat:
                                  playerWon &&
                                  !MediaQuery.of(context).disableAnimations,
                              errorBuilder: (_, _, _) => _ResultAnimation(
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
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              color: resultColor,
                              fontSize: 40,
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
                                color: const Color(
                                  0xFFFF6B35,
                                ).withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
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
                                    l10n.winStreak(result.winStreak),
                                    style: GoogleFonts.plusJakartaSans(
                                      color: const Color(0xFFFF6B35),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  if (streakMultiplier > 1.0) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      '×${streakMultiplier == 2.0 ? '2.0' : '1.5'}',
                                      style: GoogleFonts.plusJakartaSans(
                                        color: AppColors.gold,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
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
                                color: AppColors.surface,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(20),
                                  topRight: Radius.circular(20),
                                  bottomRight: Radius.circular(20),
                                ),
                              ),
                              child: Text(
                                (result.dialogueLog.isNotEmpty
                                            ? result.dialogueLog.last
                                            : '')
                                        .isNotEmpty
                                    ? result.dialogueLog.last
                                    : (playerWon
                                          ? l10n.result_fallbackWin(
                                              result.primaryWaifu.emoji,
                                            )
                                          : isDraw
                                          ? l10n.result_fallbackDraw(
                                              result.primaryWaifu.emoji,
                                            )
                                          : l10n.result_fallbackLose(
                                              result.primaryWaifu.emoji,
                                            )),
                                style: GoogleFonts.plusJakartaSans(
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
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(
                                AppColors.radiusLg,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.monetization_on_rounded,
                                  color: AppColors.gold,
                                  size: 26,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '+$coinsEarned',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: AppColors.gold,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                if (streakMultiplier > 1.0) ...[
                                  const SizedBox(width: 4),
                                  Text(
                                    '(×${streakMultiplier == 2.0 ? '2' : '1.5'})',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: const Color(0xFFFF6B35),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                                const SizedBox(width: 8),
                                Text(
                                  l10n.coinsWord,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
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
                            color: result.primaryWaifu.primaryColor.withValues(
                              alpha: 0.14,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.card_giftcard_rounded,
                                color: result.primaryWaifu.primaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.giftEarnedBanner,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(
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
    final icon = playerWon
        ? Icons.emoji_events_outlined
        : isDraw
        ? Icons.handshake_outlined
        : Icons.favorite_border_rounded;
    return Center(
      child: Container(
        width: 84,
        height: 84,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 36),
      ),
    );
  }
}

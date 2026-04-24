import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/domain/entities/level_data.dart';
import 'package:my_waifu_playground/domain/entities/progress_state.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';
import 'package:my_waifu_playground/presentation/providers/storage_provider.dart';
import 'package:my_waifu_playground/presentation/widgets/coin_display.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

class LevelMapScreen extends ConsumerStatefulWidget {
  const LevelMapScreen({super.key});

  @override
  ConsumerState<LevelMapScreen> createState() => _LevelMapScreenState();
}

class _LevelMapScreenState extends ConsumerState<LevelMapScreen> {
  final ScrollController _scrollController = ScrollController();

  // Winding path x-alignments per position-in-section (0–4)
  static const List<double> _xAlign = [
    0.5,
    0.72,
    0.88,
    0.72,
    0.5,
    0.28,
    0.12,
    0.28,
    0.5,
    0.72,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToCurrentLevel(),
    );
  }

  void _scrollToCurrentLevel() {
    final progress = ref.read(progressProvider).value;
    if (progress == null) return;
    final currentId = progress.highestUnlockedLevel.clamp(1, 50);
    // Each level node is ~110px, section headers ~130px, connector ~40px
    // Rough estimate: scroll position = section headers before + level nodes before
    final sectionIdx = (currentId - 1) ~/ 10;
    final nodeIdx = currentId - 1;
    final estimated = sectionIdx * 130.0 + nodeIdx * 150.0;
    final target = (estimated - 200).clamp(0.0, double.infinity);
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progressAsync = ref.watch(progressProvider);
    final isTabletDevice = isTablet(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: SafeArea(
          child: Column(
            children: [
              _TopBar(isTablet: isTabletDevice),
              Expanded(
                child: progressAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                  error: (e, _) => Center(
                    child: Text(
                      'Error: $e',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  data: (progress) => _LevelPath(
                    progress: progress,
                    scrollController: _scrollController,
                    xAlign: _xAlign,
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

// ── Top Bar ──────────────────────────────────────────────────────────────────

class _TopBar extends ConsumerWidget {
  final bool isTablet;
  const _TopBar({required this.isTablet});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coins = ref.watch(progressProvider).value?.coins ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // Title
          Text(
            '♡ Story Mode',
            style: GoogleFonts.pacifico(
              color: AppColors.primary,
              fontSize: isTablet ? 24 : 20,
            ),
          ),
          const Spacer(),
          // Coins
          CoinDisplay(coins: coins),
          const SizedBox(width: 8),
          // Free Play button
          _IconBtn(
            tooltip: 'Free Play',
            icon: Icons.sports_esports,
            onTap: () => context.go('/game/select'),
          ),
          const SizedBox(width: 2),
          // My Waifus
          _IconBtn(
            tooltip: 'My Waifus',
            icon: Icons.favorite_rounded,
            onTap: () => context.push('/waifus'),
          ),
          const SizedBox(width: 2),
          // Store
          _IconBtn(
            tooltip: 'Store',
            icon: Icons.storefront,
            onTap: () => context.go('/store'),
          ),
          const SizedBox(width: 2),
          // History
          _IconBtn(
            tooltip: 'History',
            icon: Icons.history,
            onTap: () => context.go('/history'),
          ),
        ],
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, color: Colors.white70, size: 22),
          ),
        ),
      ),
    );
  }
}

// ── Level Path ────────────────────────────────────────────────────────────────

class _LevelPath extends StatelessWidget {
  final ProgressState progress;
  final ScrollController scrollController;
  final List<double> xAlign;

  const _LevelPath({
    required this.progress,
    required this.scrollController,
    required this.xAlign,
  });

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final nodeSize = screenW < 400 ? 64.0 : 72.0;

    // Build the full list of widgets (section headers + level nodes + connectors)
    final List<Widget> items = [];
    for (int section = 0; section < 5; section++) {
      final waifu = allWaifus[section];
      final firstLevel = section * 10 + 1;
      final sectionUnlocked = progress.highestUnlockedLevel >= firstLevel;

      // Section header
      items.add(
        _SectionHeader(
          waifu: waifu,
          unlocked: sectionUnlocked,
          sectionNumber: section + 1,
        ),
      );

      // 10 levels in this section
      for (int pos = 0; pos < 10; pos++) {
        final levelId = section * 10 + pos + 1;
        final level = allLevels[levelId - 1];
        final isComplete = progress.isLevelComplete(levelId);
        final isCurrent = progress.highestUnlockedLevel == levelId;
        final isUnlocked = levelId <= progress.highestUnlockedLevel;
        final x = xAlign[pos];

        // Connector line from previous node (except first in section)
        if (pos > 0) {
          final prevX = xAlign[pos - 1];
          items.add(
            _Connector(
              fromFraction: prevX,
              toFraction: x,
              color: isUnlocked
                  ? waifu.primaryColor.withValues(alpha: 0.6)
                  : Colors.white12,
              screenW: screenW,
            ),
          );
        }

        items.add(
          _LevelNodeRow(
            level: level,
            xFraction: x,
            nodeSize: nodeSize,
            isComplete: isComplete,
            isCurrent: isCurrent,
            isUnlocked: isUnlocked,
            waifuColor: waifu.primaryColor,
            screenW: screenW,
          ),
        );
      }

      // Bottom spacing between sections
      items.add(const SizedBox(height: 24));
    }

    // Final completion banner
    items.add(
      _CompletionBanner(allDone: progress.completedLevels.length >= 50),
    );
    items.add(const SizedBox(height: 48));

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.only(top: 8),
      children: items,
    );
  }
}

// ── Section Header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final dynamic waifu;
  final bool unlocked;
  final int sectionNumber;

  const _SectionHeader({
    required this.waifu,
    required this.unlocked,
    required this.sectionNumber,
  });

  @override
  Widget build(BuildContext context) {
    final color = unlocked ? waifu.primaryColor as Color : AppColors.locked;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          if (unlocked)
            WaifuPortrait(waifu: waifu, size: 44, glowing: false)
          else
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white12,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24),
              ),
              child: const Icon(Icons.lock, color: Colors.white30, size: 22),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chapter $sectionNumber',
                  style: TextStyle(
                    color: color.withValues(alpha: 0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  unlocked ? waifu.name as String : '???',
                  style: GoogleFonts.pacifico(color: color, fontSize: 18),
                ),
              ],
            ),
          ),
          if (!unlocked)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'LOCKED',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.4,
                ),
              ),
            ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1, end: 0);
  }
}

// ── Connector Line ─────────────────────────────────────────────────────────

class _Connector extends StatelessWidget {
  final double fromFraction;
  final double toFraction;
  final Color color;
  final double screenW;

  const _Connector({
    required this.fromFraction,
    required this.toFraction,
    required this.color,
    required this.screenW,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      width: double.infinity,
      child: CustomPaint(
        painter: _ConnectorPainter(
          fromX: fromFraction * screenW,
          toX: toFraction * screenW,
          color: color,
        ),
      ),
    );
  }
}

class _ConnectorPainter extends CustomPainter {
  final double fromX;
  final double toX;
  final Color color;

  _ConnectorPainter({
    required this.fromX,
    required this.toX,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(fromX, 0)
      ..cubicTo(
        fromX,
        size.height * 0.4,
        toX,
        size.height * 0.6,
        toX,
        size.height,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ConnectorPainter old) =>
      old.fromX != fromX || old.toX != toX || old.color != color;
}

// ── Level Node Row ─────────────────────────────────────────────────────────

class _LevelNodeRow extends ConsumerWidget {
  final LevelData level;
  final double xFraction;
  final double nodeSize;
  final bool isComplete;
  final bool isCurrent;
  final bool isUnlocked;
  final Color waifuColor;
  final double screenW;

  const _LevelNodeRow({
    required this.level,
    required this.xFraction,
    required this.nodeSize,
    required this.isComplete,
    required this.isCurrent,
    required this.isUnlocked,
    required this.waifuColor,
    required this.screenW,
  });

  void _onTap(BuildContext context, WidgetRef ref) {
    if (!isUnlocked) return;
    // Set current story level provider
    ref.read(currentStoryLevelProvider.notifier).set(level.id);
    if (level.isMiniGame) {
      // Navigate to the mini-game screen
      context.go('/game/minigame', extra: level.toMiniGameConfig());
    } else {
      // Navigate to tic-tac-toe game with auto-configured GameConfig
      context.go('/game/play', extra: level.toGameConfig());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nodeX = xFraction * screenW - nodeSize / 2;

    return SizedBox(
      height: nodeSize + 28,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned(
            left: nodeX.clamp(8, screenW - nodeSize - 8),
            top: 0,
            child: GestureDetector(
              onTap: isUnlocked ? () => _onTap(context, ref) : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _NodeCircle(
                    size: nodeSize,
                    isComplete: isComplete,
                    isCurrent: isCurrent,
                    isUnlocked: isUnlocked,
                    color: waifuColor,
                    levelId: level.id,
                    isMiniGame: level.isMiniGame,
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: nodeSize + 20,
                    child: Text(
                      level.title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isUnlocked ? Colors.white : Colors.white30,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Node Circle ────────────────────────────────────────────────────────────

class _NodeCircle extends StatelessWidget {
  final double size;
  final bool isComplete;
  final bool isCurrent;
  final bool isUnlocked;
  final Color color;
  final int levelId;
  final bool isMiniGame;

  const _NodeCircle({
    required this.size,
    required this.isComplete,
    required this.isCurrent,
    required this.isUnlocked,
    required this.color,
    required this.levelId,
    this.isMiniGame = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget circle;

    if (isComplete) {
      circle = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 8),
          ],
        ),
        child: Icon(Icons.check_rounded, color: Colors.white, size: size * 0.5),
      );
    } else if (isCurrent) {
      circle =
          Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.2),
                  border: Border.all(color: color, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.6),
                      blurRadius: 14,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '$levelId',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: size * 0.3,
                    ),
                  ),
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.12, 1.12),
                duration: 900.ms,
              );
    } else if (isUnlocked) {
      circle = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.15),
          border: Border.all(color: color.withValues(alpha: 0.6), width: 2),
        ),
        child: Center(
          child: Text(
            '$levelId',
            style: TextStyle(
              color: color.withValues(alpha: 0.8),
              fontWeight: FontWeight.bold,
              fontSize: size * 0.3,
            ),
          ),
        ),
      );
    } else {
      circle = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.05),
          border: Border.all(color: Colors.white24, width: 2),
        ),
        child: Icon(Icons.lock, color: Colors.white30, size: size * 0.4),
      );
    }

    // Overlay a 🎮 badge in the top-right corner for mini-game levels
    if (isMiniGame) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          circle,
          Positioned(
            top: -4,
            right: -4,
            child: Container(
              width: size * 0.36,
              height: size * 0.36,
              decoration: BoxDecoration(
                color: Colors.deepPurple,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurple.withValues(alpha: 0.6),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Center(
                child: Text('🎮', style: TextStyle(fontSize: size * 0.16)),
              ),
            ),
          ),
        ],
      );
    }

    return circle;
  }
}

// ── Completion Banner ────────────────────────────────────────────────────────

class _CompletionBanner extends StatelessWidget {
  final bool allDone;
  const _CompletionBanner({required this.allDone});

  @override
  Widget build(BuildContext context) {
    if (!allDone) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.gold.withValues(alpha: 0.3),
            AppColors.primary.withValues(alpha: 0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          Text('🎉', style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 8),
          Text(
            'You conquered all waifus!',
            style: GoogleFonts.pacifico(color: AppColors.gold, fontSize: 20),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'A true champion of the heart.',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).scale();
  }
}

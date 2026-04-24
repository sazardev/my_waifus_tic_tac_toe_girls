import 'dart:ui';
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
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

class LevelMapScreen extends ConsumerStatefulWidget {
  const LevelMapScreen({super.key});

  @override
  ConsumerState<LevelMapScreen> createState() => _LevelMapScreenState();
}

class _LevelMapScreenState extends ConsumerState<LevelMapScreen> {
  final ScrollController _scrollController = ScrollController();

  // Winding path x-alignments per position-in-section (0–19)
  static const List<double> _xAlign = [
    0.50,
    0.72,
    0.88,
    0.72,
    0.50,
    0.28,
    0.12,
    0.28,
    0.50,
    0.72,
    0.88,
    0.72,
    0.50,
    0.28,
    0.12,
    0.28,
    0.50,
    0.72,
    0.88,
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
    final currentId = progress.highestUnlockedLevel.clamp(1, 100);
    // Each level node is ~110px, section headers ~130px, connector ~40px
    // Rough estimate: scroll position = section headers before + level nodes before
    final sectionIdx = (currentId - 1) ~/ 20;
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
    final nodeSize = screenW < 400
        ? 82.0
        : screenW < 600
        ? 92.0
        : 104.0;

    // Build the full list of widgets (section headers + level nodes + connectors)
    final List<Widget> items = [];
    for (int section = 0; section < 5; section++) {
      final waifu = allWaifus[section];
      final firstLevel = section * 20 + 1;
      final sectionUnlocked = progress.highestUnlockedLevel >= firstLevel;
      final levelsDone = List.generate(
        20,
        (i) => section * 20 + i + 1,
      ).where((id) => progress.isLevelComplete(id)).length;

      // Section header
      items.add(
        _SectionHeader(
          waifu: waifu,
          unlocked: sectionUnlocked,
          sectionNumber: section + 1,
          levelsDone: levelsDone,
        ),
      );

      // 20 levels in this section
      for (int pos = 0; pos < 20; pos++) {
        final levelId = section * 20 + pos + 1;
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
            waifuColor: waifu.primaryColor as Color,
            waifuId: (waifu.id as int),
            waifuEmoji: (waifu.emoji as String),
            screenW: screenW,
          ),
        );
      }

      // Bottom spacing between sections
      items.add(const SizedBox(height: 24));
    }

    // Final completion banner
    items.add(
      _CompletionBanner(allDone: progress.completedLevels.length >= 100),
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
  final int levelsDone;

  const _SectionHeader({
    required this.waifu,
    required this.unlocked,
    required this.sectionNumber,
    required this.levelsDone,
  });

  @override
  Widget build(BuildContext context) {
    final color = unlocked
        ? waifu.primaryColor as Color
        : const Color(0xFF5A4060);
    final screenW = MediaQuery.of(context).size.width;
    final isTabletDevice = screenW >= 600;

    return Container(
      margin: EdgeInsets.fromLTRB(
        isTabletDevice ? 32 : 16,
        20,
        isTabletDevice ? 32 : 16,
        4,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: unlocked
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Background gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: unlocked
                      ? [
                          color.withValues(alpha: 0.28),
                          color.withValues(alpha: 0.12),
                        ]
                      : [const Color(0xFF2A1A30), const Color(0xFF1A0A20)],
                ),
              ),
            ),
            // Top glowing border
            Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: color.withValues(alpha: unlocked ? 0.7 : 0.2),
                    width: 2,
                  ),
                  left: BorderSide(
                    color: color.withValues(alpha: unlocked ? 0.4 : 0.1),
                    width: 1,
                  ),
                  right: BorderSide(
                    color: color.withValues(alpha: unlocked ? 0.4 : 0.1),
                    width: 1,
                  ),
                  bottom: BorderSide(
                    color: color.withValues(alpha: unlocked ? 0.2 : 0.1),
                    width: 1,
                  ),
                ),
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Portrait or lock
                  if (unlocked)
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.5),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: WaifuPortrait(
                        waifu: waifu,
                        size: isTabletDevice ? 60 : 52,
                        glowing: true,
                      ),
                    )
                  else
                    Container(
                      width: isTabletDevice ? 60 : 52,
                      height: isTabletDevice ? 60 : 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.15),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.lock_rounded,
                        color: Colors.white.withValues(alpha: 0.3),
                        size: 26,
                      ),
                    ),
                  const SizedBox(width: 14),
                  // Chapter info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Chapter label pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'CHAPTER $sectionNumber',
                            style: TextStyle(
                              color: color,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          unlocked ? waifu.name as String : '???',
                          style: GoogleFonts.pacifico(
                            color: unlocked ? Colors.white : Colors.white38,
                            fontSize: isTabletDevice ? 22 : 19,
                          ),
                        ),
                        if (unlocked) ...[
                          const SizedBox(height: 6),
                          // Progress bar
                          LayoutBuilder(
                            builder: (ctx, constraints) {
                              final barW = constraints.maxWidth;
                              return Stack(
                                children: [
                                  // Track
                                  Container(
                                    height: 6,
                                    width: barW,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  // Fill
                                  AnimatedContainer(
                                    duration: 600.ms,
                                    curve: Curves.easeOut,
                                    height: 6,
                                    width:
                                        barW *
                                        (levelsDone / 20).clamp(0.0, 1.0),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          color,
                                          color.withValues(alpha: 0.7),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                      boxShadow: [
                                        BoxShadow(
                                          color: color.withValues(alpha: 0.6),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$levelsDone / 20 levels',
                            style: TextStyle(
                              color: color.withValues(alpha: 0.8),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Right badge
                  if (!unlocked)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: Text(
                        'LOCKED',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.35),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.4,
                        ),
                      ),
                    )
                  else if (levelsDone == 20)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50).withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF4CAF50).withValues(alpha: 0.5),
                        ),
                      ),
                      child: const Icon(
                        Icons.star_rounded,
                        color: Color(0xFF4CAF50),
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 450.ms).slideY(begin: -0.06, end: 0);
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
      height: 52,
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
    final isLocked = color.a < 0.25;

    if (isLocked) {
      // Dashed thin line for locked
      final paint = Paint()
        ..color = color
        ..strokeWidth = 2.5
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

      final metric = path.computeMetrics().first;
      const dashLen = 6.0;
      const gapLen = 5.0;
      double dist = 0;
      final dashPath = Path();
      while (dist < metric.length) {
        final end = (dist + dashLen).clamp(0.0, metric.length);
        dashPath.addPath(metric.extractPath(dist, end), Offset.zero);
        dist += dashLen + gapLen;
      }
      canvas.drawPath(dashPath, paint);
    } else {
      // Outer glow
      final glowPaint = Paint()
        ..color = color.withAlpha(40)
        ..strokeWidth = 9
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      // Main line
      final linePaint = Paint()
        ..color = color
        ..strokeWidth = 4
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

      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, linePaint);

      // Dot at midpoint
      final metric = path.computeMetrics().first;
      final midTangent = metric.getTangentForOffset(metric.length * 0.5);
      if (midTangent != null) {
        canvas.drawCircle(
          midTangent.position,
          4,
          Paint()..color = Colors.white.withAlpha(200),
        );
        canvas.drawCircle(midTangent.position, 3, Paint()..color = color);
      }
    }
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
  final int waifuId;
  final String waifuEmoji;
  final double screenW;

  const _LevelNodeRow({
    required this.level,
    required this.xFraction,
    required this.nodeSize,
    required this.isComplete,
    required this.isCurrent,
    required this.isUnlocked,
    required this.waifuColor,
    required this.waifuId,
    required this.waifuEmoji,
    required this.screenW,
  });

  void _onTap(BuildContext context, WidgetRef ref) {
    if (!isUnlocked) return;
    ref.read(currentStoryLevelProvider.notifier).set(level.id);
    if (level.isMiniGame) {
      context.go('/game/minigame', extra: level.toMiniGameConfig());
    } else {
      context.go('/game/play', extra: level.toGameConfig());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nodeX = xFraction * screenW - nodeSize / 2;
    final rowHeight = nodeSize + 54.0;

    return SizedBox(
      height: rowHeight,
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
                    waifuId: waifuId,
                    waifuEmoji: waifuEmoji,
                  ),
                  const SizedBox(height: 5),
                  SizedBox(
                    width: nodeSize + 28,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          level.title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isUnlocked
                                ? Colors.white.withValues(alpha: 0.92)
                                : Colors.white.withValues(alpha: 0.22),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                      ],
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

/// Maps a waifuId to the store preview image path for their free default background.
String _waifuBgPreview(int waifuId) => switch (waifuId) {
  0 => 'assets/images/store/sakura_bg_default.png',
  1 => 'assets/images/store/yuki_bg_default.png',
  2 => 'assets/images/store/hana_bg_default.png',
  3 => 'assets/images/store/miku_bg_default.png',
  4 => 'assets/images/store/rei_bg_default.png',
  _ => 'assets/images/store/sakura_bg_default.png',
};

class _NodeCircle extends StatelessWidget {
  final double size;
  final bool isComplete;
  final bool isCurrent;
  final bool isUnlocked;
  final Color color;
  final int levelId;
  final bool isMiniGame;
  final int waifuId;
  final String waifuEmoji;

  const _NodeCircle({
    required this.size,
    required this.isComplete,
    required this.isCurrent,
    required this.isUnlocked,
    required this.color,
    required this.levelId,
    this.isMiniGame = false,
    required this.waifuId,
    required this.waifuEmoji,
  });

  @override
  Widget build(BuildContext context) {
    Widget circle;

    if (isComplete) {
      // ── Completed: show waifu background image with checkmark badge ──
      circle = Stack(
        alignment: Alignment.center,
        children: [
          // Drop shadow
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.55),
                  blurRadius: 14,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          // Circle with background image
          ClipOval(
            child: SizedBox(
              width: size,
              height: size,
              child: Image.asset(
                _waifuBgPreview(waifuId),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  // Fallback: waifu color gradient with emoji
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        color.withValues(alpha: 0.9),
                        color.withValues(alpha: 0.5),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      waifuEmoji,
                      style: TextStyle(fontSize: size * 0.42),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Subtle dark overlay so the checkmark reads well
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.35),
                ],
              ),
            ),
          ),
          // White ring border
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.85),
                width: 3,
              ),
            ),
          ),
          // Checkmark badge (bottom-right)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: size * 0.38,
              height: size * 0.38,
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withValues(alpha: 0.6),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: size * 0.22,
              ),
            ),
          ),
        ],
      );
    } else if (isCurrent) {
      // ── Current: glowing "PLAY" pulsing button ──
      circle =
          Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      color.withValues(alpha: 0.35),
                      color.withValues(alpha: 0.1),
                    ],
                  ),
                  border: Border.all(color: color, width: 3.5),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.7),
                      blurRadius: 20,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.play_arrow_rounded,
                      color: color,
                      size: size * 0.38,
                    ),
                    Text(
                      'PLAY',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w900,
                        fontSize: size * 0.17,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.1, 1.1),
                duration: 850.ms,
                curve: Curves.easeInOut,
              );
    } else if (isUnlocked) {
      // ── Unlocked but not yet attempted ──
      circle = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.12),
          border: Border.all(color: color.withValues(alpha: 0.55), width: 2.5),
        ),
        child: Center(
          child: Text(
            '$levelId',
            style: TextStyle(
              color: color.withValues(alpha: 0.9),
              fontWeight: FontWeight.bold,
              fontSize: size * 0.32,
            ),
          ),
        ),
      );
    } else {
      // ── Locked: blurred frosted glass ──
      circle = ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.04),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.12),
                width: 1.5,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.lock_rounded,
                color: Colors.white.withValues(alpha: 0.25),
                size: size * 0.38,
              ),
            ),
          ),
        ),
      );
    }

    // Overlay a 🎮 badge in the top-left corner for mini-game levels
    if (isMiniGame) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          circle,
          Positioned(
            top: -3,
            left: -3,
            child: Container(
              width: size * 0.36,
              height: size * 0.36,
              decoration: BoxDecoration(
                color: const Color(0xFF6A3DE8),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6A3DE8).withValues(alpha: 0.6),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Center(
                child: Text('🎮', style: TextStyle(fontSize: size * 0.15)),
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

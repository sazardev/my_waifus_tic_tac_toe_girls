import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/domain/entities/level_data.dart';
import 'package:my_waifu_playground/domain/entities/progress_state.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';
import 'package:my_waifu_playground/presentation/providers/storage_provider.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/presentation/widgets/app_surface.dart';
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
    final l10n = AppLocalizations.of(context)!;
    final progressAsync = ref.watch(progressProvider);
    final isTabletDevice = isTablet(context);

    return Scaffold(
      body: AnimatedBackground(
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
                      l10n.errorWith(e.toString()),
                      style: const TextStyle(color: AppColors.textOnDark),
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
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // Title
          Expanded(
            child: Text(
              '♡ ${l10n.storyMode}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                color: AppColors.textOnDark,
                fontSize: isTablet ? 24 : 20,
                letterSpacing: -0.3,
              ),
            ),
          ),
          // Free Play button
          _IconBtn(
            tooltip: l10n.levelmapFreePlay,
            icon: Icons.sports_esports,
            onTap: () => context.go('/game/select'),
          ),
          const SizedBox.shrink(),
          // My Waifus
          _IconBtn(
            tooltip: l10n.myWaifus,
            icon: Icons.favorite_rounded,
            onTap: () => context.push('/waifus'),
          ),
          const SizedBox.shrink(),
          // Store
          _IconBtn(
            tooltip: l10n.store,
            icon: Icons.storefront,
            onTap: () => context.go('/store'),
          ),
          const SizedBox.shrink(),
          // Language
          _IconBtn(
            tooltip: l10n.languageTitle,
            icon: Icons.language_rounded,
            onTap: () => context.push('/language'),
          ),
          const SizedBox.shrink(),
          // Settings
          _IconBtn(
            tooltip: l10n.settingsTitle,
            icon: Icons.settings_rounded,
            onTap: () => context.push('/settings'),
          ),
          const SizedBox.shrink(),
          // History
          _IconBtn(
            tooltip: l10n.history,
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
          borderRadius: BorderRadius.circular(AppColors.radiusLg),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Icon(icon, color: AppColors.textSecondary, size: 22),
            ),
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
                  ? waifu.primaryColor.withValues(alpha: 0.5)
                  : AppColors.hairlineStrong,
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
            waifuId: waifu.id,
            waifuEmoji: waifu.emoji,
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
    final l10n = AppLocalizations.of(context)!;
    final color = unlocked ? waifu.primaryColor as Color : AppColors.locked;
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
        color: unlocked
            ? Color.lerp(AppColors.surface, color, 0.16) ?? AppColors.surface
            : AppColors.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusXl),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Portrait or lock
            if (unlocked)
              WaifuPortrait(waifu: waifu, size: isTabletDevice ? 60 : 52)
            else
              Container(
                width: isTabletDevice ? 60 : 52,
                height: isTabletDevice ? 60 : 52,
                decoration: BoxDecoration(
                  color: AppColors.surfaceRaised,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_rounded,
                  color: AppColors.textLight,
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
                  PillTag(
                    label: '${l10n.chapterWord} $sectionNumber',
                    color: color,
                    fontSize: 10,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    unlocked ? waifu.name as String : '???',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      color: unlocked
                          ? AppColors.textOnDark
                          : AppColors.textLight,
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
                                color: AppColors.hairlineStrong,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            // Fill
                            AnimatedContainer(
                              duration: 600.ms,
                              curve: Curves.easeOut,
                              height: 6,
                              width: barW * (levelsDone / 20).clamp(0.0, 1.0),
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.levelsProgress(levelsDone),
                      style: TextStyle(
                        color: color,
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
              PillTag(label: l10n.lockedWord, color: AppColors.locked)
            else if (levelsDone == 20)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.star_rounded,
                  color: AppColors.success,
                  size: 20,
                ),
              ),
          ],
        ),
      ),
    );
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
      final linePaint = Paint()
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

      canvas.drawPath(path, linePaint);

      // Dot at midpoint
      final metric = path.computeMetrics().first;
      final midTangent = metric.getTangentForOffset(metric.length * 0.5);
      if (midTangent != null) {
        canvas.drawCircle(
          midTangent.position,
          4,
          Paint()..color = AppColors.textOnDark,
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

/// Título del nivel localizado por su id.
String _levelTitle(AppLocalizations l10n, LevelData level) =>
    switch (level.id) {
      1 => l10n.lvlTitle1,
      2 => l10n.lvlTitle2,
      3 => l10n.lvlTitle3,
      4 => l10n.lvlTitle4,
      5 => l10n.lvlTitle5,
      6 => l10n.lvlTitle6,
      7 => l10n.lvlTitle7,
      8 => l10n.lvlTitle8,
      9 => l10n.lvlTitle9,
      10 => l10n.lvlTitle10,
      11 => l10n.lvlTitle11,
      12 => l10n.lvlTitle12,
      13 => l10n.lvlTitle13,
      14 => l10n.lvlTitle14,
      15 => l10n.lvlTitle15,
      16 => l10n.lvlTitle16,
      17 => l10n.lvlTitle17,
      18 => l10n.lvlTitle18,
      19 => l10n.lvlTitle19,
      20 => l10n.lvlTitle20,
      21 => l10n.lvlTitle21,
      22 => l10n.lvlTitle22,
      23 => l10n.lvlTitle23,
      24 => l10n.lvlTitle24,
      25 => l10n.lvlTitle25,
      26 => l10n.lvlTitle26,
      27 => l10n.lvlTitle27,
      28 => l10n.lvlTitle28,
      29 => l10n.lvlTitle29,
      30 => l10n.lvlTitle30,
      31 => l10n.lvlTitle31,
      32 => l10n.lvlTitle32,
      33 => l10n.lvlTitle33,
      34 => l10n.lvlTitle34,
      35 => l10n.lvlTitle35,
      36 => l10n.lvlTitle36,
      37 => l10n.lvlTitle37,
      38 => l10n.lvlTitle38,
      39 => l10n.lvlTitle39,
      40 => l10n.lvlTitle40,
      41 => l10n.lvlTitle41,
      42 => l10n.lvlTitle42,
      43 => l10n.lvlTitle43,
      44 => l10n.lvlTitle44,
      45 => l10n.lvlTitle45,
      46 => l10n.lvlTitle46,
      47 => l10n.lvlTitle47,
      48 => l10n.lvlTitle48,
      49 => l10n.lvlTitle49,
      50 => l10n.lvlTitle50,
      51 => l10n.lvlTitle51,
      52 => l10n.lvlTitle52,
      53 => l10n.lvlTitle53,
      54 => l10n.lvlTitle54,
      55 => l10n.lvlTitle55,
      56 => l10n.lvlTitle56,
      57 => l10n.lvlTitle57,
      58 => l10n.lvlTitle58,
      59 => l10n.lvlTitle59,
      60 => l10n.lvlTitle60,
      61 => l10n.lvlTitle61,
      62 => l10n.lvlTitle62,
      63 => l10n.lvlTitle63,
      64 => l10n.lvlTitle64,
      65 => l10n.lvlTitle65,
      66 => l10n.lvlTitle66,
      67 => l10n.lvlTitle67,
      68 => l10n.lvlTitle68,
      69 => l10n.lvlTitle69,
      70 => l10n.lvlTitle70,
      71 => l10n.lvlTitle71,
      72 => l10n.lvlTitle72,
      73 => l10n.lvlTitle73,
      74 => l10n.lvlTitle74,
      75 => l10n.lvlTitle75,
      76 => l10n.lvlTitle76,
      77 => l10n.lvlTitle77,
      78 => l10n.lvlTitle78,
      79 => l10n.lvlTitle79,
      80 => l10n.lvlTitle80,
      81 => l10n.lvlTitle81,
      82 => l10n.lvlTitle82,
      83 => l10n.lvlTitle83,
      84 => l10n.lvlTitle84,
      85 => l10n.lvlTitle85,
      86 => l10n.lvlTitle86,
      87 => l10n.lvlTitle87,
      88 => l10n.lvlTitle88,
      89 => l10n.lvlTitle89,
      90 => l10n.lvlTitle90,
      91 => l10n.lvlTitle91,
      92 => l10n.lvlTitle92,
      93 => l10n.lvlTitle93,
      94 => l10n.lvlTitle94,
      95 => l10n.lvlTitle95,
      96 => l10n.lvlTitle96,
      97 => l10n.lvlTitle97,
      98 => l10n.lvlTitle98,
      99 => l10n.lvlTitle99,
      100 => l10n.lvlTitle100,
      _ => level.title,
    };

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
            child: _PressScale(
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
                          _levelTitle(AppLocalizations.of(context)!, level),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isUnlocked
                                ? AppColors.textOnDark
                                : AppColors.textLight,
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
    final l10n = AppLocalizations.of(context)!;
    // Waifu oscura (p. ej. Rei, luminancia baja): aclara el tinte para que
    // el "PLAY" oscuro del nodo actual y el número desbloqueado conserven
    // contraste sin recurrir a aros. Las demás waifus no cambian.
    final brightColor = color.computeLuminance() < 0.30
        ? Color.lerp(color, AppColors.primaryLight, 0.30) ?? color
        : color;

    Widget circle;

    if (isComplete) {
      // ── Completed: show waifu background image with checkmark badge ──
      circle = Stack(
        alignment: Alignment.center,
        children: [
          // Circle with background image
          ClipOval(
            child: SizedBox(
              width: size,
              height: size,
              child: Image.asset(
                _waifuBgPreview(waifuId),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.5),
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
          // Checkmark badge (bottom-right)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: size * 0.38,
              height: size * 0.38,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                color: AppColors.bgDark,
                size: size * 0.22,
              ),
            ),
          ),
        ],
      );
    } else if (isCurrent) {
      // ── Current: solid "PLAY" pulsing button ──
      // Con movimiento reducido el nodo queda estático (sin repeat).
      final reduceMotion = MediaQuery.of(context).disableAnimations;
      final currentCircle = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: brightColor),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.play_arrow_rounded,
              color: AppColors.bgDark,
              size: size * 0.38,
            ),
            Text(
              l10n.playAction,
              style: TextStyle(
                color: AppColors.bgDark,
                fontWeight: FontWeight.w900,
                fontSize: size * 0.17,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      );
      // Pulso único del nodo actual: solo hay un nodo current a la
      // vez (1 controlador, escala de un círculo). Coste despreciable.
      // Con movimiento reducido se muestra la versión estática.
      circle = reduceMotion
          ? currentCircle
          : currentCircle
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(
                  begin: const Offset(1, 1),
                  end: const Offset(1.06, 1.06),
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
          color: Color.lerp(AppColors.surfaceRaised, color, 0.16),
        ),
        child: Center(
          child: Text(
            '$levelId',
            style: TextStyle(
              color: brightColor,
              fontWeight: FontWeight.bold,
              fontSize: size * 0.32,
            ),
          ),
        ),
      );
    } else {
      // ── Locked: flat muted surface ──
      circle = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface,
        ),
        child: Center(
          child: Icon(
            Icons.lock_rounded,
            color: AppColors.textLight,
            size: size * 0.38,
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
              decoration: const BoxDecoration(
                color: AppColors.surfaceRaised,
                shape: BoxShape.circle,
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
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
      ),
      child: Column(
        children: [
          Text('🎉', style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 8),
          Text(
            l10n.allWaifusConquered,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              color: AppColors.gold,
              fontSize: 20,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.trueChampion,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Feedback de pulsación mínimo para nodos tappables: escala a 0.98
/// mientras se pulsa (AnimatedScale implícito, sin controladores que
/// disponer). Si [onTap] es null devuelve [child] sin envolver.
class _PressScale extends StatefulWidget {
  final VoidCallback? onTap;
  final Widget child;

  const _PressScale({required this.child, this.onTap});

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 150),
          child: widget.child,
        ),
      ),
    );
  }
}

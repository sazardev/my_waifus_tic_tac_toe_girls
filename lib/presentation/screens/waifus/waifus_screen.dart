import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/domain/entities/progress_state.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';
import 'package:my_waifu_playground/presentation/providers/waifu_chat_provider.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

class WaifusScreen extends ConsumerWidget {
  const WaifusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(progressProvider);
    final isTabletDevice = isTablet(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: SafeArea(
          child: Column(
            children: [
              _Header(isTablet: isTabletDevice),
              Expanded(
                child: progressAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                  error: (e, _) => Center(
                    child: Text(
                      'Error: $e',
                      style: GoogleFonts.nunito(color: Colors.white70),
                    ),
                  ),
                  data: (progress) =>
                      _WaifuList(progress: progress, isTablet: isTabletDevice),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final bool isTablet;
  const _Header({required this.isTablet});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
            ),
            onPressed: () => context.pop(),
          ),
          const SizedBox(width: 4),
          Text(
            '♡ My Waifus',
            style: GoogleFonts.pacifico(
              color: AppColors.primary,
              fontSize: isTablet ? 26 : 22,
            ),
          ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.15, end: 0),
          const Spacer(),
          _FloatingHeart(),
        ],
      ),
    );
  }
}

class _FloatingHeart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text('💕', style: const TextStyle(fontSize: 26))
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scale(
          begin: const Offset(0.9, 0.9),
          end: const Offset(1.1, 1.1),
          duration: 1200.ms,
        );
  }
}

// ── Waifu List ────────────────────────────────────────────────────────────────

class _WaifuList extends StatelessWidget {
  final ProgressState progress;
  final bool isTablet;

  const _WaifuList({required this.progress, required this.isTablet});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      itemCount: allWaifus.length,
      itemBuilder: (ctx, i) {
        final waifu = allWaifus[i];
        // A waifu is "met" once the player reaches her chapter's first level
        final sectionFirstLevel = i * 10 + 1;
        final isMet = progress.highestUnlockedLevel >= sectionFirstLevel;

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _WaifuCard(waifu: waifu, isMet: isMet, index: i)
              .animate()
              .fadeIn(
                duration: 400.ms,
                delay: Duration(milliseconds: i * 80),
              )
              .slideY(begin: 0.1, end: 0),
        );
      },
    );
  }
}

// ── Waifu Card ────────────────────────────────────────────────────────────────

class _WaifuCard extends ConsumerWidget {
  final WaifuModel waifu;
  final bool isMet;
  final int index;

  const _WaifuCard({
    required this.waifu,
    required this.isMet,
    required this.index,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatAsync = ref.watch(waifuChatProvider(waifu.id));
    final msgCount = chatAsync.value?.messages.length ?? 0;

    return GestureDetector(
      onTap: isMet ? () => context.push('/waifu/${waifu.id}') : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: const Color(0xCC1A0A15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isMet ? waifu.primaryColor.withAlpha(90) : Colors.white12,
            width: 1.5,
          ),
          boxShadow: isMet
              ? [
                  BoxShadow(
                    color: waifu.primaryColor.withAlpha(40),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Subtle gradient accent on left edge
              if (isMet)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 4,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [waifu.primaryColor, waifu.accentColor],
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Row(
                  children: [
                    // Portrait or locked silhouette
                    _PortraitArea(waifu: waifu, isMet: isMet),
                    const SizedBox(width: 16),
                    // Info
                    Expanded(
                      child: _CardInfo(
                        waifu: waifu,
                        isMet: isMet,
                        msgCount: msgCount,
                      ),
                    ),
                    // Arrow
                    if (isMet)
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: waifu.primaryColor.withAlpha(160),
                      )
                    else
                      const Icon(
                        Icons.lock_rounded,
                        size: 18,
                        color: Colors.white24,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Portrait Area ─────────────────────────────────────────────────────────────

class _PortraitArea extends StatelessWidget {
  final WaifuModel waifu;
  final bool isMet;

  const _PortraitArea({required this.waifu, required this.isMet});

  @override
  Widget build(BuildContext context) {
    if (!isMet) {
      return Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withAlpha(8),
          border: Border.all(color: Colors.white12, width: 2),
        ),
        child: const Icon(Icons.lock_outline, color: Colors.white24, size: 28),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        WaifuPortrait(waifu: waifu, size: 72, glowing: true),
        // Emoji badge
        Positioned(
          bottom: -4,
          right: -4,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFF1A0A15),
              shape: BoxShape.circle,
              border: Border.all(
                color: waifu.primaryColor.withAlpha(120),
                width: 1.5,
              ),
            ),
            child: Center(
              child: Text(waifu.emoji, style: const TextStyle(fontSize: 14)),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Card Info ─────────────────────────────────────────────────────────────────

class _CardInfo extends StatelessWidget {
  final WaifuModel waifu;
  final bool isMet;
  final int msgCount;

  const _CardInfo({
    required this.waifu,
    required this.isMet,
    required this.msgCount,
  });

  @override
  Widget build(BuildContext context) {
    if (!isMet) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '??? ???',
            style: GoogleFonts.pacifico(color: Colors.white24, fontSize: 18),
          ),
          const SizedBox(height: 4),
          Text(
            'Complete more levels to meet her',
            style: GoogleFonts.nunito(color: Colors.white24, fontSize: 12),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                waifu.name,
                style: GoogleFonts.pacifico(color: Colors.white, fontSize: 18),
              ),
            ),
            _PersonalityBadge(
              personality: waifu.personality,
              color: waifu.primaryColor,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          waifu.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.nunito(
            color: Colors.white60,
            fontSize: 12,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        _QuickActions(waifu: waifu, msgCount: msgCount),
      ],
    );
  }
}

// ── Personality Badge ─────────────────────────────────────────────────────────

class _PersonalityBadge extends StatelessWidget {
  final WaifuPersonality personality;
  final Color color;

  const _PersonalityBadge({required this.personality, required this.color});

  String get _label => switch (personality) {
    WaifuPersonality.shy => 'Shy',
    WaifuPersonality.tsundere => 'Tsundere',
    WaifuPersonality.flirty => 'Flirty',
    WaifuPersonality.cheerful => 'Cheerful',
    WaifuPersonality.mysterious => 'Mysterious',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(
        _label,
        style: GoogleFonts.nunito(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ── Quick Actions ─────────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  final WaifuModel waifu;
  final int msgCount;

  const _QuickActions({required this.waifu, required this.msgCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ActionChip(
          icon: Icons.person_outline_rounded,
          label: 'Profile',
          color: waifu.primaryColor,
          onTap: () => context.push('/waifu/${waifu.id}'),
        ),
        const SizedBox(width: 6),
        _ActionChip(
          icon: Icons.chat_bubble_outline_rounded,
          label: msgCount > 0 ? '$msgCount msgs' : 'Chat',
          color: waifu.accentColor,
          onTap: () => context.push('/waifu/${waifu.id}/chat'),
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withAlpha(70)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.nunito(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

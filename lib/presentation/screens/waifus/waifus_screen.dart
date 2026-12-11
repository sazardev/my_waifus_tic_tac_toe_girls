import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/domain/entities/progress_state.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/presentation/widgets/app_surface.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

class WaifusScreen extends ConsumerWidget {
  const WaifusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final progressAsync = ref.watch(progressProvider);
    final isTabletDevice = isTablet(context);

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              _Header(isTablet: isTabletDevice, l10n: l10n),
              Expanded(
                child: progressAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                  error: (e, _) => Center(
                    child: Text(
                      l10n.errorWith(e.toString()),
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  data: (progress) => _WaifuList(
                    progress: progress,
                    isTablet: isTabletDevice,
                    l10n: l10n,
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

// ── Header ────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final bool isTablet;
  final AppLocalizations l10n;
  const _Header({required this.isTablet, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textOnDark,
            ),
            onPressed: () => context.pop(),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '♡ ${l10n.myWaifus}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                color: AppColors.textOnDark,
                fontSize: isTablet ? 26 : 22,
              ),
            ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.15, end: 0),
          ),
          _FloatingHeart(),
        ],
      ),
    );
  }
}

class _FloatingHeart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Estático: un repeat perpetuo repintaba cada frame aunque la
    // pantalla estuviera en reposo.
    return const Text('💕', style: TextStyle(fontSize: 26));
  }
}

// ── Waifu List ────────────────────────────────────────────────────────────────

class _WaifuList extends StatelessWidget {
  final ProgressState progress;
  final bool isTablet;
  final AppLocalizations l10n;

  const _WaifuList({
    required this.progress,
    required this.isTablet,
    required this.l10n,
  });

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
          child: _WaifuCard(waifu: waifu, isMet: isMet, l10n: l10n),
        );
      },
    );
  }
}

// ── Waifu Card ────────────────────────────────────────────────────────────────

class _WaifuCard extends ConsumerWidget {
  final WaifuModel waifu;
  final bool isMet;
  final AppLocalizations l10n;

  const _WaifuCard({
    required this.waifu,
    required this.isMet,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _PressScale(
      onTap: isMet ? () => context.push('/waifu/${waifu.id}') : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppColors.radiusLg),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppColors.radiusLg),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Row(
              children: [
                // Portrait or locked silhouette
                _PortraitArea(waifu: waifu, isMet: isMet),
                const SizedBox(width: 16),
                // Info
                Expanded(
                  child: _CardInfo(waifu: waifu, isMet: isMet, l10n: l10n),
                ),
                // Arrow
                if (isMet)
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: waifu.primaryColor.withValues(alpha: 0.7),
                  )
                else
                  const Icon(
                    Icons.lock_rounded,
                    size: 18,
                    color: AppColors.locked,
                  ),
              ],
            ),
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
          color: AppColors.surfaceRaised,
        ),
        child: const Icon(
          Icons.lock_outline,
          color: AppColors.locked,
          size: 28,
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        WaifuPortrait(waifu: waifu, size: 72),
        // Emoji badge
        Positioned(
          bottom: -4,
          right: -4,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.bgDark,
              shape: BoxShape.circle,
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
  final AppLocalizations l10n;

  const _CardInfo({
    required this.waifu,
    required this.isMet,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    if (!isMet) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.unknownWaifu,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              color: AppColors.textLight,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.completeMoreLevels,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textLight,
              fontSize: 12,
            ),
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
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textOnDark,
                  fontSize: 18,
                ),
              ),
            ),
            _PersonalityBadge(
              personality: waifu.personality,
              color: waifu.primaryColor,
              l10n: l10n,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          waifu.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        _QuickActions(waifu: waifu, l10n: l10n),
      ],
    );
  }
}

// ── Personality Badge ─────────────────────────────────────────────────────────

class _PersonalityBadge extends StatelessWidget {
  final WaifuPersonality personality;
  final Color color;
  final AppLocalizations l10n;

  const _PersonalityBadge({
    required this.personality,
    required this.color,
    required this.l10n,
  });

  String _labelFor(AppLocalizations l10n) => switch (personality) {
    WaifuPersonality.shy => l10n.waifus_personalityShy,
    WaifuPersonality.tsundere => l10n.waifus_personalityTsundere,
    WaifuPersonality.flirty => l10n.waifus_personalityFlirty,
    WaifuPersonality.cheerful => l10n.waifus_personalityCheerful,
    WaifuPersonality.mysterious => l10n.waifus_personalityMysterious,
  };

  @override
  Widget build(BuildContext context) {
    return PillTag(label: _labelFor(l10n), color: color, fontSize: 10);
  }
}

// ── Quick Actions ─────────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  final WaifuModel waifu;
  final AppLocalizations l10n;

  const _QuickActions({required this.waifu, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ActionChip(
          icon: Icons.person_outline_rounded,
          label: l10n.waifus_profile,
          color: waifu.primaryColor,
          onTap: () => context.push('/waifu/${waifu.id}'),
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
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Center(
            child: PillTag(
              label: label,
              icon: icon,
              color: color,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }
}

/// Feedback de pulsación mínimo para tarjetas tappables: escala a 0.98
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

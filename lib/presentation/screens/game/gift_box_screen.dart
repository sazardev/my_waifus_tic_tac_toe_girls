import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/services/sound_service.dart';
import 'package:my_waifu_playground/domain/entities/store_item_model.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/presentation/widgets/kawaii_button.dart';

// ─── Route data ──────────────────────────────────────────────────────────────

class GiftRouteData {
  final GalleryItem item;
  final WaifuModel waifu;
  const GiftRouteData({required this.item, required this.waifu});
}

// ─── Screen ──────────────────────────────────────────────────────────────────

/// Apertura de regalo: tocar la caja 5 veces.
class GiftBoxScreen extends ConsumerStatefulWidget {
  final GalleryItem item;
  final WaifuModel waifu;

  const GiftBoxScreen({super.key, required this.item, required this.waifu});

  @override
  ConsumerState<GiftBoxScreen> createState() => _GiftBoxScreenState();
}

class _GiftBoxScreenState extends ConsumerState<GiftBoxScreen>
    with TickerProviderStateMixin {
  static const int _totalTaps = 5;

  int _taps = 0;
  bool _revealed = false;

  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;
  late AnimationController _disappearCtrl;
  late AnimationController _particleCtrl;
  final List<_Particle> _particles = [];
  late AnimationController _revealCtrl;

  @override
  void initState() {
    super.initState();

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _shakeAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -6.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 4.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 4.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));

    _disappearCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    _particleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    _revealCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );

    final rng = math.Random();
    for (int i = 0; i < 22; i++) {
      final angle = (i / 22) * 2 * math.pi + rng.nextDouble() * 0.35;
      _particles.add(
        _Particle(
          angle: angle,
          distance: 105 + rng.nextDouble() * 95,
          size: 4 + rng.nextDouble() * 5,
          colorIndex: i % 3,
        ),
      );
    }
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    _disappearCtrl.dispose();
    _particleCtrl.dispose();
    _revealCtrl.dispose();
    super.dispose();
  }

  void _onTapBox() {
    if (_revealed || _taps >= _totalTaps) return;
    ref.read(soundProvider).play(SoundEffect.tap);
    AppHaptics.light();

    setState(() => _taps++);
    _shakeCtrl.forward(from: 0);

    if (_taps >= _totalTaps) _triggerReveal();
  }

  Future<void> _triggerReveal() async {
    ref.read(soundProvider).play(SoundEffect.win);
    AppHaptics.heavy();

    await Future.delayed(const Duration(milliseconds: 90));
    if (!mounted) return;
    await _disappearCtrl.forward();

    if (!mounted) return;
    setState(() => _revealed = true);
    _particleCtrl.forward();

    await Future.delayed(const Duration(milliseconds: 260));
    if (!mounted) return;
    _revealCtrl.forward();
  }

  // ─── Download / Share helpers ─────────────────────────────────────────────

  Future<void> _saveImage(AppLocalizations l10n) async {
    try {
      bool hasAccess = await Gal.hasPermission();
      if (!hasAccess && mounted) {
        final ok =
            await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(l10n.galleryPermissionTitle),
                content: Text(l10n.galleryPermissionBody),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(l10n.cancel),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(l10n.allow),
                  ),
                ],
              ),
            ) ??
            false;
        if (!ok) return;
        hasAccess = await Gal.requestPermission();
      }
      if (!hasAccess || !mounted) return;

      final bytes = await rootBundle.load(widget.item.assetPath);
      await Gal.putImageBytes(bytes.buffer.asUint8List());
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.savedToGallery)));
      }
    } on GalException catch (e) {
      if (mounted) {
        final msg = e.type == GalExceptionType.permissionDenied
            ? l10n.galleryAccessDenied
            : l10n.errorSaving(e.type.message);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.danger),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.errorSaving('$e')),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  Future<void> _shareImage(AppLocalizations l10n) async {
    try {
      final bytes = await rootBundle.load(widget.item.assetPath);
      final dir = await getTemporaryDirectory();
      final fileName = widget.item.assetPath.split('/').last;
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes.buffer.asUint8List());
      await Share.shareXFiles([
        XFile(file.path),
      ], text: l10n.gift_shareUnlocked(widget.waifu.name, widget.waifu.emoji));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.errorSharing('$e')),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.waifu.primaryColor;

    return Scaffold(
      body: AnimatedBackground(
        waifu: widget.waifu,
        child: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 32),

                    Text(
                      l10n.giftTitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        color: AppColors.textOnDark,
                      ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(duration: 450.ms),

                    const SizedBox(height: 8),

                    Text(
                      l10n.giftSubtitle(widget.waifu.name),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 200.ms, duration: 450.ms),

                    const SizedBox(height: 44),

                    if (!_revealed)
                      _buildGiftBox(l10n, color)
                    else
                      _buildRevealedImage(l10n, color),

                    const SizedBox(height: 36),

                    if (_revealed)
                      Column(
                        children: [
                          Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _ActionIconButton(
                                    icon: Icons.download_rounded,
                                    label: l10n.save,
                                    onTap: () => _saveImage(l10n),
                                  ),
                                  const SizedBox(width: 24),
                                  _ActionIconButton(
                                    icon: Icons.share_rounded,
                                    label: l10n.share,
                                    onTap: () => _shareImage(l10n),
                                  ),
                                ],
                              )
                              .animate()
                              .fadeIn(delay: 500.ms, duration: 400.ms)
                              .slideY(begin: 0.15, end: 0),

                          const SizedBox(height: 24),

                          SizedBox(
                                width: double.infinity,
                                child: KawaiiButton(
                                  label: l10n.continueAction,
                                  icon: Icons.arrow_forward_rounded,
                                  color: color,
                                  onTap: () {
                                    ref
                                        .read(soundProvider)
                                        .play(SoundEffect.navigate);
                                    context.go('/menu');
                                  },
                                ),
                              )
                              .animate()
                              .fadeIn(delay: 650.ms, duration: 400.ms)
                              .slideY(begin: 0.15, end: 0),
                        ],
                      ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _hintText(AppLocalizations l10n) {
    if (_taps == 0) return l10n.giftTapHint;
    if (_taps < 3) return l10n.giftKeepGoing;
    if (_taps < _totalTaps) return l10n.giftAlmostThere;
    return l10n.giftOpening;
  }

  // ─── Gift box ─────────────────────────────────────────────────────────────

  Widget _buildGiftBox(AppLocalizations l10n, Color color) {
    final progress = _taps / _totalTaps;
    // Con movimiento reducido la caja queda estática (sin respiración).
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Column(
      children: [
        // Progreso: puntos sobrios que se rellenan al tocar.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_totalTaps, (i) {
            final filled = i < _taps;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: filled ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: filled ? color : Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(999),
              ),
            );
          }),
        ),

        const SizedBox(height: 30),

        AnimatedBuilder(
          animation: _shakeAnim,
          builder: (_, child) => Transform.translate(
            offset: Offset(_shakeAnim.value, 0),
            child: Transform.rotate(
              angle: _shakeAnim.value * 0.004,
              child: child,
            ),
          ),
          child: ScaleTransition(
            scale: Tween(begin: 1.0, end: 0.55).animate(
              CurvedAnimation(parent: _disappearCtrl, curve: Curves.easeIn),
            ),
            child: FadeTransition(
              opacity: Tween(begin: 1.0, end: 0.0).animate(
                CurvedAnimation(parent: _disappearCtrl, curve: Curves.easeIn),
              ),
              child: Semantics(
                button: true,
                label: l10n.gift_openBoxSemantics,
                child: GestureDetector(
                  onTap: _onTapBox,
                  child: reduceMotion
                      ? _GiftBoxPainter(color: color, openProgress: progress)
                      : _GiftBoxPainter(color: color, openProgress: progress)
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .scale(
                              begin: const Offset(1, 1),
                              end: const Offset(1.02, 1.02),
                              duration: const Duration(milliseconds: 2400),
                              curve: Curves.easeInOut,
                            ),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 26),

        Text(
          _hintText(l10n),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ).animate(key: ValueKey('hint_$_taps')).fadeIn(duration: 250.ms),
      ],
    );
  }

  // ─── Revealed image ───────────────────────────────────────────────────────

  Widget _buildRevealedImage(AppLocalizations l10n, Color color) {
    final particleColors = [color, AppColors.gold, Colors.white];

    return Stack(
      alignment: Alignment.center,
      children: [
        ..._particles.map((p) {
          return AnimatedBuilder(
            animation: _particleCtrl,
            builder: (_, _) {
              final t = Curves.easeOutCubic.transform(_particleCtrl.value);
              final dist = p.distance * t;
              final opacity = (1.0 - t).clamp(0.0, 1.0);
              return Transform.translate(
                offset: Offset(
                  math.cos(p.angle) * dist,
                  math.sin(p.angle) * dist + t * t * 26,
                ),
                child: Opacity(
                  opacity: opacity,
                  child: Container(
                    width: p.size,
                    height: p.size,
                    decoration: BoxDecoration(
                      color: particleColors[p.colorIndex],
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              );
            },
          );
        }),

        ScaleTransition(
          scale: Tween(begin: 0.92, end: 1.0).animate(
            CurvedAnimation(parent: _revealCtrl, curve: Curves.easeOutCubic),
          ),
          child: FadeTransition(
            opacity: _revealCtrl,
            child: Column(
              children: [
                Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.newImageUnlocked,
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    )
                    .animate()
                    .fadeIn(delay: 350.ms, duration: 350.ms)
                    .slideY(begin: 0.15, end: 0),

                const SizedBox(height: 20),

                Container(
                  width: 252,
                  height: 312,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppColors.radiusXl),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppColors.radiusLg),
                    child: Image.asset(
                      widget.item.assetPath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: color.withValues(alpha: 0.16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              widget.waifu.emoji,
                              style: const TextStyle(fontSize: 56),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              widget.waifu.name,
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.textOnDark,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                Text(
                  l10n.unlockedImageOf(widget.waifu.name),
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Gift box drawing ─────────────────────────────────────────────────────────

/// Caja de regalo plana: cuerpo sólido, tapa que se levanta y se ladea
/// con el progreso, lazo en línea y destellos discretos.
class _GiftBoxPainter extends StatelessWidget {
  final Color color;
  final double openProgress;

  const _GiftBoxPainter({required this.color, required this.openProgress});

  @override
  Widget build(BuildContext context) {
    final lidLift = openProgress * 26;
    final lidTilt = -0.10 * openProgress;
    final bodyColor = Color.lerp(color, Colors.white, 0.04)!;
    final lidColor = Color.lerp(color, Colors.white, 0.16)!;
    final ribbonColor = Colors.white.withValues(alpha: 0.9);

    return SizedBox(
      width: 210,
      height: 220,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Halo plano tras la caja (sin gradiente).
          Positioned(
            bottom: 8,
            child: Container(
              width: 252,
              height: 252,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.07 + openProgress * 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // Sombra elíptica en el suelo.
          Positioned(
            bottom: 0,
            child: Container(
              width: 156,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),

          // ── Cuerpo ──────────────────────────────────────────────────
          Positioned(
            bottom: 8,
            child: Container(
              width: 168,
              height: 104,
              decoration: BoxDecoration(
                color: bodyColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  topRight: Radius.circular(6),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Center(
                child: Container(
                  width: 26,
                  height: double.infinity,
                  color: ribbonColor,
                ),
              ),
            ),
          ),

          // ── Tapa + lazo (suben y se ladean juntos) ─────────────────
          Positioned(
            bottom: 106 + lidLift,
            child: Transform.rotate(
              angle: lidTilt,
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: 182,
                height: 86,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    // Tapa
                    Positioned(
                      bottom: 0,
                      child: Container(
                        width: 182,
                        height: 38,
                        decoration: BoxDecoration(
                          color: lidColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Container(
                            width: 26,
                            height: double.infinity,
                            color: ribbonColor,
                          ),
                        ),
                      ),
                    ),
                    // Lazo
                    Positioned(bottom: 30, child: _Bow(ribbonColor)),
                  ],
                ),
              ),
            ),
          ),

          // ── Destellos ───────────────────────────────────────────────
          ..._buildSparkles(openProgress),
        ],
      ),
    );
  }

  List<Widget> _buildSparkles(double progress) {
    if (progress <= 0) return const [];
    final spots = [
      const Offset(16, 120),
      const Offset(168, 104),
      const Offset(30, 62),
      const Offset(158, 52),
    ];
    return spots.map((pos) {
      return Positioned(
        left: pos.dx,
        top: pos.dy,
        child: Opacity(
          opacity: progress.clamp(0.0, 1.0),
          child: Icon(
            Icons.auto_awesome_rounded,
            size: 12 + progress * 5,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ),
      );
    }).toList();
  }
}

/// Lazo minimalista: dos bucles en línea blanca y nudo central.
class _Bow extends StatelessWidget {
  final Color color;

  const _Bow(this.color);

  @override
  Widget build(BuildContext context) {
    final loop = Container(
      width: 42,
      height: 28,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: 6),
      ),
    );

    return SizedBox(
      width: 92,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 2,
            top: 2,
            child: Transform.rotate(angle: -0.32, child: loop),
          ),
          Positioned(
            right: 2,
            top: 2,
            child: Transform.rotate(angle: 0.32, child: loop),
          ),
          Positioned(
            left: 14,
            bottom: 0,
            child: Transform.rotate(
              angle: 0.45,
              child: Container(
                width: 22,
                height: 13,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          Positioned(
            right: 14,
            bottom: 0,
            child: Transform.rotate(
              angle: -0.45,
              child: Container(
                width: 22,
                height: 13,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }
}

// ─── Particle data ────────────────────────────────────────────────────────────

class _Particle {
  final double angle;
  final double distance;
  final double size;
  final int colorIndex;
  const _Particle({
    required this.angle,
    required this.distance,
    required this.size,
    required this.colorIndex,
  });
}

// ─── Action icon button ───────────────────────────────────────────────────────

class _ActionIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionIconButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.textSecondary, size: 22),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

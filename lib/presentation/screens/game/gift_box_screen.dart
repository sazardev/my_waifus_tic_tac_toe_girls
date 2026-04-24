import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:my_waifu_playground/core/services/sound_service.dart';
import 'package:my_waifu_playground/domain/entities/store_item_model.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/presentation/widgets/kawaii_button.dart';

// ─── Route data ──────────────────────────────────────────────────────────────

class GiftRouteData {
  final GalleryItem item;
  final WaifuModel waifu;
  const GiftRouteData({required this.item, required this.waifu});
}

// ─── Screen ──────────────────────────────────────────────────────────────────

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

  // Shake controller — re-triggered every tap
  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;

  // Disappear controller — box scales out on final tap
  late AnimationController _disappearCtrl;

  // Particle burst controller
  late AnimationController _particleCtrl;
  final List<_Particle> _particles = [];

  // Image reveal controller
  late AnimationController _revealCtrl;

  @override
  void initState() {
    super.initState();

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _shakeAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: -8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 6.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));

    _disappearCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _particleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _revealCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    // Generate particles
    final rng = math.Random();
    const emojis = ['🌸', '✨', '💖', '🎀', '⭐', '💫', '🌟', '🎊', '💝', '🌺'];
    for (int i = 0; i < 14; i++) {
      final angle = (i / 14) * 2 * math.pi + rng.nextDouble() * 0.4;
      _particles.add(
        _Particle(
          emoji: emojis[i % emojis.length],
          angle: angle,
          distance: 120 + rng.nextDouble() * 100,
          size: 18 + rng.nextDouble() * 16,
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
    if (_revealed) return;
    ref.read(soundProvider).play(SoundEffect.tap);
    HapticFeedback.lightImpact();

    setState(() => _taps++);
    _shakeCtrl.forward(from: 0);

    if (_taps >= _totalTaps) {
      _triggerReveal();
    }
  }

  void _triggerReveal() async {
    ref.read(soundProvider).play(SoundEffect.win);
    HapticFeedback.heavyImpact();

    // Slight delay then start disappear
    await Future.delayed(const Duration(milliseconds: 80));
    if (!mounted) return;
    await _disappearCtrl.forward();

    if (!mounted) return;
    setState(() => _revealed = true);
    _particleCtrl.forward();

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _revealCtrl.forward();
  }

  // ─── Download / Share helpers ─────────────────────────────────────────────

  Future<void> _saveImage() async {
    try {
      bool hasAccess = await Gal.hasAccess();
      if (!hasAccess && mounted) {
        final ok =
            await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: const Color(0xFF2A1A3E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: Text(
                  '🖼️ Gallery Permission',
                  style: GoogleFonts.nunito(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: Text(
                  'To save this image to your gallery, the app needs permission to write to your photos.',
                  style: GoogleFonts.nunito(color: Colors.white70),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.nunito(color: Colors.white54),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.waifu.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(
                      'Allow',
                      style: GoogleFonts.nunito(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ) ??
            false;
        if (!ok) return;
        hasAccess = await Gal.requestAccess();
      }
      if (!hasAccess || !mounted) return;

      final bytes = await rootBundle.load(widget.item.assetPath);
      await Gal.putImageBytes(bytes.buffer.asUint8List());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved to gallery! 🖼️', style: GoogleFonts.nunito()),
            backgroundColor: Colors.green.withAlpha(200),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } on GalException catch (e) {
      if (mounted) {
        final msg = e.type == GalExceptionType.accessDenied
            ? 'Gallery access denied. Please allow it in Settings.'
            : 'Error saving: ${e.type.message}';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg, style: GoogleFonts.nunito()),
            backgroundColor: Colors.red.withAlpha(200),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _shareImage() async {
    try {
      final bytes = await rootBundle.load(widget.item.assetPath);
      final dir = await getTemporaryDirectory();
      final fileName = widget.item.assetPath.split('/').last;
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes.buffer.asUint8List());
      await Share.shareXFiles(
        [XFile(file.path)],
        text:
            'I just unlocked ${widget.waifu.name}\'s image in My Waifu Playground! ${widget.waifu.emoji}',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final color = widget.waifu.primaryColor;
    final accent = widget.waifu.accentColor;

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

                    // ── Header ──────────────────────────────────────────
                    Text(
                          '🎁 A Gift for You!',
                          style: GoogleFonts.pacifico(
                            fontSize: 30,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                color: color.withValues(alpha: 0.8),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        )
                        .animate()
                        .fadeIn(duration: 500.ms)
                        .shimmer(
                          color: color.withValues(alpha: 0.7),
                          duration: 2.seconds,
                          delay: 200.ms,
                        ),

                    const SizedBox(height: 8),

                    Text(
                      '${widget.waifu.name} ${widget.waifu.emoji} prepared something special for you~',
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        color: Colors.white70,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 300.ms, duration: 500.ms),

                    const SizedBox(height: 40),

                    // ── Gift box or revealed image ──────────────────────
                    if (!_revealed)
                      _buildGiftBox(color, accent)
                    else
                      _buildRevealedImage(color, accent),

                    const SizedBox(height: 40),

                    // ── Continue button (only after reveal) ────────────
                    if (_revealed)
                      Column(
                        children: [
                          // Action buttons row
                          Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _ActionIconButton(
                                    icon: Icons.download_rounded,
                                    label: 'Save',
                                    color: color,
                                    onTap: _saveImage,
                                  ),
                                  const SizedBox(width: 20),
                                  _ActionIconButton(
                                    icon: Icons.share_rounded,
                                    label: 'Share',
                                    color: color,
                                    onTap: _shareImage,
                                  ),
                                ],
                              )
                              .animate()
                              .fadeIn(delay: 600.ms, duration: 400.ms)
                              .slideY(begin: 0.2, end: 0),

                          const SizedBox(height: 24),

                          SizedBox(
                                width: double.infinity,
                                child: KawaiiButton(
                                  label: 'Continue to Map ♡',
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
                              .fadeIn(delay: 800.ms, duration: 400.ms)
                              .slideY(begin: 0.2, end: 0),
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

  // ─── Gift box widget ──────────────────────────────────────────────────────

  Widget _buildGiftBox(Color color, Color accent) {
    final progress = _taps / _totalTaps;

    String hintText;
    if (_taps == 0) {
      hintText = 'Tap the gift box to open it!';
    } else if (_taps < 3) {
      hintText = 'Keep going! ${_totalTaps - _taps} more taps~';
    } else if (_taps < _totalTaps) {
      hintText = 'Almost there~!! ${_totalTaps - _taps} more!! >///<';
    } else {
      hintText = 'Opening~!! ♡';
    }

    return Column(
      children: [
        // Tap progress hearts
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_totalTaps, (i) {
            final filled = i < _taps;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child:
                  Text(
                        filled ? '♥' : '♡',
                        style: TextStyle(
                          fontSize: 28,
                          color: filled ? color : Colors.white38,
                          shadows: filled
                              ? [
                                  Shadow(
                                    color: color.withValues(alpha: 0.8),
                                    blurRadius: 10,
                                  ),
                                ]
                              : null,
                        ),
                      )
                      .animate(key: ValueKey('heart_$i'))
                      .scale(
                        begin: filled
                            ? const Offset(1.3, 1.3)
                            : const Offset(1, 1),
                        end: const Offset(1, 1),
                        duration: 300.ms,
                        curve: Curves.elasticOut,
                      ),
            );
          }),
        ),

        const SizedBox(height: 24),

        // Gift box
        AnimatedBuilder(
          animation: _shakeAnim,
          builder: (_, child) => Transform.translate(
            offset: Offset(_shakeAnim.value, 0),
            child: child,
          ),
          child: ScaleTransition(
            scale: Tween(begin: 1.0, end: 0.0).animate(
              CurvedAnimation(parent: _disappearCtrl, curve: Curves.easeIn),
            ),
            child: GestureDetector(
              onTap: _onTapBox,
              child: _GiftBoxPainter(
                color: color,
                accent: accent,
                openProgress: progress,
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Hint text
        Text(
          hintText,
          style: GoogleFonts.nunito(
            fontSize: 15,
            color: Colors.white70,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ).animate(key: ValueKey('hint_$_taps')).fadeIn(duration: 300.ms),
      ],
    );
  }

  // ─── Revealed image widget ────────────────────────────────────────────────

  Widget _buildRevealedImage(Color color, Color accent) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Particle burst
        ..._particles.map((p) {
          return AnimatedBuilder(
            animation: _particleCtrl,
            builder: (_, __) {
              final t = Curves.easeOut.transform(_particleCtrl.value);
              final dist = p.distance * t;
              final opacity = (1.0 - t).clamp(0.0, 1.0);
              return Transform.translate(
                offset: Offset(
                  math.cos(p.angle) * dist,
                  math.sin(p.angle) * dist,
                ),
                child: Opacity(
                  opacity: opacity,
                  child: Text(p.emoji, style: TextStyle(fontSize: p.size)),
                ),
              );
            },
          );
        }),

        // Image card
        ScaleTransition(
          scale: CurvedAnimation(parent: _revealCtrl, curve: Curves.elasticOut),
          child: FadeTransition(
            opacity: _revealCtrl,
            child: Column(
              children: [
                // "New unlock" label
                Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            color.withValues(alpha: 0.8),
                            accent.withValues(alpha: 0.8),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.4),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Text(
                        '✨ New Image Unlocked!',
                        style: GoogleFonts.nunito(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    )
                    .animate()
                    .fadeIn(delay: 500.ms, duration: 400.ms)
                    .shimmer(color: Colors.white70, duration: 2.seconds),

                const SizedBox(height: 16),

                // Image
                Container(
                  width: 240,
                  height: 300,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.6),
                        blurRadius: 28,
                        spreadRadius: 4,
                      ),
                    ],
                    border: Border.all(
                      color: color.withValues(alpha: 0.8),
                      width: 3,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: Image.asset(
                      widget.item.assetPath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: color.withValues(alpha: 0.3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              widget.waifu.emoji,
                              style: const TextStyle(fontSize: 64),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.waifu.name,
                              style: GoogleFonts.pacifico(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Waifu name label
                Text(
                  '${widget.waifu.name}\'s new image~ ${widget.waifu.emoji}',
                  style: GoogleFonts.nunito(
                    color: Colors.white70,
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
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

// ─── Gift box painter widget ──────────────────────────────────────────────────

class _GiftBoxPainter extends StatelessWidget {
  final Color color;
  final Color accent;
  final double openProgress;

  const _GiftBoxPainter({
    required this.color,
    required this.accent,
    required this.openProgress,
  });

  @override
  Widget build(BuildContext context) {
    // lid lifts as openProgress increases
    final lidLift = openProgress * 20;
    final glow = color.withValues(alpha: 0.3 + openProgress * 0.4);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: glow,
            blurRadius: 30 + openProgress * 30,
            spreadRadius: 4,
          ),
        ],
      ),
      child: SizedBox(
        width: 200,
        height: 220,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // ── Box body ──────────────────────────────────────────────
            Positioned(
              bottom: 0,
              child: Container(
                width: 160,
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color, accent],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(60),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),

            // Vertical ribbon on body
            Positioned(
              bottom: 0,
              child: Container(
                width: 24,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ),

            // ── Lid ───────────────────────────────────────────────────
            Positioned(
              bottom: 96 + lidLift,
              child: Container(
                width: 172,
                height: 36,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accent.withValues(alpha: 0.9),
                      color.withValues(alpha: 0.9),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(40),
                      blurRadius: 6,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
              ),
            ),

            // Vertical ribbon on lid
            Positioned(
              bottom: 96 + lidLift,
              child: Container(
                width: 24,
                height: 36,
                color: Colors.white.withValues(alpha: 0.35),
              ),
            ),

            // ── Bow (sits on top of lid) ───────────────────────────────
            Positioned(
              bottom: 128 + lidLift,
              child: _BowShape(color: color, accent: accent),
            ),

            // Sparkle dots on body
            ..._buildSparkles(openProgress),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSparkles(double progress) {
    if (progress < 0.2) return [];
    final positions = [
      const Offset(20, 30),
      const Offset(130, 20),
      const Offset(40, 70),
      const Offset(110, 65),
    ];
    return positions.map((pos) {
      return Positioned(
        left: pos.dx,
        bottom: pos.dy,
        child: Opacity(
          opacity: (progress - 0.2).clamp(0.0, 1.0),
          child: Text('✨', style: TextStyle(fontSize: 12 + progress * 6)),
        ),
      );
    }).toList();
  }
}

// ─── Bow shape widget ─────────────────────────────────────────────────────────

class _BowShape extends StatelessWidget {
  final Color color;
  final Color accent;

  const _BowShape({required this.color, required this.accent});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 50,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Left loop
          Positioned(
            left: 0,
            top: 0,
            child: Transform.rotate(
              angle: -0.3,
              child: Container(
                width: 34,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          // Right loop
          Positioned(
            right: 0,
            top: 0,
            child: Transform.rotate(
              angle: 0.3,
              child: Container(
                width: 34,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          // Left tail
          Positioned(
            left: 4,
            bottom: 0,
            child: Transform.rotate(
              angle: 0.5,
              child: Container(
                width: 20,
                height: 16,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          // Right tail
          Positioned(
            right: 4,
            bottom: 0,
            child: Transform.rotate(
              angle: -0.5,
              child: Container(
                width: 20,
                height: 16,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          // Center knot
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Particle data ────────────────────────────────────────────────────────────

class _Particle {
  final String emoji;
  final double angle;
  final double distance;
  final double size;
  const _Particle({
    required this.emoji,
    required this.angle,
    required this.distance,
    required this.size,
  });
}

// ─── Action icon button ───────────────────────────────────────────────────────

class _ActionIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionIconButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 12),
              ],
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.nunito(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

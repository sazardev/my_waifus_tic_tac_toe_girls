import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/app_colors.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/store_items.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/waifus.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/store_item_model.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/progress_provider.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/store_provider.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/animated_background.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/coin_display.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/waifu_portrait.dart';

// ─────────────────────────────────────────────────────────────────────────────
// StoreScreen — top-level shell with Gallery | Backgrounds tabs
// ─────────────────────────────────────────────────────────────────────────────

class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({super.key});

  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coins = ref.watch(progressProvider).value?.coins ?? 0;

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              // ── Header ──────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.go('/menu'),
                      icon: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: AppColors.textOnDark,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '🛍️  Store',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.pacifico(
                          color: AppColors.primary,
                          fontSize: 24,
                        ),
                      ),
                    ),
                    CoinDisplay(coins: coins),
                  ],
                ),
              ),

              // ── Tab bar ─────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.primary.withAlpha(40),
                  ),
                  dividerColor: Colors.transparent,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: Colors.white54,
                  labelStyle: GoogleFonts.nunito(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                  tabs: const [
                    Tab(text: '📷  Gallery'),
                    Tab(text: '🖼️  Backgrounds'),
                  ],
                ),
              ),

              const SizedBox(height: 4),

              // ── Tab content ─────────────────────────────────────────────
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _GalleryTab(coins: coins),
                    _BackgroundsTab(coins: coins),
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

// ─────────────────────────────────────────────────────────────────────────────
// Gallery Tab
// ─────────────────────────────────────────────────────────────────────────────

class _GalleryTab extends ConsumerStatefulWidget {
  final int coins;
  const _GalleryTab({required this.coins});

  @override
  ConsumerState<_GalleryTab> createState() => _GalleryTabState();
}

class _GalleryTabState extends ConsumerState<_GalleryTab> {
  int _filterWaifuId = -1;

  @override
  void initState() {
    super.initState();
    // Proactively request gallery permission when the tab first opens.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _requestGalleryAccess(),
    );
  }

  Future<void> _requestGalleryAccess() async {
    final hasAccess = await Gal.hasAccess();
    if (!hasAccess && mounted) {
      await Gal.requestAccess();
    }
  }

  @override
  Widget build(BuildContext context) {
    final galleryAsync = ref.watch(galleryItemsProvider);
    final storeState = ref.watch(storeProvider).value;

    return galleryAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (e, _) => Center(
        child: Text('Error: $e', style: const TextStyle(color: Colors.white70)),
      ),
      data: (items) {
        final waifuIdsWithImages = items.map((i) => i.waifuId).toSet().toList()
          ..sort();

        final filtered = _filterWaifuId == -1
            ? items
            : items.where((i) => i.waifuId == _filterWaifuId).toList();

        if (items.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('📷', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text(
                  'No images available yet.',
                  style: GoogleFonts.nunito(color: Colors.white54),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            // Filter chips — only shown if more than one waifu has images
            if (waifuIdsWithImages.length > 1)
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _FilterChip(
                      label: 'All',
                      emoji: '💫',
                      color: AppColors.primary,
                      selected: _filterWaifuId == -1,
                      onTap: () => setState(() => _filterWaifuId = -1),
                    ),
                    ...waifuIdsWithImages.map((id) {
                      final w = allWaifus[id];
                      return _FilterChip(
                        label: w.name,
                        emoji: w.emoji,
                        color: w.primaryColor,
                        selected: _filterWaifuId == id,
                        onTap: () => setState(() => _filterWaifuId = id),
                      );
                    }),
                  ],
                ),
              ),

            // Grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.75,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final item = filtered[i];
                  final owned = storeState?.owns(item.purchaseKey) ?? false;
                  return _GalleryCard(
                        item: item,
                        owned: owned,
                        canAfford: widget.coins >= GalleryItem.price,
                      )
                      .animate()
                      .fadeIn(
                        delay: Duration(milliseconds: i * 40),
                        duration: const Duration(milliseconds: 300),
                      )
                      .scale(
                        begin: const Offset(0.92, 0.92),
                        end: const Offset(1, 1),
                      );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Gallery Card
// ─────────────────────────────────────────────────────────────────────────────

class _GalleryCard extends ConsumerWidget {
  final GalleryItem item;
  final bool owned;
  final bool canAfford;

  const _GalleryCard({
    required this.item,
    required this.owned,
    required this.canAfford,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waifu = allWaifus[item.waifuId];

    return GestureDetector(
      onTap: () => owned ? _openViewer(context) : _showBuyDialog(context, ref),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: owned
                ? waifu.primaryColor.withAlpha(180)
                : Colors.white.withAlpha(25),
            width: owned ? 2 : 1,
          ),
          boxShadow: owned
              ? [
                  BoxShadow(
                    color: waifu.primaryColor.withAlpha(70),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Actual image — blurred when not owned
              owned
                  ? Image.asset(item.assetPath, fit: BoxFit.cover)
                  : ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Image.asset(item.assetPath, fit: BoxFit.cover),
                    ),

              // Dark scrim on locked images
              if (!owned)
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withAlpha(50),
                        Colors.black.withAlpha(130),
                      ],
                    ),
                  ),
                ),

              // Lock icon (center)
              if (!owned)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(100),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_outline,
                      color: Colors.white70,
                      size: 24,
                    ),
                  ),
                ),

              // Price badge (bottom-left, not owned)
              if (!owned)
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: canAfford
                          ? const Color(0xFFFFD700).withAlpha(230)
                          : Colors.red.withAlpha(210),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(80),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🪙', style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 3),
                        Text(
                          '${GalleryItem.price}',
                          style: GoogleFonts.nunito(
                            color: Colors.black87,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Owned badge (bottom-right)
              if (owned)
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: waifu.primaryColor.withAlpha(210),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '♡ Saved',
                      style: GoogleFonts.nunito(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

              // View icon (top-right, owned)
              if (owned)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(110),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.zoom_in_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openViewer(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(230),
      builder: (_) => _ImageViewerDialog(item: item),
    );
  }

  void _showBuyDialog(BuildContext context, WidgetRef ref) {
    final waifu = allWaifus[item.waifuId];
    showDialog(
      context: context,
      builder: (ctx) => BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Dialog(
          backgroundColor: const Color(0xFF1E0F1A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${waifu.emoji} Unlock Image',
                  style: GoogleFonts.pacifico(
                    color: AppColors.primary,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 16),

                // Blurred preview
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 180,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ImageFiltered(
                          imageFilter: ui.ImageFilter.blur(
                            sigmaX: 14,
                            sigmaY: 14,
                          ),
                          child: Image.asset(item.assetPath, fit: BoxFit.cover),
                        ),
                        Container(color: Colors.black.withAlpha(60)),
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.lock,
                                color: Colors.white70,
                                size: 32,
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD700).withAlpha(230),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      '🪙',
                                      style: TextStyle(fontSize: 20),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${GalleryItem.price} coins',
                                      style: GoogleFonts.nunito(
                                        color: Colors.black87,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.nunito(color: Colors.white54),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: canAfford
                          ? ElevatedButton.icon(
                              icon: const Text(
                                '🪙',
                                style: TextStyle(fontSize: 16),
                              ),
                              label: Text(
                                'Buy',
                                style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: waifu.primaryColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              onPressed: () async {
                                Navigator.pop(ctx);
                                final success = await ref
                                    .read(storeProvider.notifier)
                                    .purchaseGalleryItem(item);
                                if (success && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          const Text('✨ '),
                                          Text(
                                            'Image unlocked!',
                                            style: GoogleFonts.nunito(),
                                          ),
                                        ],
                                      ),
                                      backgroundColor: waifu.primaryColor
                                          .withAlpha(200),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  );
                                }
                              },
                            )
                          : Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.red.withAlpha(40),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.redAccent.withAlpha(80),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '💸 No coins',
                                  style: GoogleFonts.nunito(
                                    color: Colors.redAccent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Full-screen image viewer
// ─────────────────────────────────────────────────────────────────────────────

class _ImageViewerDialog extends StatelessWidget {
  final GalleryItem item;
  const _ImageViewerDialog({required this.item});

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Blurred background
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Image.asset(item.assetPath, fit: BoxFit.cover),
          ),
          Container(color: Colors.black.withAlpha(100)),

          // Zoomable image
          InteractiveViewer(
            minScale: 0.5,
            maxScale: 4.0,
            child: Center(
              child: Image.asset(item.assetPath, fit: BoxFit.contain),
            ),
          ),

          // Close button
          Positioned(
            top: 48,
            right: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(160),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),

          // Bottom actions
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ActionButton(
                  icon: Icons.share_rounded,
                  label: 'Share',
                  onTap: () => _shareImage(context),
                ),
                const SizedBox(width: 20),
                _ActionButton(
                  icon: Icons.download_rounded,
                  label: 'Save',
                  onTap: () => _saveImage(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _shareImage(BuildContext context) async {
    try {
      final bytes = await rootBundle.load(item.assetPath);
      final dir = await getTemporaryDirectory();
      final fileName = item.assetPath.split('/').last;
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes.buffer.asUint8List());
      await Share.shareXFiles([XFile(file.path)], text: '✨ My Waifus Gallery');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveImage(BuildContext context) async {
    // 1. Check current access.
    bool hasAccess = await Gal.hasAccess();

    // 2. If not granted, request it and show a rationale first.
    if (!hasAccess && context.mounted) {
      final shouldRequest =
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
                    backgroundColor: const Color(0xFFFF8FAB),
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

      if (!shouldRequest) return;
      hasAccess = await Gal.requestAccess();
    }

    // 3. Still no access → guide to Settings.
    if (!hasAccess && context.mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF2A1A3E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            '❌ Permission Denied',
            style: GoogleFonts.nunito(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Gallery access was denied. To save images, please go to:\n\nSettings → Apps → My Waifus TTT → Permissions → Photos / Media\n\nand allow access.',
            style: GoogleFonts.nunito(color: Colors.white70),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8FAB),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.pop(ctx),
              child: Text('OK', style: GoogleFonts.nunito(color: Colors.white)),
            ),
          ],
        ),
      );
      return;
    }

    // 4. Save.
    try {
      final bytes = await rootBundle.load(item.assetPath);
      final uint8bytes = bytes.buffer.asUint8List();
      await Gal.putImageBytes(uint8bytes);
      if (context.mounted) {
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
      if (context.mounted) {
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
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(170),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withAlpha(50)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.nunito(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Backgrounds Tab (existing static store items)
// ─────────────────────────────────────────────────────────────────────────────

class _BackgroundsTab extends ConsumerStatefulWidget {
  final int coins;
  const _BackgroundsTab({required this.coins});

  @override
  ConsumerState<_BackgroundsTab> createState() => _BackgroundsTabState();
}

class _BackgroundsTabState extends ConsumerState<_BackgroundsTab> {
  int _selectedWaifuFilter = -1;

  @override
  Widget build(BuildContext context) {
    final progressAsync = ref.watch(progressProvider);
    final storeAsync = ref.watch(storeProvider);

    final filtered = _selectedWaifuFilter == -1
        ? allStoreItems
        : getStoreItemsForWaifu(_selectedWaifuFilter);

    return storeAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (e, _) => Center(
        child: Text('Error: $e', style: const TextStyle(color: Colors.white70)),
      ),
      data: (storeState) => Column(
        children: [
          // Filter chips
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterChip(
                  label: 'All',
                  emoji: '🌸',
                  color: AppColors.primary,
                  selected: _selectedWaifuFilter == -1,
                  onTap: () => setState(() => _selectedWaifuFilter = -1),
                ),
                ...allWaifus.map(
                  (w) => _FilterChip(
                    label: w.name,
                    emoji: w.emoji,
                    color: w.primaryColor,
                    selected: _selectedWaifuFilter == w.id,
                    onTap: () => setState(() => _selectedWaifuFilter = w.id),
                  ),
                ),
              ],
            ),
          ),

          // Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final item = filtered[i];
                final owned = storeState.owns(item.key);
                final waifuWins =
                    progressAsync.value?.waifuProgress[item.waifuId]?.wins ?? 0;
                final meetsWins =
                    item.requiredWins == null ||
                    waifuWins >= (item.requiredWins ?? 0);
                final canAfford = widget.coins >= item.coinCost || item.isFree;

                return _StoreItemCard(
                      item: item,
                      owned: owned,
                      meetsWins: meetsWins,
                      canAfford: canAfford,
                      onBuy: () {
                        if (owned || item.isFree) return;
                        _showPurchaseDialog(
                          context,
                          item,
                          canAfford && meetsWins,
                        );
                      },
                    )
                    .animate()
                    .fadeIn(
                      delay: Duration(milliseconds: i * 60),
                      duration: const Duration(milliseconds: 350),
                    )
                    .scale(
                      begin: const Offset(0.9, 0.9),
                      end: const Offset(1, 1),
                    );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showPurchaseDialog(
    BuildContext context,
    StoreItemModel item,
    bool canBuy,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2A1525),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Buy ${item.name}?',
          style: GoogleFonts.pacifico(color: AppColors.primary),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: getWaifuById(item.waifuId).primaryColor.withAlpha(80),
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    WaifuPortrait(waifu: getWaifuById(item.waifuId), size: 64),
                    const SizedBox(height: 4),
                    Text(
                      item.name,
                      style: GoogleFonts.nunito(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              item.description,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🪙', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 6),
                Text(
                  '${item.coinCost} coins',
                  style: GoogleFonts.nunito(
                    color: AppColors.gold,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.nunito(color: Colors.white54),
            ),
          ),
          if (canBuy)
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                final success = await ref
                    .read(storeProvider.notifier)
                    .purchaseItem(item);
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${item.name} unlocked! 🎉',
                        style: GoogleFonts.nunito(),
                      ),
                      backgroundColor: const Color(0xFF2A1525),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Buy',
                style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Not enough coins',
                style: GoogleFonts.nunito(
                  color: Colors.redAccent,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared: filter chip
// ─────────────────────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final String emoji;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.emoji,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 10, top: 8, bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected ? color.withAlpha(40) : Colors.white.withAlpha(10),
          border: Border.all(
            color: selected ? color : Colors.white.withAlpha(30),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.nunito(
                color: selected ? Colors.white : Colors.white70,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Background store item card (original design)
// ─────────────────────────────────────────────────────────────────────────────

class _StoreItemCard extends StatelessWidget {
  final StoreItemModel item;
  final bool owned;
  final bool meetsWins;
  final bool canAfford;
  final VoidCallback onBuy;

  const _StoreItemCard({
    required this.item,
    required this.owned,
    required this.meetsWins,
    required this.canAfford,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final waifu = getWaifuById(item.waifuId);
    final locked = !owned && !item.isFree && !meetsWins;

    return GestureDetector(
      onTap: owned || item.isFree ? null : onBuy,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: owned
              ? waifu.primaryColor.withAlpha(15)
              : Colors.white.withAlpha(8),
          border: Border.all(
            color: owned
                ? waifu.primaryColor.withAlpha(120)
                : Colors.white.withAlpha(20),
            width: owned ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            // Preview area
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            waifu.primaryColor.withAlpha(40),
                            waifu.secondaryColor.withAlpha(20),
                          ],
                        ),
                      ),
                      child: Center(
                        child: WaifuPortrait(waifu: waifu, size: 72),
                      ),
                    ),
                    if (locked)
                      Container(
                        color: Colors.black.withAlpha(140),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.lock_outline,
                                color: Colors.white60,
                                size: 28,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item.requiredWins} wins',
                                style: GoogleFonts.nunito(
                                  color: Colors.white60,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (owned)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: waifu.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Item info
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: GoogleFonts.nunito(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (item.isFree || owned)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: owned
                                ? waifu.primaryColor.withAlpha(50)
                                : Colors.green.withAlpha(40),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            owned ? '♡ Owned' : 'Free',
                            style: GoogleFonts.nunito(
                              color: owned ? waifu.primaryColor : Colors.green,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else ...[
                        const Text('🪙', style: TextStyle(fontSize: 13)),
                        const SizedBox(width: 4),
                        Text(
                          '${item.coinCost}',
                          style: GoogleFonts.nunito(
                            color: canAfford
                                ? AppColors.gold
                                : Colors.redAccent,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

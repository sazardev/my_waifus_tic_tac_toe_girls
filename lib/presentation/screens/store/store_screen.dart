import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/constants/store_items.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/domain/entities/store_item_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';
import 'package:my_waifu_playground/presentation/providers/store_provider.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/presentation/widgets/app_surface.dart';
import 'package:my_waifu_playground/presentation/widgets/coin_display.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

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
    final l10n = AppLocalizations.of(context)!;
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
                      tooltip: 'Back',
                      onPressed: () => context.go('/menu'),
                      icon: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: AppColors.textOnDark,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        l10n.store,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOnDark,
                          fontSize: 20,
                          letterSpacing: -0.3,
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
                    borderRadius: BorderRadius.circular(AppColors.radiusSm),
                    color: AppColors.primary.withValues(alpha: 0.14),
                  ),
                  dividerColor: Colors.transparent,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  labelStyle: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  unselectedLabelStyle: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  tabs: [
                    Tab(text: l10n.gallery),
                    Tab(text: l10n.backgrounds),
                  ],
                ),
              ),

              const SizedBox(height: 4),

              // ── Tab content ─────────────────────────────────────────────
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _GalleryTab(coins: coins, l10n: l10n),
                    _BackgroundsTab(coins: coins, l10n: l10n),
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
  final AppLocalizations l10n;
  const _GalleryTab({required this.coins, required this.l10n});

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
    final hasAccess = await Gal.hasPermission();
    if (!hasAccess && mounted) {
      await Gal.requestPermission();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final galleryAsync = ref.watch(galleryItemsProvider);
    final storeState = ref.watch(storeProvider).value;

    return galleryAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (e, _) => Center(
        child: Text(
          l10n.errorWith(e.toString()),
          style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary),
        ),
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
                const Icon(
                  Icons.photo_library_outlined,
                  size: 40,
                  color: AppColors.textLight,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.noImagesAvailable,
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textSecondary,
                  ),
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
                      label: l10n.store_allFilter,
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
                    l10n: l10n,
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

/// Nombre localizado del ítem de tienda por su clave.
String _itemName(AppLocalizations l10n, StoreItemModel item) =>
    switch (item.key) {
      'sakura_bg_default' => l10n.storeItem_sakura_bg_default_name,
      'sakura_bg_moon' => l10n.storeItem_sakura_bg_moon_name,
      'sakura_bg_rainy' => l10n.storeItem_sakura_bg_rainy_name,
      'sakura_bg_bedroom' => l10n.storeItem_sakura_bg_bedroom_name,
      'yuki_bg_default' => l10n.storeItem_yuki_bg_default_name,
      'yuki_bg_snowfall' => l10n.storeItem_yuki_bg_snowfall_name,
      'yuki_bg_aurora' => l10n.storeItem_yuki_bg_aurora_name,
      'yuki_bg_secret' => l10n.storeItem_yuki_bg_secret_name,
      'hana_bg_default' => l10n.storeItem_hana_bg_default_name,
      'hana_bg_sunset' => l10n.storeItem_hana_bg_sunset_name,
      'hana_bg_pool' => l10n.storeItem_hana_bg_pool_name,
      'hana_bg_boudoir' => l10n.storeItem_hana_bg_boudoir_name,
      'miku_bg_default' => l10n.storeItem_miku_bg_default_name,
      'miku_bg_festival' => l10n.storeItem_miku_bg_festival_name,
      'miku_bg_rainbows' => l10n.storeItem_miku_bg_rainbows_name,
      'miku_bg_cozy' => l10n.storeItem_miku_bg_cozy_name,
      'rei_bg_default' => l10n.storeItem_rei_bg_default_name,
      'rei_bg_stars' => l10n.storeItem_rei_bg_stars_name,
      'rei_bg_void' => l10n.storeItem_rei_bg_void_name,
      'rei_bg_sanctum' => l10n.storeItem_rei_bg_sanctum_name,
      _ => _itemName(l10n, item),
    };

/// Descripción localizada del ítem de tienda por su clave.
String _itemDesc(AppLocalizations l10n, StoreItemModel item) =>
    switch (item.key) {
      'sakura_bg_default' => l10n.storeItem_sakura_bg_default_desc,
      'sakura_bg_moon' => l10n.storeItem_sakura_bg_moon_desc,
      'sakura_bg_rainy' => l10n.storeItem_sakura_bg_rainy_desc,
      'sakura_bg_bedroom' => l10n.storeItem_sakura_bg_bedroom_desc,
      'yuki_bg_default' => l10n.storeItem_yuki_bg_default_desc,
      'yuki_bg_snowfall' => l10n.storeItem_yuki_bg_snowfall_desc,
      'yuki_bg_aurora' => l10n.storeItem_yuki_bg_aurora_desc,
      'yuki_bg_secret' => l10n.storeItem_yuki_bg_secret_desc,
      'hana_bg_default' => l10n.storeItem_hana_bg_default_desc,
      'hana_bg_sunset' => l10n.storeItem_hana_bg_sunset_desc,
      'hana_bg_pool' => l10n.storeItem_hana_bg_pool_desc,
      'hana_bg_boudoir' => l10n.storeItem_hana_bg_boudoir_desc,
      'miku_bg_default' => l10n.storeItem_miku_bg_default_desc,
      'miku_bg_festival' => l10n.storeItem_miku_bg_festival_desc,
      'miku_bg_rainbows' => l10n.storeItem_miku_bg_rainbows_desc,
      'miku_bg_cozy' => l10n.storeItem_miku_bg_cozy_desc,
      'rei_bg_default' => l10n.storeItem_rei_bg_default_desc,
      'rei_bg_stars' => l10n.storeItem_rei_bg_stars_desc,
      'rei_bg_void' => l10n.storeItem_rei_bg_void_desc,
      'rei_bg_sanctum' => l10n.storeItem_rei_bg_sanctum_desc,
      _ => _itemDesc(l10n, item),
    };

class _GalleryCard extends ConsumerWidget {
  final GalleryItem item;
  final bool owned;
  final bool canAfford;
  final AppLocalizations l10n;

  const _GalleryCard({
    required this.item,
    required this.owned,
    required this.canAfford,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _PressScale(
      onTap: () =>
          owned ? _openViewer(context) : _showBuyDialog(context, ref, l10n),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppColors.radiusMd),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppColors.radiusMd),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Actual image — blurred when not owned
              owned
                  ? Image.asset(
                      item.assetPath,
                      fit: BoxFit.cover,
                      semanticLabel:
                          '${allWaifus[item.waifuId].name} ${l10n.gallery}',
                    )
                  : ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Image.asset(
                        item.assetPath,
                        fit: BoxFit.cover,
                        semanticLabel:
                            '${allWaifus[item.waifuId].name} ${l10n.gallery}',
                      ),
                    ),

              // Dark scrim on locked images
              if (!owned)
                Container(color: Colors.black.withValues(alpha: 0.45)),

              // Lock icon (center)
              if (!owned)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceRaised,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_outline,
                      color: AppColors.textSecondary,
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
                      color: AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.monetization_on_rounded,
                          size: 13,
                          color: canAfford ? AppColors.gold : AppColors.danger,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${GalleryItem.price}',
                          style: GoogleFonts.plusJakartaSans(
                            color: canAfford
                                ? AppColors.gold
                                : AppColors.danger,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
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
                      color: AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '♡ ${l10n.savedBadge}',
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textOnDark,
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
                      color: AppColors.surfaceRaised,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.zoom_in_rounded,
                      color: AppColors.textOnDark,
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
      barrierColor: Colors.black.withValues(alpha: 0.9),
      builder: (_) => _ImageViewerDialog(item: item, l10n: l10n),
    );
  }

  void _showBuyDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final waifu = allWaifus[item.waifuId];
    showDialog(
      context: context,
      builder: (ctx) => BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Dialog(
          backgroundColor: AppColors.surfaceRaised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppColors.radiusXl),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.unlockImage,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOnDark,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 16),

                // Blurred preview
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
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
                        Container(color: Colors.black.withValues(alpha: 0.3)),
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.lock,
                                color: AppColors.textSecondary,
                                size: 32,
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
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
                                      Icons.monetization_on_rounded,
                                      size: 18,
                                      color: AppColors.gold,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      l10n.coinsAmount(GalleryItem.price),
                                      style: GoogleFonts.plusJakartaSans(
                                        color: AppColors.gold,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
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
                          l10n.cancel,
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: canAfford
                          ? ElevatedButton.icon(
                              icon: const Icon(
                                Icons.monetization_on_rounded,
                                size: 17,
                              ),
                              label: Text(
                                l10n.buy,
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: waifu.primaryColor.withValues(
                                  alpha: 0.14,
                                ),
                                foregroundColor: waifu.primaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppColors.radiusMd,
                                  ),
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
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            size: 18,
                                            color: AppColors.success,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            l10n.imageUnlocked,
                                            style: GoogleFonts.plusJakartaSans(
                                              color: AppColors.textOnDark,
                                            ),
                                          ),
                                        ],
                                      ),
                                      backgroundColor: AppColors.surfaceRaised,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppColors.radiusSm,
                                        ),
                                      ),
                                    ),
                                  );
                                }
                              },
                            )
                          : Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: AppColors.danger.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(
                                  AppColors.radiusMd,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  l10n.noCoins,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: AppColors.danger,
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
  final AppLocalizations l10n;
  const _ImageViewerDialog({required this.item, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: AppColors.bgDark,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Blurred background
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Image.asset(item.assetPath, fit: BoxFit.cover),
          ),
          Container(color: Colors.black.withValues(alpha: 0.4)),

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
            child: Semantics(
              button: true,
              label: l10n.close,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceRaised,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textOnDark,
                    size: 24,
                  ),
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
                  label: l10n.share,
                  onTap: () => _shareImage(context, l10n),
                ),
                const SizedBox(width: 20),
                _ActionButton(
                  icon: Icons.download_rounded,
                  label: l10n.save,
                  onTap: () => _saveImage(context, l10n),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _shareImage(BuildContext context, AppLocalizations l10n) async {
    try {
      final bytes = await rootBundle.load(item.assetPath);
      final dir = await getTemporaryDirectory();
      final fileName = item.assetPath.split('/').last;
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes.buffer.asUint8List());
      await Share.shareXFiles([XFile(file.path)], text: l10n.store_shareText);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.errorSharing(e.toString()),
              style: GoogleFonts.plusJakartaSans(color: AppColors.textOnDark),
            ),
            backgroundColor: AppColors.surfaceRaised,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppColors.radiusSm),
            ),
          ),
        );
      }
    }
  }

  Future<void> _saveImage(BuildContext context, AppLocalizations l10n) async {
    // 1. Check current access.
    bool hasAccess = await Gal.hasPermission();

    // 2. If not granted, request it and show a rationale first.
    if (!hasAccess && context.mounted) {
      final shouldRequest =
          await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: AppColors.surfaceRaised,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppColors.radiusLg),
              ),
              title: Text(
                l10n.galleryPermissionTitle,
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textOnDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: Text(
                l10n.galleryPermissionBody,
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textSecondary,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(
                    l10n.cancel,
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                    foregroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppColors.radiusMd),
                    ),
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(
                    l10n.allow,
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ) ??
          false;

      if (!shouldRequest) return;
      hasAccess = await Gal.requestPermission();
    }

    // 3. Still no access → guide to Settings.
    if (!hasAccess && context.mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.surfaceRaised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppColors.radiusLg),
          ),
          title: Text(
            l10n.permissionDenied,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textOnDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            l10n.store_permissionDeniedBody,
            style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                foregroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
                ),
              ),
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                l10n.ok,
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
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
            content: Text(
              '${l10n.savedToGallery}! 🖼️',
              style: GoogleFonts.plusJakartaSans(color: AppColors.textOnDark),
            ),
            backgroundColor: AppColors.surfaceRaised,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppColors.radiusSm),
            ),
          ),
        );
      }
    } on GalException catch (e) {
      if (context.mounted) {
        final msg = e.type == GalExceptionType.permissionDenied
            ? l10n.galleryAccessDenied
            : l10n.errorSaving(e.type.message);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              msg,
              style: GoogleFonts.plusJakartaSans(color: AppColors.textOnDark),
            ),
            backgroundColor: AppColors.surfaceRaised,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppColors.radiusSm),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.errorSaving(e.toString()),
              style: GoogleFonts.plusJakartaSans(color: AppColors.textOnDark),
            ),
            backgroundColor: AppColors.surfaceRaised,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppColors.radiusSm),
            ),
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
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(AppColors.radiusXl),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppColors.textOnDark, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textOnDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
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
// Backgrounds Tab (existing static store items)
// ─────────────────────────────────────────────────────────────────────────────

class _BackgroundsTab extends ConsumerStatefulWidget {
  final int coins;
  final AppLocalizations l10n;
  const _BackgroundsTab({required this.coins, required this.l10n});

  @override
  ConsumerState<_BackgroundsTab> createState() => _BackgroundsTabState();
}

class _BackgroundsTabState extends ConsumerState<_BackgroundsTab> {
  int _selectedWaifuFilter = -1;

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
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
        child: Text(
          l10n.errorWith(e.toString()),
          style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary),
        ),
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
                  label: l10n.store_allFilter,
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
                  l10n: l10n,
                  onBuy: () {
                    if (owned || item.isFree) return;
                    _showPurchaseDialog(
                      context,
                      item,
                      canAfford && meetsWins,
                      l10n,
                    );
                  },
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
    AppLocalizations l10n,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppColors.radiusLg),
        ),
        title: Text(
          l10n.buyConfirmTitle(_itemName(l10n, item)),
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            color: AppColors.textOnDark,
          ),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppColors.radiusMd),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    WaifuPortrait(waifu: getWaifuById(item.waifuId), size: 64),
                    const SizedBox(height: 4),
                    Text(
                      _itemName(l10n, item),
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _itemDesc(l10n, item),
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  size: 20,
                  color: AppColors.gold,
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.coinsAmount(item.coinCost),
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.gold,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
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
              l10n.cancel,
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary,
              ),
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
                        '${l10n.itemUnlocked(_itemName(l10n, item))} 🎉',
                        style: GoogleFonts.plusJakartaSans(
                          color: AppColors.textOnDark,
                        ),
                      ),
                      backgroundColor: AppColors.surfaceRaised,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppColors.radiusSm),
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                foregroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
                ),
              ),
              child: Text(
                l10n.buy,
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                l10n.notEnoughCoins,
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.danger,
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
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10, top: 4, bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: selected
                    ? color.withValues(alpha: 0.14)
                    : AppColors.surfaceRaised,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: GoogleFonts.plusJakartaSans(
                      color: selected
                          ? AppColors.textOnDark
                          : AppColors.textSecondary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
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
  final AppLocalizations l10n;
  final VoidCallback onBuy;

  const _StoreItemCard({
    required this.item,
    required this.owned,
    required this.meetsWins,
    required this.canAfford,
    required this.l10n,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final waifu = getWaifuById(item.waifuId);
    final locked = !owned && !item.isFree && !meetsWins;

    return _PressScale(
      onTap: owned || item.isFree ? null : onBuy,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppColors.radiusLg),
          color: owned
              ? waifu.primaryColor.withValues(alpha: 0.08)
              : AppColors.surface,
        ),
        child: Column(
          children: [
            // Preview area
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppColors.radiusLg - 1),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      color: waifu.primaryColor.withValues(alpha: 0.1),
                      child: Center(
                        child: WaifuPortrait(waifu: waifu, size: 72),
                      ),
                    ),
                    if (locked)
                      Container(
                        color: Colors.black.withValues(alpha: 0.45),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.lock_outline,
                                color: AppColors.textSecondary,
                                size: 28,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.winsRequired(item.requiredWins ?? 0),
                                style: GoogleFonts.plusJakartaSans(
                                  color: AppColors.textSecondary,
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
                            color: AppColors.surfaceRaised,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check,
                            color: waifu.primaryColor,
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
                    _itemName(l10n, item),
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.textOnDark,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (item.isFree || owned)
                        PillTag(
                          label: owned
                              ? l10n.store_ownedBadge
                              : l10n.store_freeLabel,
                          color: owned ? waifu.primaryColor : AppColors.success,
                          fontSize: 11,
                        )
                      else
                        PillTag(
                          label: '${item.coinCost}',
                          color: canAfford ? AppColors.gold : AppColors.danger,
                          icon: Icons.monetization_on_rounded,
                          fontSize: 12,
                        ),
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

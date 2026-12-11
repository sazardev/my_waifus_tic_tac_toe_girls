import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/domain/entities/store_item_model.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/providers/store_provider.dart';
import 'package:my_waifu_playground/presentation/widgets/app_surface.dart';
import 'package:my_waifu_playground/presentation/widgets/kawaii_button.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

// ─── Static biography data ───────────────────────────────────────────────────

class _PersonalDetail {
  final String label;
  final String value;
  final IconData icon;
  const _PersonalDetail(this.label, this.value, this.icon);
}

class _BioData {
  final String tagline;
  final String story;
  final List<_PersonalDetail> details;
  final List<String> likes;
  final List<String> dislikes;
  const _BioData({
    required this.tagline,
    required this.story,
    required this.details,
    required this.likes,
    required this.dislikes,
  });
}

/// Datos de perfil localizados (textos en los ARB por idioma).
_BioData _bioFor(AppLocalizations l10n, int id) => switch (id) {
  0 => _BioData(
    story: l10n.bio0Story,
    tagline: l10n.bio0Tagline,
    likes: [
      l10n.bio0Like1,
      l10n.bio0Like2,
      l10n.bio0Like3,
      l10n.bio0Like4,
      l10n.bio0Like5,
      l10n.bio0Like6,
    ],
    dislikes: [
      l10n.bio0Dislike1,
      l10n.bio0Dislike2,
      l10n.bio0Dislike3,
      l10n.bio0Dislike4,
    ],
    details: [
      _PersonalDetail(
        l10n.detailBirthday,
        l10n.bio0Birthday,
        Icons.cake_outlined,
      ),
      _PersonalDetail(
        l10n.detailStarSign,
        l10n.bio0StarSign,
        Icons.auto_awesome_outlined,
      ),
      _PersonalDetail(
        l10n.detailHobbies,
        l10n.bio0Hobbies,
        Icons.brush_outlined,
      ),
      _PersonalDetail(
        l10n.detailFaveFood,
        l10n.bio0FaveFood,
        Icons.restaurant_outlined,
      ),
      _PersonalDetail(
        l10n.detailFaveGame,
        l10n.bio0FaveGame,
        Icons.grid_on_outlined,
      ),
      _PersonalDetail(
        l10n.detailSecret,
        l10n.bio0Secret,
        Icons.favorite_outline,
      ),
    ],
  ),
  1 => _BioData(
    story: l10n.bio1Story,
    tagline: l10n.bio1Tagline,
    likes: [
      l10n.bio1Like1,
      l10n.bio1Like2,
      l10n.bio1Like3,
      l10n.bio1Like4,
      l10n.bio1Like5,
      l10n.bio1Like6,
    ],
    dislikes: [
      l10n.bio1Dislike1,
      l10n.bio1Dislike2,
      l10n.bio1Dislike3,
      l10n.bio1Dislike4,
    ],
    details: [
      _PersonalDetail(
        l10n.detailBirthday,
        l10n.bio1Birthday,
        Icons.cake_outlined,
      ),
      _PersonalDetail(
        l10n.detailStarSign,
        l10n.bio1StarSign,
        Icons.auto_awesome_outlined,
      ),
      _PersonalDetail(
        l10n.detailHobbies,
        l10n.bio1Hobbies,
        Icons.book_outlined,
      ),
      _PersonalDetail(
        l10n.detailFaveFood,
        l10n.bio1FaveFood,
        Icons.restaurant_outlined,
      ),
      _PersonalDetail(
        l10n.detailFaveGame,
        l10n.bio1FaveGame,
        Icons.grid_on_outlined,
      ),
      _PersonalDetail(l10n.detailSecret, l10n.bio1Secret, Icons.lock_outline),
    ],
  ),
  2 => _BioData(
    story: l10n.bio2Story,
    tagline: l10n.bio2Tagline,
    likes: [
      l10n.bio2Like1,
      l10n.bio2Like2,
      l10n.bio2Like3,
      l10n.bio2Like4,
      l10n.bio2Like5,
      l10n.bio2Like6,
    ],
    dislikes: [
      l10n.bio2Dislike1,
      l10n.bio2Dislike2,
      l10n.bio2Dislike3,
      l10n.bio2Dislike4,
    ],
    details: [
      _PersonalDetail(
        l10n.detailBirthday,
        l10n.bio2Birthday,
        Icons.cake_outlined,
      ),
      _PersonalDetail(
        l10n.detailStarSign,
        l10n.bio2StarSign,
        Icons.auto_awesome_outlined,
      ),
      _PersonalDetail(
        l10n.detailHobbies,
        l10n.bio2Hobbies,
        Icons.local_florist_outlined,
      ),
      _PersonalDetail(
        l10n.detailFaveFood,
        l10n.bio2FaveFood,
        Icons.restaurant_outlined,
      ),
      _PersonalDetail(
        l10n.detailFaveGame,
        l10n.bio2FaveGame,
        Icons.grid_on_outlined,
      ),
      _PersonalDetail(
        l10n.detailSecret,
        l10n.bio2Secret,
        Icons.favorite_outline,
      ),
    ],
  ),
  3 => _BioData(
    story: l10n.bio3Story,
    tagline: l10n.bio3Tagline,
    likes: [
      l10n.bio3Like1,
      l10n.bio3Like2,
      l10n.bio3Like3,
      l10n.bio3Like4,
      l10n.bio3Like5,
      l10n.bio3Like6,
    ],
    dislikes: [
      l10n.bio3Dislike1,
      l10n.bio3Dislike2,
      l10n.bio3Dislike3,
      l10n.bio3Dislike4,
    ],
    details: [
      _PersonalDetail(
        l10n.detailBirthday,
        l10n.bio3Birthday,
        Icons.cake_outlined,
      ),
      _PersonalDetail(
        l10n.detailStarSign,
        l10n.bio3StarSign,
        Icons.auto_awesome_outlined,
      ),
      _PersonalDetail(
        l10n.detailHobbies,
        l10n.bio3Hobbies,
        Icons.music_note_outlined,
      ),
      _PersonalDetail(
        l10n.detailFaveFood,
        l10n.bio3FaveFood,
        Icons.restaurant_outlined,
      ),
      _PersonalDetail(
        l10n.detailFaveGame,
        l10n.bio3FaveGame,
        Icons.grid_on_outlined,
      ),
      _PersonalDetail(
        l10n.detailSecret,
        l10n.bio3Secret,
        Icons.water_drop_outlined,
      ),
    ],
  ),
  4 => _BioData(
    story: l10n.bio4Story,
    tagline: l10n.bio4Tagline,
    likes: [
      l10n.bio4Like1,
      l10n.bio4Like2,
      l10n.bio4Like3,
      l10n.bio4Like4,
      l10n.bio4Like5,
      l10n.bio4Like6,
    ],
    dislikes: [
      l10n.bio4Dislike1,
      l10n.bio4Dislike2,
      l10n.bio4Dislike3,
      l10n.bio4Dislike4,
    ],
    details: [
      _PersonalDetail(
        l10n.detailBirthday,
        l10n.bio4Birthday,
        Icons.cake_outlined,
      ),
      _PersonalDetail(
        l10n.detailStarSign,
        l10n.bio4StarSign,
        Icons.auto_awesome_outlined,
      ),
      _PersonalDetail(
        l10n.detailHobbies,
        l10n.bio4Hobbies,
        Icons.nightlight_outlined,
      ),
      _PersonalDetail(
        l10n.detailFaveFood,
        l10n.bio4FaveFood,
        Icons.restaurant_outlined,
      ),
      _PersonalDetail(
        l10n.detailFaveGame,
        l10n.bio4FaveGame,
        Icons.grid_on_outlined,
      ),
      _PersonalDetail(l10n.detailSecret, l10n.bio4Secret, Icons.pets_outlined),
    ],
  ),
  _ => _BioData(
    story: l10n.bio0Story,
    tagline: l10n.bio0Tagline,
    likes: [
      l10n.bio0Like1,
      l10n.bio0Like2,
      l10n.bio0Like3,
      l10n.bio0Like4,
      l10n.bio0Like5,
      l10n.bio0Like6,
    ],
    dislikes: [
      l10n.bio0Dislike1,
      l10n.bio0Dislike2,
      l10n.bio0Dislike3,
      l10n.bio0Dislike4,
    ],
    details: [
      _PersonalDetail(
        l10n.detailBirthday,
        l10n.bio0Birthday,
        Icons.cake_outlined,
      ),
      _PersonalDetail(
        l10n.detailStarSign,
        l10n.bio0StarSign,
        Icons.auto_awesome_outlined,
      ),
      _PersonalDetail(
        l10n.detailHobbies,
        l10n.bio0Hobbies,
        Icons.brush_outlined,
      ),
      _PersonalDetail(
        l10n.detailFaveFood,
        l10n.bio0FaveFood,
        Icons.restaurant_outlined,
      ),
      _PersonalDetail(
        l10n.detailFaveGame,
        l10n.bio0FaveGame,
        Icons.grid_on_outlined,
      ),
      _PersonalDetail(
        l10n.detailSecret,
        l10n.bio0Secret,
        Icons.favorite_outline,
      ),
    ],
  ),
};

// ─── Personality helpers ──────────────────────────────────────────────────────

String _personalityLabel(AppLocalizations l10n, WaifuPersonality p) =>
    switch (p) {
      WaifuPersonality.shy => l10n.profile_personalityShy,
      WaifuPersonality.tsundere => l10n.profile_personalityTsundere,
      WaifuPersonality.flirty => l10n.profile_personalityFlirty,
      WaifuPersonality.cheerful => l10n.profile_personalityCheerful,
      WaifuPersonality.mysterious => l10n.profile_personalityMysterious,
    };

IconData _personalityIcon(WaifuPersonality p) => switch (p) {
  WaifuPersonality.shy => Icons.favorite_border,
  WaifuPersonality.tsundere => Icons.bolt,
  WaifuPersonality.flirty => Icons.local_fire_department_outlined,
  WaifuPersonality.cheerful => Icons.star_outline,
  WaifuPersonality.mysterious => Icons.auto_fix_high_outlined,
};

// ─── Screen ───────────────────────────────────────────────────────────────────

class WaifuProfileScreen extends ConsumerWidget {
  final int waifuId;
  const WaifuProfileScreen({super.key, required this.waifuId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final waifu = getWaifuById(
      waifuId,
      Localizations.localeOf(context).languageCode,
    );
    final progressAsync = ref.watch(progressProvider);
    final storeAsync = ref.watch(storeProvider);
    final galleryAsync = ref.watch(galleryItemsProvider);
    final bio = _bioFor(l10n, waifuId);
    final hasPreferences = bio.likes.isNotEmpty || bio.dislikes.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context, waifu),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 16),
                _buildAboutCard(waifu, l10n),
                const SizedBox(height: 12),
                _buildStoryCard(waifu, l10n),
                const SizedBox(height: 12),
                _buildDetailsCard(waifu, l10n),
                const SizedBox(height: 12),
                _buildPreferencesCard(waifu, l10n),
                if (hasPreferences) const SizedBox(height: 12),
                progressAsync.when(
                  data: (progress) => _buildStatsCard(
                    waifu,
                    progress.waifuProgress[waifuId],
                    l10n,
                  ),
                  loading: () => _buildStatsCardLoading(waifu, l10n),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 12),
                galleryAsync.when(
                  data: (items) {
                    final waifuItems = items
                        .where((i) => i.waifuId == waifuId)
                        .toList();
                    final ownedKeys = storeAsync.value?.ownedItemKeys ?? [];
                    final owned = waifuItems
                        .where((i) => ownedKeys.contains(i.purchaseKey))
                        .toList();
                    return _buildGalleryCard(
                      context,
                      waifu,
                      waifuItems,
                      owned,
                      l10n,
                    );
                  },
                  loading: () => _buildGalleryCardLoading(waifu, l10n),
                  error: (_, _) => const SizedBox.shrink(),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ─── AppBar ───────────────────────────────────────────────────────────────

  Widget _buildAppBar(BuildContext context, WaifuModel waifu) {
    // Fondo sólido apenas teñido por la waifu; el mismo tono al colapsar
    // evita un salto de color en la app bar fijada.
    final headerColor = Color.lerp(AppColors.bgDark, waifu.primaryColor, 0.08)!;
    final tagline = _bioFor(AppLocalizations.of(context)!, waifu.id).tagline;
    // La cabecera crece con el escalado de texto para que el tagline
    // no desborde a 1.3× (los elementos fijos no escalan, el texto sí).
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return SliverAppBar(
      expandedHeight: 304 * textScale.clamp(1.0, 1.35),
      pinned: true,
      backgroundColor: headerColor,
      leading: IconButton(
        tooltip: 'Back',
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: AppColors.textOnDark,
        ),
        onPressed: () => context.pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: headerColor),
            // content
            SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 12),
                  WaifuPortrait(waifu: waifu, size: 110),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(waifu.emoji, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 8),
                      Text(
                        waifu.name,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          color: AppColors.textOnDark,
                          fontSize: 28,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _PersonalityBadge(waifu: waifu),
                  if (tagline.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        tagline,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          color: waifu.primaryColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.italic,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── About card ───────────────────────────────────────────────────────────

  Widget _buildAboutCard(WaifuModel waifu, AppLocalizations l10n) => _Card(
    waifu: waifu,
    title: l10n.about,
    icon: Icons.info_outline_rounded,
    child: Text(
      waifu.description,
      style: GoogleFonts.plusJakartaSans(
        color: AppColors.textSecondary,
        fontSize: 14,
        fontStyle: FontStyle.italic,
        height: 1.55,
      ),
    ),
  );

  // ─── Story card ───────────────────────────────────────────────────────────

  Widget _buildStoryCard(WaifuModel waifu, AppLocalizations l10n) {
    final bio = _bioFor(l10n, waifu.id);
    final paragraphs = bio.story
        .split('\n\n')
        .where((p) => p.isNotEmpty)
        .toList();
    return _Card(
      waifu: waifu,
      title: l10n.herStory,
      icon: Icons.menu_book_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < paragraphs.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Text(
              paragraphs[i],
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.7,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Personal details card ────────────────────────────────────────────────

  Widget _buildDetailsCard(WaifuModel waifu, AppLocalizations l10n) {
    final bio = _bioFor(l10n, waifu.id);
    return _Card(
      waifu: waifu,
      title: l10n.personalDetails,
      icon: Icons.badge_outlined,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: bio.details
            .map((d) => _DetailChip(waifu: waifu, detail: d))
            .toList(),
      ),
    );
  }

  // ─── Likes & dislikes card ────────────────────────────────────────────────

  Widget _buildPreferencesCard(WaifuModel waifu, AppLocalizations l10n) {
    final bio = _bioFor(l10n, waifu.id);
    if (bio.likes.isEmpty && bio.dislikes.isEmpty) {
      return const SizedBox.shrink();
    }
    return _Card(
      waifu: waifu,
      title: l10n.likesAndDislikes,
      icon: Icons.favorite_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (bio.likes.isNotEmpty) ...[
            Text(
              l10n.likes,
              style: GoogleFonts.plusJakartaSans(
                color: waifu.primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: bio.likes
                  .map(
                    (t) => _PreferenceChip(waifu: waifu, text: t, isLike: true),
                  )
                  .toList(),
            ),
          ],
          if (bio.likes.isNotEmpty && bio.dislikes.isNotEmpty)
            const SizedBox(height: 16),
          if (bio.dislikes.isNotEmpty) ...[
            Text(
              l10n.dislikes,
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textLight,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: bio.dislikes
                  .map(
                    (t) =>
                        _PreferenceChip(waifu: waifu, text: t, isLike: false),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Stats card ───────────────────────────────────────────────────────────

  Widget _buildStatsCard(
    WaifuModel waifu,
    dynamic waifuProg,
    AppLocalizations l10n,
  ) {
    final wins = (waifuProg?.wins ?? 0) as int;
    final losses = (waifuProg?.losses ?? 0) as int;
    final draws = (waifuProg?.draws ?? 0) as int;
    final total = wins + losses + draws;
    final level = wins ~/ 5 + 1;
    final winRate = total == 0 ? 0.0 : (wins / total * 100);

    return _Card(
      waifu: waifu,
      title: l10n.profile_bondAndStats,
      icon: Icons.bar_chart_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bond level
          Row(
            children: [
              Icon(Icons.favorite_rounded, color: waifu.primaryColor, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  l10n.bondLevel(level),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    color: waifu.primaryColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppColors.radiusSm),
                  child: LinearProgressIndicator(
                    value: (wins % 5) / 5,
                    backgroundColor: AppColors.surfaceRaised,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      waifu.primaryColor,
                    ),
                    minHeight: 8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.bondProgress(wins % 5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textLight,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Stat grid
          Row(
            children: [
              _StatChip(
                label: l10n.winsLabel,
                value: '$wins',
                color: AppColors.success,
                icon: Icons.emoji_events_rounded,
              ),
              const SizedBox(width: 8),
              _StatChip(
                label: l10n.lossesLabel,
                value: '$losses',
                color: AppColors.danger,
                icon: Icons.close_rounded,
              ),
              const SizedBox(width: 8),
              _StatChip(
                label: l10n.drawsLabel,
                value: '$draws',
                color: AppColors.gold,
                icon: Icons.handshake_outlined,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _StatChip(
                label: l10n.profile_winRate,
                value: '${winRate.toStringAsFixed(1)}%',
                color: waifu.accentColor,
                icon: Icons.percent_rounded,
              ),
              const SizedBox(width: 8),
              _StatChip(
                label: l10n.profile_totalGames,
                value: '$total',
                color: waifu.secondaryColor,
                icon: Icons.sports_esports_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCardLoading(WaifuModel waifu, AppLocalizations l10n) =>
      _Card(
        waifu: waifu,
        title: l10n.profile_bondAndStats,
        icon: Icons.bar_chart_rounded,
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(12),
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );

  // ─── Gallery card ─────────────────────────────────────────────────────────

  Widget _buildGalleryCard(
    BuildContext context,
    WaifuModel waifu,
    List<GalleryItem> allItems,
    List<GalleryItem> owned,
    AppLocalizations l10n,
  ) {
    return _Card(
      waifu: waifu,
      title: l10n.gallery,
      icon: Icons.photo_library_outlined,
      trailing: Text(
        '${owned.length} / ${allItems.length}',
        style: GoogleFonts.plusJakartaSans(
          color: AppColors.textLight,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: owned.isEmpty
          ? _GalleryEmptyState(waifu: waifu, context: context)
          : GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.0,
              ),
              itemCount: owned.length,
              itemBuilder: (ctx, i) =>
                  _GalleryThumbnail(item: owned[i], waifu: waifu),
            ),
    );
  }

  Widget _buildGalleryCardLoading(WaifuModel waifu, AppLocalizations l10n) =>
      _Card(
        waifu: waifu,
        title: l10n.gallery,
        icon: Icons.photo_library_outlined,
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(12),
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
}

// ─── Reusable sub-widgets ─────────────────────────────────────────────────────

class _PersonalityBadge extends StatelessWidget {
  final WaifuModel waifu;
  const _PersonalityBadge({required this.waifu});

  @override
  Widget build(BuildContext context) {
    return PillTag(
      label: _personalityLabel(
        AppLocalizations.of(context)!,
        waifu.personality,
      ),
      color: waifu.primaryColor,
      icon: _personalityIcon(waifu.personality),
      fontSize: 13,
    );
  }
}

class _Card extends StatelessWidget {
  final WaifuModel waifu;
  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  const _Card({
    required this.waifu,
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      padding: EdgeInsets.zero,
      color: AppColors.surface,
      radius: AppColors.radiusLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Icon(icon, color: waifu.primaryColor, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.textOnDark,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ],
            ),
          ),
          const SizedBox(height: 16),
          // body
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final WaifuModel waifu;
  final _PersonalDetail detail;

  const _DetailChip({required this.waifu, required this.detail});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppColors.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(detail.icon, color: waifu.primaryColor, size: 13),
              const SizedBox(width: 4),
              Text(
                detail.label,
                style: GoogleFonts.plusJakartaSans(
                  color: waifu.primaryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            detail.value,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreferenceChip extends StatelessWidget {
  final WaifuModel waifu;
  final String text;
  final bool isLike;

  const _PreferenceChip({
    required this.waifu,
    required this.text,
    required this.isLike,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isLike ? waifu.primaryColor : AppColors.textLight;
    return Container(
      constraints: const BoxConstraints(minHeight: 36, maxWidth: 260),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isLike
            ? waifu.primaryColor.withValues(alpha: 0.12)
            : AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppColors.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLike ? Icons.favorite_rounded : Icons.close_rounded,
            color: accent,
            size: 14,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: GoogleFonts.plusJakartaSans(
                color: isLike ? AppColors.textOnDark : AppColors.textLight,
                fontSize: 12,
                fontWeight: isLike ? FontWeight.w600 : FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(AppColors.radiusSm),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textOnDark,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textLight,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GalleryEmptyState extends StatelessWidget {
  final WaifuModel waifu;
  final BuildContext context;

  const _GalleryEmptyState({required this.waifu, required this.context});

  @override
  Widget build(BuildContext ctx) {
    final l10n = AppLocalizations.of(ctx)!;
    return Column(
      children: [
        const SizedBox(height: 8),
        Icon(
          Icons.lock_outline_rounded,
          color: waifu.primaryColor.withValues(alpha: 0.55),
          size: 36,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.noGalleryUnlocked,
          style: GoogleFonts.plusJakartaSans(
            color: AppColors.textLight,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          l10n.profile_galleryHint(waifu.name),
          style: GoogleFonts.plusJakartaSans(
            color: AppColors.textMedium,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        KawaiiButton(
          label: l10n.visitStore,
          icon: Icons.store_outlined,
          color: waifu.primaryColor,
          small: true,
          outlined: true,
          onTap: () => context.push('/store'),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _GalleryThumbnail extends StatelessWidget {
  final GalleryItem item;
  final WaifuModel waifu;

  const _GalleryThumbnail({required this.item, required this.waifu});

  @override
  Widget build(BuildContext context) {
    return _PressScale(
      onTap: () => _showFullScreen(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppColors.radiusSm),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppColors.radiusSm),
          ),
          child: Image.asset(
            item.assetPath,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: waifu.primaryColor.withValues(alpha: 0.14),
              child: Center(
                child: Text(waifu.emoji, style: const TextStyle(fontSize: 36)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showFullScreen(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => Semantics(
        button: true,
        label: AppLocalizations.of(context)!.close,
        child: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppColors.radiusMd),
              child: Image.asset(
                item.assetPath,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Container(
                  color: waifu.primaryColor.withValues(alpha: 0.14),
                  height: 300,
                  child: Center(
                    child: Text(
                      waifu.emoji,
                      style: const TextStyle(fontSize: 64),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Feedback de pulsación mínimo para miniaturas tappables: escala a 0.98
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
